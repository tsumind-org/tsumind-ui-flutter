// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'tsu_app_ui_theme.dart';
import 'tsu_surfaces.dart';

/// Thanh đầu kính mờ của chuẩn giao diện app, dùng ở `Scaffold.appBar` thay `AppBar`.
///
/// Khung (mục 5.1): logo + tên sản phẩm ở [title] (truyền `Row` logo + `Text`), [actions] bên phải. Nền kính, viền dưới
/// 1px; đặc khi hiệu ứng tắt hoặc tương phản cao. Chữ dùng `text-primary`, không `text-muted`.
class TsuAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TsuAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.primary = true,
  });

  final Widget? title;
  final Widget? leading;
  final List<Widget> actions;

  /// Tự thêm nút quay lại khi `Navigator.canPop`.
  final bool automaticallyImplyLeading;

  /// Chừa chỗ cho thanh trạng thái (như `AppBar.primary`).
  final bool primary;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final c = TsuAppUiTheme.of(context).colors;
    final top = primary ? MediaQuery.paddingOf(context).top : 0.0;
    Widget? lead = leading;
    if (lead == null &&
        automaticallyImplyLeading &&
        (ModalRoute.of(context)?.canPop ?? false)) {
      lead = const BackButton();
    }
    final solid = TsuAppUiTheme.solidOf(context);
    return SizedBox(
      height: kToolbarHeight + top,
      child: Stack(
        children: [
          Positioned.fill(child: TsuGlass(child: const SizedBox.expand())),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 1,
            child: ColoredBox(color: solid ? c.border : c.glassBorder),
          ),
          Padding(
            padding: EdgeInsets.only(top: top, left: 8, right: 8),
            child: IconTheme.merge(
              data: IconThemeData(color: c.textPrimary),
              child: DefaultTextStyle.merge(
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                child: Row(
                  children: [
                    ?lead,
                    if (lead == null) const SizedBox(width: 8),
                    if (title != null)
                      Expanded(child: title!)
                    else
                      const Spacer(),
                    ...actions,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
