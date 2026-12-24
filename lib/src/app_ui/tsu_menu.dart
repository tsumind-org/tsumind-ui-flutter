// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'tsu_app_ui_theme.dart';

/// Menu thả của chuẩn giao diện app, thay `PopupMenuButton` (cùng tham số chính).
///
/// Nền menu là nền ĐẶC `bg-surface` + `shadow-md`: `PopupMenuButton` của Flutter không cho làm mờ phần nền sau menu, mà
/// mục 5.1 bắt dùng nền đặc khi không làm mờ được (chữ menu phải đủ 4.5:1 trên mọi nền sau).
class TsuPopupMenuButton<T> extends StatelessWidget {
  const TsuPopupMenuButton({
    super.key,
    required this.itemBuilder,
    this.onSelected,
    this.onCanceled,
    this.icon,
    this.child,
    this.tooltip,
    this.enabled = true,
    this.initialValue,
    this.offset = Offset.zero,
  });

  final PopupMenuItemBuilder<T> itemBuilder;
  final PopupMenuItemSelected<T>? onSelected;
  final PopupMenuCanceled? onCanceled;
  final Widget? icon;
  final Widget? child;
  final String? tooltip;
  final bool enabled;
  final T? initialValue;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    final c = TsuAppUiTheme.of(context).colors;
    return PopupMenuButton<T>(
      itemBuilder: itemBuilder,
      onSelected: onSelected,
      onCanceled: onCanceled,
      icon: icon,
      tooltip: tooltip,
      enabled: enabled,
      initialValue: initialValue,
      offset: offset,
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      shadowColor: c.shadowMd.last.color,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TsuAppMetrics.radiusControl),
        side: BorderSide(color: c.border),
      ),
      iconColor: c.textPrimary,
      child: child,
    );
  }
}

/// Danh sách chọn một giá trị, thay `DropdownButton`: khung như nút phụ (nền bề mặt, viền điều khiển, `shadow-sm`),
/// phần thả ra nền đặc.
class TsuDropdown<T> extends StatelessWidget {
  const TsuDropdown({
    super.key,
    required this.items,
    required this.onChanged,
    this.value,
    this.hint,
    this.selectedItemBuilder,
    this.isExpanded = false,
    this.semanticLabel,
  });

  final List<DropdownMenuItem<T>>? items;

  /// `null` ⇒ vô hiệu (mờ 0.5, không bóng).
  final ValueChanged<T?>? onChanged;
  final T? value;
  final Widget? hint;
  final DropdownButtonBuilder? selectedItemBuilder;
  final bool isExpanded;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = TsuAppUiTheme.of(context).colors;
    final enabled = onChanged != null;
    final r = BorderRadius.circular(TsuAppMetrics.radiusControl);
    Widget box = Container(
      constraints: const BoxConstraints(minHeight: TsuAppMetrics.buttonHeight),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: r,
        border: Border.all(color: c.borderControl),
        boxShadow: enabled ? c.shadowSm : const [],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          hint: hint,
          selectedItemBuilder: selectedItemBuilder,
          isExpanded: isExpanded,
          borderRadius: r,
          dropdownColor: c.surface,
          focusColor: c.focusRing.withValues(alpha: 0.12),
          iconEnabledColor: c.textPrimary,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: c.textPrimary),
        ),
      ),
    );
    if (!enabled) box = Opacity(opacity: 0.5, child: box);
    return Semantics(label: semanticLabel, child: box);
  }
}
