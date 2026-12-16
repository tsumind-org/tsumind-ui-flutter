/// Thành phần giao diện dùng chung của hệ TsuMIND cho Flutter (PRODUCT_POLICY mục 3.7, 3.9; LOCAL_SYNC mục 8).
/// Không gọi mạng ngoài (ADR-0008).
library;

export 'src/app_ui/tsu_app_bar.dart';
export 'src/app_ui/tsu_app_ui_theme.dart';
export 'src/app_ui/tsu_button.dart';
export 'src/app_ui/tsu_dialog.dart';
export 'src/app_ui/tsu_menu.dart';
export 'src/app_ui/tsu_surfaces.dart';
export 'src/device_sync/tsu_link_sync_screen.dart';
export 'src/device_sync/tsu_link_sync_strings.dart';
export 'src/device_sync/tsu_link_controller.dart';
export 'src/device_sync/tsu_qr_view.dart';
export 'src/endpoints/tsu_mind_endpoints.dart';
export 'src/external/tsu_link_policy.dart';
export 'src/external/tsu_open_external.dart';
export 'src/storage/key_value_store.dart';
export 'src/support/tsu_support.dart';
export 'src/theme/tsu_nav_theme.dart';
export 'src/update_badge/tsu_update_badge.dart';
export 'src/update_badge/tsu_version_lag.dart';
