import 'package:drift/wasm.dart';

/// Web worker used by drift's WASM database. Build with:
///   dart compile js -O2 -o web/drift_worker.dart.js web/drift_worker.dart
void main() => WasmDatabase.workerMainForOpen();
