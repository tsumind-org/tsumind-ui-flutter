// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tsu_app_ui_theme.dart';

/// Kiểu nút của chuẩn giao diện app (`DESIGN_SYSTEM.md` mục 5.1).
enum TsuButtonVariant {
  /// Nút chính: nền một màu `primary`. Mỗi màn MỘT nút chính.
  primary,

  /// Nút phụ: nền bề mặt, viền điều khiển.
  secondary,

  /// Nút nguy hiểm: nền một màu `danger`.
  danger,
}

/// Nút của chuẩn giao diện app, thay `FilledButton`, `FilledButton.icon`, `OutlinedButton`.
///
/// Trạng thái: rê chuột và nhấn đổi màu nền, nút không xê dịch; focus bàn phím có vòng `focus-ring`; vô hiệu
/// (`onPressed == null`) mờ 0.5. Màu lấy từ [TsuAppUiTheme]; truyền [color] để đổi màu chính cho riêng nút
/// (chữ trên nút tự chọn lại cho đủ 4.5:1).
class TsuButton extends StatefulWidget {
  const TsuButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.variant = TsuButtonVariant.primary,
    this.icon,
    this.color,
    this.expand = false,
    this.semanticLabel,
  });

  /// Nút kèm biểu tượng ở trước nhãn, thay `FilledButton.icon`.
  const TsuButton.icon({
    super.key,
    required this.onPressed,
    required Widget this.icon,
    required Widget label,
    this.variant = TsuButtonVariant.primary,
    this.color,
    this.expand = false,
    this.semanticLabel,
  }) : child = label;

  final VoidCallback? onPressed;
  final Widget child;
  final Widget? icon;
  final TsuButtonVariant variant;

  /// Màu chính riêng cho nút này (chỉ kiểu [TsuButtonVariant.primary]); mặc định lấy từ theme.
  final Color? color;

  /// `true` ⇒ chiếm hết chiều ngang.
  final bool expand;
  final String? semanticLabel;

  @override
  State<TsuButton> createState() => _TsuButtonState();
}

class _TsuButtonState extends State<TsuButton> {
  bool _hover = false;
  bool _pressed = false;
  bool _focus = false;

  bool get _enabled => widget.onPressed != null;

  void _activate() => widget.onPressed?.call();

  @override
  Widget build(BuildContext context) {
    final base = TsuAppUiTheme.of(context).colors;
    final c = widget.color == null
        ? base
        : TsuAppColors.fromPrimary(widget.color!, base.brightness);

    final hover = _enabled && _hover;
    final down = _enabled && _pressed;
    final (Color fg, Color bg, Color edge) = switch (widget.variant) {
      TsuButtonVariant.primary => (
        c.onPrimary,
        down ? c.primaryActive : (hover ? c.primaryHover : c.primary),
        Colors.transparent,
      ),
      TsuButtonVariant.secondary => (
        c.textPrimary,
        down ? c.surfaceActive : (hover ? c.surfaceHover : c.surface),
        c.borderControl,
      ),
      TsuButtonVariant.danger => (
        c.onDanger,
        down ? c.dangerActive : (hover ? c.dangerHover : c.danger),
        Colors.transparent,
      ),
    };

    final label = DefaultTextStyle.merge(
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: fg, fontWeight: FontWeight.w600),
      child: IconTheme.merge(
        data: IconThemeData(color: fg, size: 18),
        child: Row(
          mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              widget.icon!,
              const SizedBox(width: 8),
            ],
            Flexible(child: widget.child),
          ],
        ),
      ),
    );

    Widget body = Container(
      constraints: const BoxConstraints(
        minHeight: TsuAppMetrics.buttonHeight,
        minWidth: 64,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(TsuAppMetrics.radiusControl),
        border: Border.all(color: edge),
      ),
      child: label,
    );

    if (_focus && _enabled) {
      body = Stack(
        clipBehavior: Clip.none,
        children: [
          body,
          Positioned.fill(
            left: -4,
            top: -4,
            right: -4,
            bottom: -4,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    TsuAppMetrics.radiusControl + 4,
                  ),
                  border: Border.all(color: c.focusRing, width: 2),
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (!_enabled) body = Opacity(opacity: 0.5, child: body);

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (v) => setState(() => _hover = v),
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
          onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
          onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
          onTap: _enabled ? _activate : null,
          child: widget.expand
              ? SizedBox(width: double.infinity, child: body)
              : body,
        ),
      ),
    );
  }
}
