import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:tsumind_ui/tsumind_ui.dart';

import 'gate.dart';
import 'taskbar_badge.dart';

/// Đưa nút Quay lại của Android vào lớp khoá khi app đang khoá: đóng hộp thoại đang mở, hoặc ẩn app ở màn gốc. Không có nó thì nút
/// Quay lại đóng nhầm màn của app nằm dưới lớp khoá. Truyền vào `MaterialApp.router(backButtonDispatcher:)`.
class TsuGateBackButtonDispatcher extends RootBackButtonDispatcher {
  TsuGateBackButtonDispatcher(this.gate);
  final TsuUpdateGate gate;

  @override
  Future<bool> invokeCallback(Future<bool> defaultValue) =>
      gate.onBack?.call() ?? super.invokeCallback(defaultValue);
}

typedef TsuGateAction = FutureOr<void> Function(BuildContext context);

/// Như [TsuGateBackButtonDispatcher] cho app dùng `MaterialApp` không có router. Gọi [attach] TRƯỚC `runApp`: Flutter hỏi các bộ nghe
/// theo thứ tự đăng ký, đăng ký sau thì app đã đóng màn của mình rồi.
class TsuGateBackObserver with WidgetsBindingObserver {
  TsuGateBackObserver(this.gate);
  final TsuUpdateGate gate;

  void attach() => WidgetsBinding.instance.addObserver(this);

  @override
  Future<bool> didPopRoute() async {
    final back = gate.onBack;
    if (back == null) return false;
    // Màn gốc của lớp khoá: tự ẩn app rồi báo đã xử lý, không để sự kiện rơi xuống app.
    if (!await back()) await SystemNavigator.pop();
    return true;
  }
}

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
    this.onDownloadOfficial,
    this.appLocked = false,
    this.logo,
    this.drawTaskbar = drawTsuTaskbarBadge,
    required this.child,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static const recheckEvery = Duration(hours: 6);
  static const recheckAfterBackground = Duration(minutes: 30);

  final TsuUpdateGate gate;

  /// Mở trang tải hoặc chạy luồng cập nhật của kênh. `context` nằm trên lớp khoá, dùng được cho `showDialog`.
  final TsuGateAction onUpdate;

  /// Mở trang tải bản chính thức ở `tsumind.com` khi gói app không chính thức. `null` thì dùng [onUpdate]; app có kênh cửa hàng MUST
  /// truyền, vì cửa hàng không cài đè được gói ký bằng khoá khác.
  final TsuGateAction? onDownloadOfficial;

  /// Xuất dữ liệu của người dùng ra tệp họ chọn. `context` như [onUpdate].
  final TsuGateAction onExport;

  /// App đang ở màn khoá bằng PIN hoặc sinh trắc học: tạm chưa phủ hộp thoại, để nút Xuất dữ liệu không vượt màn khoá đó. Mở khoá
  /// xong là hộp thoại hiện ngay. App MUST NOT để chức năng nào dùng được khi cờ này bật.
  final bool appLocked;

  /// Logo vuông của app, hiện ở đầu hộp thoại khoá kèm huy hiệu bản cũ (APP_INTEGRITY 2.6).
  final Widget? logo;

  /// Vẽ huy hiệu trên nút thanh tác vụ Windows; nền tảng khác không làm gì. Chỉ thay trong test.
  final TsuTaskbarDraw drawTaskbar;
  final Widget child;
  final DateTime Function() _now;

  @override
  State<TsuUpdateGateView> createState() => _TsuUpdateGateViewState();
}

class _TsuUpdateGateViewState extends State<TsuUpdateGateView>
    with WidgetsBindingObserver {
  Timer? _timer;
  DateTime? _hiddenAt;
  var _nav = GlobalKey<NavigatorState>();
  String? _phu;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.gate.addListener(_veThanhTacVu);
    // Cổng đã kiểm xong trước khi dựng giao diện thì không báo lại nữa.
    if (widget.gate.soBanCham > 0) _veThanhTacVu();
    _timer = Timer.periodic(TsuUpdateGateView.recheckEvery, (_) => _check());
    _check();
  }

  @override
  void didUpdateWidget(TsuUpdateGateView old) {
    super.didUpdateWidget(old);
    if (old.gate == widget.gate) return;
    old.gate.removeListener(_veThanhTacVu);
    widget.gate.addListener(_veThanhTacVu);
    _veThanhTacVu();
  }

  void _veThanhTacVu() {
    final cham = widget.gate.soBanCham;
    final icon = tsuTaskbarIcon(
      cham,
      highContrast: WidgetsBinding
          .instance
          .platformDispatcher
          .accessibilityFeatures
          .highContrast,
    );
    unawaited(widget.drawTaskbar(icon, tsuTaskbarLabel(cham)));
  }

  @override
  void didChangeAccessibilityFeatures() => _veThanhTacVu();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.gate.removeListener(_veThanhTacVu);
    _timer?.cancel();
    if (widget.gate.onBack == _back) widget.gate.onBack = null;
    super.dispose();
  }

  Future<bool> _back() async => await _nav.currentState?.maybePop() ?? false;

  void _check() => unawaited(widget.gate.check());

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _hiddenAt ??= widget._now();
      case AppLifecycleState.resumed:
        final tu = _hiddenAt;
        // Windows không nhận huy hiệu khi cửa sổ đang ẩn: vẽ lại lúc cửa sổ hiện. Chỉ mất tiêu điểm thì không vẽ, vì
        // windows_taskbar không giải phóng biểu tượng sau mỗi lần vẽ.
        if (tu != null && widget.gate.soBanCham > 0) _veThanhTacVu();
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

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.gate,
    builder: (context, _) {
      final moi = widget.gate.requiredVersion;
      final giaMao = widget.gate.isUnofficial;
      final khoa = widget.gate.isLocked && !widget.appLocked;
      final phu = !khoa
          ? null
          : giaMao
          ? 'khong-chinh-thuc'
          : moi!.text;
      // Mỗi lần phủ lại là một Navigator mới, không giữ hộp thoại của lần trước.
      if (_phu != phu) {
        _phu = phu;
        _nav = GlobalKey<NavigatorState>();
      }
      widget.gate.onBack = khoa ? _back : null;
      return Stack(
        fit: StackFit.expand,
        children: [
          // Giữ nguyên cây app (nút Xuất dữ liệu cần trạng thái), chỉ chặn thao tác, tiêu điểm và trình đọc màn hình.
          ExcludeSemantics(
            excluding: khoa,
            child: ExcludeFocus(
              excluding: khoa,
              child: AbsorbPointer(absorbing: khoa, child: widget.child),
            ),
          ),
          // Navigator riêng: hộp thoại của hai nút (hỏi mật khẩu, xác nhận mở trang) hiện TRÊN lớp khoá.
          if (khoa)
            ScaffoldMessenger(
              child: HeroControllerScope.none(
                child: Navigator(
                  key: _nav,
                  onGenerateRoute: (_) => PageRouteBuilder<void>(
                    pageBuilder: (_, _, _) => _LockedPage(
                      tieuDe: giaMao
                          ? 'Phiên bản không chính thức'
                          : 'Cần cập nhật ứng dụng',
                      than: giaMao
                          ? 'Ứng dụng này đã bị sửa đổi hoặc không được tải từ nguồn chính thức nên không thể kết nối với '
                                'hệ thống TsuMIND. Hãy tải bản chính thức tại tsumind.com.'
                          : 'Đã có phiên bản ${moi!.text}. Để bảo vệ an toàn cho bạn và hệ thống, phiên bản '
                                '${widget.gate.current} không còn được sử dụng. Vui lòng cập nhật lên phiên bản mới nhất.',
                      nutChinh: giaMao ? 'Tải bản chính thức' : 'Cập nhật ngay',
                      logo: widget.logo,
                      soBanCham: () => widget.gate.soBanCham,
                      onUpdate: (c) => giaMao
                          ? (widget.onDownloadOfficial ?? widget.onUpdate)(c)
                          : widget.onUpdate(c),
                      onExport: (c) => widget.onExport(c),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _LockedPage extends StatefulWidget {
  const _LockedPage({
    required this.tieuDe,
    required this.than,
    required this.nutChinh,
    required this.logo,
    required this.soBanCham,
    required this.onUpdate,
    required this.onExport,
  });

  final String tieuDe;
  final String than;
  final String nutChinh;
  final Widget? logo;
  final int Function() soBanCham;
  final TsuGateAction onUpdate;
  final TsuGateAction onExport;

  @override
  State<_LockedPage> createState() => _LockedPageState();
}

class _LockedPageState extends State<_LockedPage> {
  // Theo từng nút: đang xuất dữ liệu vẫn bấm được Cập nhật ngay.
  final _busy = <String>{};
  String? _error;

  VoidCallback? _bam(String nut, TsuGateAction viec, String loi) =>
      _busy.contains(nut) ? null : () => unawaited(_run(nut, viec, loi));

  Future<void> _run(String nut, TsuGateAction viec, String loi) async {
    setState(() {
      _busy.add(nut);
      _error = null;
    });
    try {
      await viec(context);
    } on Object {
      if (mounted) _error = loi;
    }
    if (mounted) setState(() => _busy.remove(nut));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    // Nền đặc cố định: theme của app có thể để nền Scaffold trong suốt.
    backgroundColor: Theme.of(context).colorScheme.surface.withValues(alpha: 1),
    // Cả hộp thoại cuộn được: màn thấp với chữ to vẫn tới được hai nút.
    body: Center(child: SingleChildScrollView(child: _dialog(context))),
  );

  Widget _dialog(BuildContext context) => TsuDialog(
    solidBody: _error != null,
    title: widget.logo == null
        ? Text(widget.tieuDe)
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TsuUpdateBadge(
                soBanCham: widget.soBanCham(),
                size: 56,
                child: widget.logo!,
              ),
              const SizedBox(height: 12),
              Text(widget.tieuDe),
            ],
          ),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.than),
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
        onPressed: _bam(
          'xuat',
          widget.onExport,
          'Chưa xuất được dữ liệu. Hãy thử lại hoặc chọn thư mục khác.',
        ),
        child: const Text('Xuất dữ liệu'),
      ),
      TsuButton(
        onPressed: _bam(
          'cap-nhat',
          widget.onUpdate,
          'Chưa mở được trang tải. Hãy kiểm tra kết nối mạng rồi thử lại.',
        ),
        child: Text(widget.nutChinh),
      ),
    ],
  );
}
