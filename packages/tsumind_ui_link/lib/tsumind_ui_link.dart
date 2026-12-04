/// Nối màn "Đồng bộ thiết bị" của `tsumind_ui` với gói Dart `tsulink` (ADR-0003).
///
/// ```dart
/// await RustLib.init();
/// final node = await LinkNode.open(...);
/// TsuDeviceSyncScreen(controller: LinkNodeController(node: node, alias: 'Máy của An'), scanQr: ...);
/// ```
library;

export 'src/link_node_controller.dart';
