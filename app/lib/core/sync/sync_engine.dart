import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../api/api_client.dart';
import '../api/models.dart';
import '../db/database.dart';
import '../db/database_mutations.dart';
import '../hlc.dart';

/// Offline-first sync: drain the outbox, pull deltas, and follow the house
/// WebSocket for realtime notifications. UI reads only from drift.
class SyncEngine {
  SyncEngine({
    required this.db,
    required this.api,
    this.onHouseUnavailable,
    Hlc? hlc,
  }) : _hlc = hlc ?? Hlc();

  final AppDatabase db;
  final ApiClient api;
  final Future<void> Function(String houseId)? onHouseUnavailable;
  final Hlc _hlc;

  final StreamController<SyncStatus> _status =
      StreamController<SyncStatus>.broadcast();
  final ValueNotifier<String?> aiState = ValueNotifier<String?>(null);

  String? _houseId;
  bool _disposed = false;
  bool _busy = false;
  bool _dirty = false;
  Timer? _debounce;
  Timer? _poll;
  Timer? _reconnect;
  WebSocketChannel? _ws;
  int _backoffSeconds = 1;
  SyncStatus _current = const SyncStatus();

  Stream<SyncStatus> get statusStream => _status.stream;
  SyncStatus get status => _current;
  String? get houseId => _houseId;

  String nextHlc() => _hlc.next();

  Future<void> start(String houseId) async {
    if (_houseId == houseId && (_ws != null || _poll != null)) {
      await syncNow();
      return;
    }
    await stop();
    _houseId = houseId;
    _disposed = false;
    await syncNow();
    if (_disposed || _houseId != houseId) return;
    await _connectWebSocket();
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(seconds: 20), (_) {
      if (_ws == null) syncNow();
    });
    unawaited(_refreshStarterCatalog(houseId));
  }

  Future<void> stop() async {
    _debounce?.cancel();
    _poll?.cancel();
    _reconnect?.cancel();
    _poll = null;
    _reconnect = null;
    try {
      await _ws?.sink.close();
    } catch (_) {}
    _ws = null;
    _houseId = null;
  }

  Future<void> dispose() async {
    _disposed = true;
    await stop();
    await _status.close();
    aiState.dispose();
  }

  void schedulePush([Duration debounce = const Duration(milliseconds: 150)]) {
    if (_houseId == null) return;
    _debounce?.cancel();
    _debounce = Timer(debounce, () => unawaited(syncNow()));
  }

  Future<void> syncNow() async {
    final houseId = _houseId;
    if (houseId == null || _disposed) return;
    if (_busy) {
      _dirty = true;
      return;
    }
    _busy = true;
    _emit(_current.copyWith(syncing: true, clearError: true));
    try {
      var cursor = await db.syncCursor(houseId);
      var fullPull = cursor == null;
      for (var iteration = 0; iteration < 25; iteration++) {
        final ops = fullPull
            ? <PendingOp>[]
            : await db.pendingForHouse(houseId, limit: 200);
        final SyncResult result;
        try {
          result = await api.sync(
            houseId,
            cursor: cursor,
            mutations: ops
                .map(
                  (op) => {
                    'id': op.mutationId,
                    'type': op.type,
                    'hlc': op.hlc,
                    'data': jsonDecode(op.dataJson),
                  },
                )
                .toList(),
          );
        } on ApiException catch (e) {
          if (e.code == 'resync_required' ||
              e.details?['reason'] == 'resync_required' ||
              (e.code == 'conflict' &&
                  e.message.toLowerCase().contains('resync'))) {
            await db.clearSyncedData();
            cursor = null;
            fullPull = true;
            continue;
          }
          rethrow;
        }

        final doneMutationIds = <String>{
          ...result.applied,
          ...result.rejected.map((r) => r.id),
        };
        final completedOps = ops
            .where((o) => doneMutationIds.contains(o.mutationId))
            .map((o) => o.id)
            .toList();
        await db.deleteOps(completedOps);
        await db.applyChanges(
          houseId,
          result.changes,
          cursor: result.cursor,
          hasMore: result.hasMore,
        );
        cursor = result.cursor;
        fullPull = false;
        final pendingLeft = await db.pendingForHouse(houseId, limit: 1);
        if (!result.hasMore && pendingLeft.isEmpty) break;
      }
      _backoffSeconds = 1;
      final pending = (await db.pendingForHouse(houseId, limit: 200)).length;
      _emit(
        SyncStatus(
          online: true,
          syncing: false,
          pending: pending,
          lastSyncedAt: DateTime.now(),
        ),
      );
    } on ApiException catch (e) {
      if (e.isNotFound) {
        await onHouseUnavailable?.call(houseId);
        await stop();
        _emit(_current.copyWith(syncing: false, error: e.message));
        return;
      }
      if (e.isUnauthorized) {
        _emit(_current.copyWith(syncing: false, error: 'Session expired'));
      } else {
        _emit(
          SyncStatus(
            online: !e.isOffline,
            syncing: false,
            pending: _current.pending,
            lastSyncedAt: _current.lastSyncedAt,
            error: e.message,
          ),
        );
        if (e.isOffline) _scheduleRetry();
      }
    } finally {
      _busy = false;
      if (_dirty) {
        _dirty = false;
        schedulePush(Duration.zero);
      }
    }
  }

  void _scheduleRetry() {
    _reconnect?.cancel();
    final seconds = min(30, _backoffSeconds);
    _backoffSeconds = min(30, _backoffSeconds * 2);
    _reconnect = Timer(
      Duration(seconds: seconds, milliseconds: Random().nextInt(500)),
      syncNow,
    );
  }

  void _emit(SyncStatus status) {
    _current = status;
    if (!_status.isClosed) _status.add(status);
  }

  Future<void> _connectWebSocket() async {
    final houseId = _houseId;
    if (houseId == null || _disposed) return;
    try {
      final url = await api.websocketUrl(houseId);
      if (_disposed || _houseId != houseId) return;
      final channel = WebSocketChannel.connect(Uri.parse(url));
      _ws = channel;
      channel.stream.listen(
        (message) {
          if (message is! String) return;
          try {
            final data = jsonDecode(message) as Map<String, dynamic>;
            final type = data['t'];
            if (type == 'seq') {
              unawaited(syncNow());
            } else if (type == 'ai_state') {
              final state = data['state'] as String?;
              if (state != null) {
                aiState.value = state;
                unawaited(db.setHouseAiState(houseId, state));
              }
            }
          } catch (_) {}
        },
        onDone: _onSocketClosed,
        onError: (_) => _onSocketClosed(),
        cancelOnError: true,
      );
      channel.sink.add(jsonEncode({'t': 'hello', 'shopping': false}));
      unawaited(syncNow());
    } catch (_) {
      _onSocketClosed();
    }
  }

  void _onSocketClosed() {
    _ws = null;
    if (_disposed || _houseId == null) return;
    _reconnect?.cancel();
    final seconds = min(30, _backoffSeconds);
    _backoffSeconds = min(30, _backoffSeconds * 2);
    _reconnect = Timer(
      Duration(seconds: seconds, milliseconds: Random().nextInt(700)),
      () async {
        await syncNow();
        await _connectWebSocket();
      },
    );
  }

  Future<void> _refreshStarterCatalog(String houseId) async {
    try {
      final house = await db.houseById(houseId);
      if (house == null) return;
      final data = await api.starterCatalog(house.countryCode, house.language);
      await db.putStarterCatalog(
        house.countryCode,
        house.language,
        jsonEncode(data),
      );
    } catch (_) {
      // Offline; local layers still work.
    }
  }
}
