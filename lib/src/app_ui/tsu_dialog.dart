// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'tsu_app_ui_theme.dart';
import 'tsu_surfaces.dart';

/// Hộp thoại kính mờ của chuẩn giao diện app, thay `AlertDialog` giữ nguyên `title`/`content`/`actions`.
///
/// Dùng với `showDialog(builder: (_) => TsuDialog(...))`. Hộp thoại có ô nhập, dòng lỗi hoặc chữ màu trạng thái ⇒
/// đặt [solidBody] `true`: phần thân nằm trên nền đặc `bg-surface` (mục 5.1), tiêu đề và nút vẫn trên kính.
class TsuDialog extends StatelessWidget {
  const TsuDialog({
    super.key,
    this.title,
    this.content,
    this.actions = const [],
    this.solidBody = false,
    this.scrollable = false,
    this.insetPadding = const EdgeInsets.symmetric(
      horizontal: 24,
      vertical: 24,
    ),
  });

  final Widget? title;
  final Widget? content;
  final List<Widget> actions;

  /// Thân (`content`) trên nền đặc, dùng khi có ô nhập hoặc chữ màu trạng thái.
  final bool solidBody;

  /// Cho cuộn nội dung dài (như `AlertDialog.scrollable`).
  final bool scrollable;
  final EdgeInsets insetPadding;

  @override
  Widget build(BuildContext context) {
    final c = TsuAppUiTheme.of(context).colors;
    final r = BorderRadius.circular(TsuAppMetrics.radiusCard);
    final text = Theme.of(context).textTheme;

    Widget? body = content == null
        ? null
        : DefaultTextStyle.merge(
            style: text.bodyMedium?.copyWith(color: c.textPrimary),
            child: content!,
          );
    if (body != null) {
      body = Padding(
        padding: EdgeInsets.fromLTRB(24, title == null ? 24 : 0, 24, 8),
        child: body,
      );
      if (solidBody) {
        body = ColoredBox(
          color: c.surface,
          child: Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: body,
          ),
        );
      }
      if (scrollable) body = SingleChildScrollView(child: body);
    }

    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Semantics(
              header: true,
              child: DefaultTextStyle.merge(
                style: text.titleLarge?.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                child: title!,
              ),
            ),
          ),
        if (body != null) Flexible(child: body),
        if (actions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: 8,
              overflowSpacing: 8,
              children: actions,
            ),
          ),
      ],
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      insetPadding: insetPadding,
      shape: RoundedRectangleBorder(borderRadius: r),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 280, maxWidth: 560),
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          child: TsuGlass(
            borderRadius: r,
            border: true,
            shadows: c.shadowLg,
            child: ClipRRect(borderRadius: r, child: column),
          ),
        ),
      ),
    );
  }
}
