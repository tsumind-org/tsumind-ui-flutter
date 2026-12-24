import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

import 'gate.dart';

/// Bọc toàn bộ giao diện app, đặt trong `MaterialApp.builder`.
///
/// Kiểm bản kê khi mở app, khi quay lại sau từ 30 phút ở nền và mỗi 6 giờ. Có bản mới thì phủ hộp thoại khoá với đúng hai nút;
/// cửa sổ vẫn thu nhỏ và đóng được (APP_INTEGRITY 2.2).
class TsuUpdateGateView extends StatefulWidget {
  const TsuUpdateGateView({
    super.key,
    required this.gate,
    required this.onUpdate,
    required this.onExport,
    required this.child,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static const recheckEvery = Duration(hours: 6);
  static const recheckAfterBackground = Duration(minutes: 30);

  final TsuUpdateGate gate;

  /// Mở trang tải hoặc chạy luồng cập nhật của kênh.
  final FutureOr<void> Function() onUpdate;

  /// Xuất dữ liệu của người dùng ra tệp họ chọn.
  final FutureOr<void> Function() onExport;
  final Widget child;
  final DateTime Function() _now;

  @override
  State<TsuUpdateGateView> createState() => _TsuUpdateGateViewState();
}

class _TsuUpdateGateViewState extends State<TsuUpdateGateView>
    with WidgetsBindingObserver {
  Timer? _timer;
  DateTime? _hiddenAt;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(TsuUpdateGateView.recheckEvery, (_) => _check());
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  void _check() => unawaited(widget.gate.check());

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _hiddenAt ??= widget._now();
      case AppLifecycleState.resumed:
        final tu = _hiddenAt;
        _hiddenAt = null;
        if (tu != null &&
            widget._now().difference(tu) >=
                TsuUpdateGateView.recheckAfterBackground) {
          _check();
        }
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _run(FutureOr<void> Function() viec, String loi) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await viec();
    } on Object {
      if (mounted) _error = loi;
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.gate,
    builder: (context, _) {
      final moi = widget.gate.requiredVersion;
      return Stack(
        fit: StackFit.expand,
        children: [
          // Giữ nguyên cây app (nút Xuất dữ liệu cần trạng thái), chỉ chặn thao tác, tiêu điểm và trình đọc màn hình.
          ExcludeSemantics(
            excluding: moi != null,
            child: ExcludeFocus(
              excluding: moi != null,
              child: AbsorbPointer(absorbing: moi != null, child: widget.child),
            ),
          ),
          if (moi != null) ...[
            ModalBarrier(
              dismissible: false,
              color: Theme.of(context).colorScheme.surface,
            ),
            // Cả hộp thoại cuộn được: màn thấp với chữ to vẫn tới được hai nút.
            FocusScope(
              autofocus: true,
              child: Center(
                child: SingleChildScrollView(child: _dialog(context, moi.text)),
              ),
            ),
          ],
        ],
      );
    },
  );

  Widget _dialog(BuildContext context, String moi) => TsuDialog(
    solidBody: _error != null,
    title: const Text('Cần cập nhật ứng dụng'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Đã có phiên bản $moi. Để bảo vệ an toàn cho bạn và hệ thống, phiên bản ${widget.gate.current} '
          'không còn được sử dụng. Vui lòng cập nhật lên phiên bản mới nhất.',
        ),
        if (_error case final loi?)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                loi,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
      ],
    ),
    actions: [
      TsuButton(
        variant: TsuButtonVariant.secondary,
        onPressed: _busy
            ? null
            : () => _run(
                widget.onExport,
                'Chưa xuất được dữ liệu. Hãy thử lại hoặc chọn thư mục khác.',
              ),
        child: const Text('Xuất dữ liệu'),
      ),
      TsuButton(
        onPressed: _busy
            ? null
            : () => _run(
                widget.onUpdate,
                'Chưa mở được trang tải. Hãy kiểm tra kết nối mạng rồi thử lại.',
              ),
        child: const Text('Cập nhật ngay'),
      ),
    ],
  );
}
