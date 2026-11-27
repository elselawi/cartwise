import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/breakpoints.dart';
import '../core/providers.dart';
import '../l10n/app_localizations.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.state, required this.child});
  final GoRouterState state;
  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _startSync());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final engine = ref.read(syncEngineProvider);
      if (engine.houseId != null) unawaited(engine.syncNow());
    }
  }

  void _startSync() {
    final houseId = _houseIdFromLocation();
    if (houseId == null) return;
    unawaited(ref.read(syncEngineProvider).start(houseId));
    unawaited(ref.read(activeHouseIdProvider.notifier).select(houseId));
  }

  String? _houseIdFromLocation() {
    final parts = widget.state.uri.path.split('/');
    if (parts.length > 2 && parts[1] == 'house') return parts[2];
    return null;
  }

  int get _selected {
    final path = widget.state.uri.path;
    if (path.contains('/shopping')) return 1;
    if (path.contains('/meals')) return 2;
    if (path.contains('/insights')) return 3;
    if (path.contains('/settings')) return 4;
    return 0;
  }

  void _go(int index) {
    final houseId = _houseIdFromLocation();
    if (houseId == null) return;
    switch (index) {
      case 0:
        context.go('/house/$houseId/lists');
      case 1:
        context.go('/house/$houseId/shopping');
      case 2:
        context.go('/house/$houseId/meals');
      case 3:
        context.go('/house/$houseId/insights');
      case 4:
        context.go('/house/$houseId/settings');
    }
  }

  String? _runningHouseId;

  @override
  Widget build(BuildContext context) {
    final activeHouse = ref.watch(activeHouseIdProvider).value;
    final session = ref.watch(sessionControllerProvider).value;
    if (activeHouse != null && activeHouse != _runningHouseId) {
      _runningHouseId = activeHouse;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(ref.read(syncEngineProvider).start(activeHouse));
      });
    }
    if (session == null || (session.user == null && _runningHouseId != null)) {
      _runningHouseId = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(ref.read(syncEngineProvider).stop());
      });
    }
    final compact = isCompact(context);
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final l10n = AppLocalizations.of(context);
    final destinations = [
      NavigationDestination(
        icon: const Icon(Icons.list_alt_outlined),
        selectedIcon: const Icon(Icons.list_alt),
        label: l10n.navList,
      ),
      NavigationDestination(
        icon: const Icon(Icons.shopping_cart_outlined),
        selectedIcon: const Icon(Icons.shopping_cart),
        label: l10n.navShop,
      ),
      NavigationDestination(
        icon: const Icon(Icons.restaurant_outlined),
        selectedIcon: const Icon(Icons.restaurant),
        label: l10n.meals,
      ),
      NavigationDestination(
        icon: const Icon(Icons.insights_outlined),
        selectedIcon: const Icon(Icons.insights),
        label: l10n.history,
      ),
      NavigationDestination(
        icon: const Icon(Icons.home_outlined),
        selectedIcon: const Icon(Icons.home),
        label: l10n.house,
      ),
    ];

    if (compact) {
      return Scaffold(
        body: widget.child,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selected,
          onDestinationSelected: _go,
          destinations: destinations,
        ),
      );
    }
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: wide,
            selectedIndex: _selected,
            onDestinationSelected: _go,
            labelType: wide
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            destinations: destinations
                .map(
                  (d) => NavigationRailDestination(
                    icon: d.icon,
                    label: Text(d.label),
                  ),
                )
                .toList(),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: widget.child),
        ],
      ),
    );
  }
}
