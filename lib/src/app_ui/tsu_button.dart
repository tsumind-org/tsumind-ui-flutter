// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tsu_app_ui_theme.dart';

/// Kiểu nút của chuẩn giao diện app (`DESIGN_SYSTEM.md` mục 5.1).
enum TsuButtonVariant {
  /// Nút chính: gradient dọc, viền sáng trong, bóng mềm. Mỗi màn MỘT nút chính.
  primary,

  /// Nút phụ: nền bề mặt, viền điều khiển, `shadow-sm`.
  secondary,

  /// Nút nguy hiểm: màu `danger` đặc, không gradient.
  danger,
}

/// Nút của chuẩn giao diện app, thay `FilledButton`, `FilledButton.icon`, `OutlinedButton`.
///
/// Trạng thái: rê chuột nâng bóng, nhấn hạ 1px và bỏ bóng, focus bàn phím có vòng `focus-ring`, vô hiệu
/// (`onPressed == null`) mờ 0.5 và không bóng. Màu lấy từ [TsuAppUiTheme]; truyền [color] để đổi màu chính cho riêng nút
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
    final r = BorderRadius.circular(TsuAppMetrics.radiusControl);

    final (Color fg, BoxDecoration deco) = switch (widget.variant) {
      TsuButtonVariant.primary => (
        c.onPrimary,
        BoxDecoration(
          borderRadius: r,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [c.primaryFrom, c.primaryTo],
          ),
          boxShadow: !_enabled || _pressed
              ? const []
              : [
                  ...(_hover ? c.shadowMd : c.shadowSm),
                  BoxShadow(
                    color: c.primaryShadow,
                    blurRadius: _hover ? 20 : 14,
                    offset: Offset(0, _hover ? 8 : 6),
                  ),
                ],
        ),
      ),
      TsuButtonVariant.secondary => (
        c.textPrimary,
        BoxDecoration(
          borderRadius: r,
          color: c.surface,
          border: Border.all(color: c.borderControl),
          boxShadow: !_enabled || _pressed
              ? const []
              : (_hover ? c.shadowMd : c.shadowSm),
        ),
      ),
      TsuButtonVariant.danger => (
        c.onDanger,
        BoxDecoration(
          borderRadius: r,
          color: c.danger,
          boxShadow: !_enabled || _pressed
              ? const []
              : (_hover ? c.shadowMd : c.shadowSm),
        ),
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
      decoration: deco,
      foregroundDecoration: widget.variant == TsuButtonVariant.primary
          ? BoxDecoration(
              borderRadius: r,
              border: Border.all(color: c.buttonEdge),
            )
          : null,
      child: label,
    );

    body = Transform.translate(
      offset: Offset(0, _pressed && _enabled ? 1 : 0),
      child: body,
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
