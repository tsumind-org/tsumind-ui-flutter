import 'dart:async';

import 'package:flutter/gestures.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'tsu_link_sync_strings.dart';
import 'tsu_link_controller.dart';
import 'tsu_qr_view.dart';

/// App mở camera và trả nội dung mã QR quét được; `null` khi người dùng huỷ.
typedef TsuQrScanner = Future<String?> Function(BuildContext context);

/// Màn "Đồng bộ thiết bị" (LOCAL_SYNC.md mục 8, ADR-0003): máy này, danh sách thiết bị đã ghép đôi (mỗi dòng có nút
/// Đồng bộ và tiến độ), nút "Thêm thiết bị" (Hiện mã QR / Quét mã QR / So mã số), hộp thoại so 6 chữ số.
///
/// L4: gọi [TsuLinkController.open] khi hiện; [TsuLinkController.close] khi rời màn, khi app chạy nền hoặc sau
/// [idleTimeout] không có thao tác (chạm, tiến độ đồng bộ). Màn không giữ dịch vụ nền.
class TsuLinkSyncScreen extends StatefulWidget {
  const TsuLinkSyncScreen({
    super.key,
    required this.controller,
    this.scanQr,
    this.strings = TsuLinkSyncStrings.vi,
    this.idleTimeout = const Duration(minutes: 10),
    this.accessItems = const [],
  });

  final TsuLinkController controller;

  /// Quét QR bằng camera do app cung cấp (gói này không kéo plugin camera); `null` ⇒ ẩn "Quét mã QR".
  final TsuQrScanner? scanQr;

  final TsuLinkSyncStrings strings;

  /// LOCAL_SYNC L4: 10 phút không hoạt động ⇒ đóng cổng nghe.
  final Duration idleTimeout;

  /// Bảng/tài liệu người dùng chọn được khi đặt quyền "Giới hạn" cho một thiết bị. Rỗng ⇒ chỉ có "Đọc và ghi" và
  /// "Chỉ đọc". Mục "Quyền của thiết bị" chỉ hiện khi [controller] cài [TsuLinkAccessControl].
  final List<TsuLinkAccessItem> accessItems;

  @override
  State<TsuLinkSyncScreen> createState() => _TsuLinkSyncScreenState();
}

enum _Phase { opening, open, paused, failed }

enum _PauseReason { idle, background }

enum _AddChoice { showQr, scanQr, compareCode }

class _SyncJob {
  _SyncJob(this.cancel);

  final TsuLinkCancel cancel;
  StreamSubscription<TsuLinkProgress>? sub;
  TsuLinkProgress? progress;
}

/// Kết quả hộp thoại ghép đôi: thiết bị đã ghép, phiên so mã số cần xác nhận, hoặc lỗi.
class _Outcome {
  const _Outcome.device(TsuLinkDevice this.device)
    : sas = null,
      host = null,
      error = null;
  const _Outcome.sas(TsuLinkSas this.sas, {this.host})
    : device = null,
      error = null;
  const _Outcome.error(Object this.error)
    : device = null,
      sas = null,
      host = null;

  final TsuLinkDevice? device;
  final TsuLinkSas? sas;

  /// Cổng ghép đôi phải giữ tới khi so mã số xong.
  final TsuLinkHost? host;
  final Object? error;
}

class _TsuLinkSyncScreenState extends State<TsuLinkSyncScreen>
    with WidgetsBindingObserver {
  _Phase _phase = _Phase.opening;
  _PauseReason? _pause;
  Object? _openError;
  TsuLinkSelf? _self;
  List<TsuLinkDevice> _devices = const [];
  final _jobs = <String, _SyncJob>{};
  final _ops = <TsuLinkCancel>{};
  StreamSubscription<void>? _changes;
  Timer? _idle;
  int _generation = 0;

  TsuLinkController get _c => widget.controller;
  TsuLinkSyncStrings get _s => widget.strings;
  bool get _isOpen => _phase == _Phase.open;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    _open();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    _shutdown();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused ||
          AppLifecycleState.hidden ||
          AppLifecycleState.detached:
        if (_phase == _Phase.open || _phase == _Phase.opening) {
          _pauseNow(_PauseReason.background);
        }
      case AppLifecycleState.resumed:
        if (_phase == _Phase.paused && _pause == _PauseReason.background) {
          _open();
        }
      case AppLifecycleState.inactive:
        break;
    }
  }

  void _onPointer(PointerEvent e) {
    if (e is PointerDownEvent) _touch();
  }

  /// Có thao tác ⇒ đặt lại hạn 10 phút.
  void _touch() {
    if (!_isOpen) return;
    _idle?.cancel();
    _idle = Timer(widget.idleTimeout, () => _pauseNow(_PauseReason.idle));
  }

  Future<void> _open() async {
    final gen = ++_generation;
    setState(() {
      _phase = _Phase.opening;
      _pause = null;
      _openError = null;
    });
    try {
      final self = await _c.open();
      if (!mounted || gen != _generation) return;
      _changes = _c.changes.listen((_) => _reload());
      setState(() {
        _self = self;
        _phase = _Phase.open;
      });
      _touch();
      await _reload();
    } catch (e) {
      if (!mounted || gen != _generation) return;
      setState(() {
        _phase = _Phase.failed;
        _openError = e;
      });
    }
  }

  void _pauseNow(_PauseReason reason) {
    _generation++;
    _shutdown();
    if (!mounted) return;
    setState(() {
      _phase = _Phase.paused;
      _pause = reason;
    });
  }

  /// Huỷ mọi thao tác, đóng cổng (L4).
  void _shutdown() {
    _idle?.cancel();
    _idle = null;
    for (final j in _jobs.values) {
      j.cancel.cancel();
      j.sub?.cancel();
    }
    _jobs.clear();
    for (final op in List.of(_ops)) {
      op.cancel();
    }
    _ops.clear();
    _changes?.cancel();
    _changes = null;
    unawaited(_c.close().catchError((Object _) {}));
  }

  Future<void> _reload() async {
    try {
      final list = await _c.devices();
      if (!mounted) return;
      setState(() => _devices = list);
    } catch (e) {
      _report(e);
    }
  }

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _report(Object e) {
    final msg = _s.error(e);
    if (msg != null) _say(msg);
  }

  TsuLinkCancel _newOp() {
    final op = TsuLinkCancel();
    _ops.add(op);
    return op;
  }

  void _sync(TsuLinkDevice d) {
    final job = _SyncJob(TsuLinkCancel());
    setState(() => _jobs[d.fingerprint] = job);
    void end() {
      if (_jobs[d.fingerprint] == job && mounted) {
        setState(() => _jobs.remove(d.fingerprint));
      }
    }

    job.sub = _c
        .sync(d.fingerprint, cancel: job.cancel)
        .listen(
          (p) {
            _touch();
            if (mounted) setState(() => job.progress = p);
          },
          onError: (Object e) {
            end();
            _report(e);
          },
          onDone: () {
            end();
            _say('${_s.syncedWith}${d.alias}');
            _reload();
          },
          cancelOnError: true,
        );
  }

  void _cancelSync(String fingerprint) {
    final job = _jobs.remove(fingerprint);
    job?.cancel.cancel();
    job?.sub?.cancel();
    setState(() {});
  }

  Future<void> _remove(TsuLinkDevice d) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${_s.removeDevice} ${d.alias}?'),
        content: Text(_s.removeConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(_s.remove),
          ),
        ],
      ),
    );
    if (ok != true || !_isOpen) return;
    _cancelSync(d.fingerprint);
    try {
      await _c.removeDevice(d.fingerprint);
    } catch (e) {
      _report(e);
    }
    await _reload();
  }

  Future<void> _editAccess(TsuLinkDevice d) async {
    final control = _c;
    if (control is! TsuLinkAccessControl) return;
    final setter = control as TsuLinkAccessControl;
    final access = await showModalBottomSheet<TsuLinkAccess>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) =>
          _AccessSheet(device: d, items: widget.accessItems, strings: _s),
    );
    if (access == null || access == d.access || !_isOpen) return;
    try {
      await setter.setDeviceAccess(d.fingerprint, access);
      _say('${_s.accessSavedPrefix}${d.alias}.');
    } catch (e) {
      _report(e);
    }
    await _reload();
  }

  /// Nhãn quyền trên dòng thiết bị; `null` với "Đọc và ghi" (mặc định, không cần nhắc).
  String? _accessLabel(TsuLinkAccess a) => switch (a.mode) {
    TsuLinkAccessMode.readWrite => null,
    TsuLinkAccessMode.readOnly => _s.accessReadOnly,
    TsuLinkAccessMode.limited =>
      '${_s.accessLimitedPrefix}${_limitedNames(a, widget.accessItems).join(', ')}',
  };

  Future<void> _add() async {
    final choice = await showModalBottomSheet<_AddChoice>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.qr_code_2),
              title: Text(_s.showQr),
              subtitle: Text(_s.showQrHint),
              onTap: () => Navigator.pop(ctx, _AddChoice.showQr),
            ),
            if (widget.scanQr != null)
              ListTile(
                leading: const Icon(Icons.qr_code_scanner),
                title: Text(_s.scanQr),
                subtitle: Text(_s.scanQrHint),
                onTap: () => Navigator.pop(ctx, _AddChoice.scanQr),
              ),
            ListTile(
              leading: const Icon(Icons.pin_outlined),
              title: Text(_s.compareCode),
              subtitle: Text(_s.compareCodeHint),
              onTap: () => Navigator.pop(ctx, _AddChoice.compareCode),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted || !_isOpen) return;
    final Future<_Outcome?> outcome = switch (choice) {
      _AddChoice.showQr => showDialog<_Outcome>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _HostDialog(
          controller: _c,
          strings: _s,
          selfAlias: _self?.alias ?? '',
        ),
      ),
      _AddChoice.scanQr => _scan(),
      _AddChoice.compareCode => showDialog<_Outcome>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _PeerPickerDialog(controller: _c, strings: _s),
      ),
    };
    await _handle(await outcome);
  }

  Future<_Outcome?> _scan() async {
    final uri = await widget.scanQr!(context);
    if (uri == null || uri.isEmpty || !mounted || !_isOpen) return null;
    final op = _newOp();
    try {
      return _Outcome.device(await _c.joinQr(uri, cancel: op));
    } catch (e) {
      return _Outcome.error(e);
    } finally {
      _ops.remove(op);
    }
  }

  Future<void> _handle(_Outcome? o) async {
    if (o == null || !mounted) {
      await o?.host?.close();
      return;
    }
    if (o.error != null) {
      _report(o.error!);
      return;
    }
    var device = o.device;
    if (o.sas != null) {
      final r = await showDialog<_Outcome>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _SasDialog(sas: o.sas!, strings: _s),
      );
      await o.host?.close().catchError((Object _) {});
      if (r?.error != null) _report(r!.error!);
      device = r?.device;
    }
    if (device != null) {
      _say('${_s.pairedWith}${device.alias}');
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final self = _self;
    return Scaffold(
      appBar: AppBar(title: Text(_s.title)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isOpen ? _add : null,
        icon: const Icon(Icons.add),
        label: Text(_s.addDevice),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          if (_phase == _Phase.opening) ...[
            const LinearProgressIndicator(),
            Padding(padding: const EdgeInsets.all(16), child: Text(_s.opening)),
          ],
          if (_phase == _Phase.paused)
            _Notice(
              text: _pause == _PauseReason.background
                  ? _s.backgroundPaused
                  : _s.idlePaused,
              action: _s.resume,
              onAction: _open,
            ),
          if (_phase == _Phase.failed)
            _Notice(
              text: _s.error(_openError ?? '') ?? _s.errOther,
              action: _s.retry,
              onAction: _open,
              error: true,
            ),
          if (self != null) ...[
            _Header(_s.thisDevice),
            ListTile(
              leading: const Icon(Icons.smartphone),
              title: Text(self.alias),
              subtitle: Text(
                '${_s.fingerprintPrefix}${_shortFingerprint(self.fingerprint)}',
              ),
            ),
          ],
          _Header(_s.pairedDevices),
          if (_devices.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(_s.noDevices, style: theme.textTheme.bodyMedium),
            ),
          for (final d in _devices) _deviceTile(d),
        ],
      ),
    );
  }

  Widget _deviceTile(TsuLinkDevice d) {
    final job = _jobs[d.fingerprint];
    final last = d.lastSyncAt;
    final accessLabel = _accessLabel(d.access);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: const Icon(Icons.devices_other),
          title: Text(d.alias),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                last == null
                    ? _s.neverSynced
                    : '${_s.lastSyncPrefix}${_formatTime(last)}',
              ),
              if (accessLabel != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    children: [
                      Icon(
                        d.access.mode == TsuLinkAccessMode.readOnly
                            ? Icons.visibility_outlined
                            : Icons.rule,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          accessLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: theme.colorScheme.primary),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (job != null)
                IconButton(
                  tooltip: _s.cancel,
                  onPressed: () => _cancelSync(d.fingerprint),
                  icon: const Icon(Icons.close),
                )
              else
                FilledButton.tonal(
                  onPressed: _isOpen ? () => _sync(d) : null,
                  child: Text(_s.sync),
                ),
              PopupMenuButton<void>(
                enabled: _isOpen,
                itemBuilder: (_) => [
                  if (_c is TsuLinkAccessControl)
                    PopupMenuItem(
                      onTap: () => _editAccess(d),
                      child: Text(_s.deviceAccess),
                    ),
                  PopupMenuItem(
                    onTap: () => _remove(d),
                    child: Text(_s.removeDevice),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (job != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(72, 0, 16, 12),
            child: LinearProgressIndicator(value: job.progress?.fraction),
          ),
      ],
    );
  }
}

/// Tên các mục được ghi của quyền "Giới hạn": tên app khai ở [items], mã thô với mục app không khai.
List<String> _limitedNames(TsuLinkAccess a, List<TsuLinkAccessItem> items) {
  String name(String id, bool isDoc) {
    for (final i in items) {
      if (i.id == id && i.isDoc == isDoc) return i.label;
    }
    return id;
  }

  return [
    for (final t in a.tables) name(t, false),
    for (final d in a.docs) name(d, true),
  ];
}

/// Bảng dưới "Quyền của thiết bị": Đọc và ghi / Chỉ đọc / Giới hạn (chọn mục). Trả quyền mới khi "Lưu".
class _AccessSheet extends StatefulWidget {
  const _AccessSheet({
    required this.device,
    required this.items,
    required this.strings,
  });

  final TsuLinkDevice device;
  final List<TsuLinkAccessItem> items;
  final TsuLinkSyncStrings strings;

  @override
  State<_AccessSheet> createState() => _AccessSheetState();
}

class _AccessSheetState extends State<_AccessSheet> {
  late TsuLinkAccessMode _mode = widget.device.access.mode;
  late final Set<String> _tables = widget.device.access.tables.toSet();
  late final Set<String> _docs = widget.device.access.docs.toSet();

  /// Mục chọn được: app khai + mục quyền hiện có mà app không khai (để không âm thầm mất khi lưu).
  late final List<TsuLinkAccessItem> _items = [
    ...widget.items,
    for (final t in widget.device.access.tables)
      if (!widget.items.any((i) => !i.isDoc && i.id == t))
        TsuLinkAccessItem.table(t, t),
    for (final d in widget.device.access.docs)
      if (!widget.items.any((i) => i.isDoc && i.id == d))
        TsuLinkAccessItem.doc(d, d),
  ];

  bool get _canLimit => _items.isNotEmpty;

  bool get _valid =>
      _mode != TsuLinkAccessMode.limited ||
      _tables.isNotEmpty ||
      _docs.isNotEmpty;

  Set<String> _setOf(TsuLinkAccessItem i) => i.isDoc ? _docs : _tables;

  TsuLinkAccess _result() => switch (_mode) {
    TsuLinkAccessMode.readWrite => TsuLinkAccess.readWrite,
    TsuLinkAccessMode.readOnly => TsuLinkAccess.readOnly,
    TsuLinkAccessMode.limited => TsuLinkAccess(
      mode: TsuLinkAccessMode.limited,
      tables: [
        for (final i in _items)
          if (!i.isDoc && _tables.contains(i.id)) i.id,
      ],
      docs: [
        for (final i in _items)
          if (i.isDoc && _docs.contains(i.id)) i.id,
      ],
    ),
  };

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final theme = Theme.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
                child: Text(s.deviceAccess, style: theme.textTheme.titleLarge),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(
                  '${s.accessIntroPrefix}${widget.device.alias}'
                  '${s.accessIntroSuffix}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              RadioGroup<TsuLinkAccessMode>(
                groupValue: _mode,
                onChanged: (m) => setState(() => _mode = m ?? _mode),
                child: Column(
                  children: [
                    RadioListTile<TsuLinkAccessMode>(
                      value: TsuLinkAccessMode.readWrite,
                      title: Text(s.accessReadWrite),
                      subtitle: Text(s.accessReadWriteHint),
                    ),
                    RadioListTile<TsuLinkAccessMode>(
                      value: TsuLinkAccessMode.readOnly,
                      title: Text(s.accessReadOnly),
                      subtitle: Text(s.accessReadOnlyHint),
                    ),
                    if (_canLimit)
                      RadioListTile<TsuLinkAccessMode>(
                        value: TsuLinkAccessMode.limited,
                        title: Text(s.accessLimited),
                        subtitle: Text(s.accessLimitedHint),
                      ),
                  ],
                ),
              ),
              if (_canLimit && _mode == TsuLinkAccessMode.limited)
                for (final i in _items)
                  CheckboxListTile(
                    contentPadding: const EdgeInsets.only(left: 56, right: 16),
                    value: _setOf(i).contains(i.id),
                    title: Text(i.label),
                    onChanged: (v) => setState(() {
                      v == true ? _setOf(i).add(i.id) : _setOf(i).remove(i.id);
                    }),
                  ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(s.cancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _valid
                          ? () => Navigator.pop(context, _result())
                          : null,
                      child: Text(s.save),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Vân tay rút gọn để người dùng nhận ra máy: 16 ký tự đầu, chữ hoa, nhóm 4.
String _shortFingerprint(String fp) {
  final hex = fp.replaceAll(RegExp('[^0-9a-fA-F]'), '').toUpperCase();
  final head = hex.length > 16 ? hex.substring(0, 16) : hex;
  return [
    for (var i = 0; i < head.length; i += 4)
      head.substring(i, (i + 4).clamp(0, head.length)),
  ].join(' ');
}

/// `dd/MM/yyyy HH:mm` giờ máy.
String _formatTime(DateTime t) {
  final l = t.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(l.day)}/${two(l.month)}/${l.year} ${two(l.hour)}:${two(l.minute)}';
}

/// "123456" ⇒ "123 456" cho dễ so.
String _groupCode(String code) =>
    code.length == 6 ? '${code.substring(0, 3)} ${code.substring(3)}' : code;

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.text,
    required this.action,
    required this.onAction,
    this.error = false,
  });

  final String text;
  final String action;
  final VoidCallback onAction;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.all(16),
      color: error ? scheme.errorContainer : scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              text,
              style: TextStyle(
                color: error
                    ? scheme.onErrorContainer
                    : scheme.onSecondaryContainer,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: onAction, child: Text(action)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hiện mã QR (đếm ngược, tạo lại khi hết hạn); "Dùng mã số" chuyển sang chờ máy kia so mã số.
class _HostDialog extends StatefulWidget {
  const _HostDialog({
    required this.controller,
    required this.strings,
    required this.selfAlias,
  });

  final TsuLinkController controller;
  final TsuLinkSyncStrings strings;
  final String selfAlias;

  @override
  State<_HostDialog> createState() => _HostDialogState();
}

class _HostDialogState extends State<_HostDialog> {
  TsuLinkHost? _host;
  TsuLinkQr? _qr;
  TsuLinkCancel? _op;
  Timer? _tick;
  bool _sasMode = false;
  bool _handedOver = false;
  int _gen = 0;

  TsuLinkSyncStrings get _s => widget.strings;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _tick?.cancel();
    _op?.cancel();
    if (!_handedOver) unawaited(_host?.close().catchError((Object _) {}));
    super.dispose();
  }

  void _done(_Outcome? o) {
    if (!mounted) return;
    if (o?.host != null) _handedOver = true;
    Navigator.of(context).pop(o);
  }

  Future<void> _start() async {
    try {
      _host = await widget.controller.startHost();
      if (!mounted) return;
      await _newQr();
    } catch (e) {
      _fail(e);
    }
  }

  void _fail(Object e) {
    if (e is TsuLinkException && e.kind == TsuLinkErrorKind.cancelled) {
      _done(null);
    } else {
      _done(_Outcome.error(e));
    }
  }

  Future<void> _newQr() async {
    final host = _host!;
    final gen = ++_gen;
    _op?.cancel();
    final op = _op = TsuLinkCancel();
    try {
      final qr = await host.qr();
      if (!mounted || gen != _gen) return;
      setState(() => _qr = qr);
      _tick?.cancel();
      _tick = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
      final device = await host.acceptQr(cancel: op);
      if (gen == _gen) _done(_Outcome.device(device));
    } catch (e) {
      if (!mounted || gen != _gen) return;
      if (e is TsuLinkException && e.kind == TsuLinkErrorKind.expired) {
        setState(
          () => _qr = TsuLinkQr(uri: _qr?.uri ?? '', expiresAt: DateTime.now()),
        );
        return;
      }
      _fail(e);
    }
  }

  Future<void> _useCode() async {
    final host = _host;
    if (host == null) return;
    final gen = ++_gen;
    _op?.cancel();
    _tick?.cancel();
    final op = _op = TsuLinkCancel();
    setState(() => _sasMode = true);
    try {
      final sas = await host.acceptSas(cancel: op);
      if (gen == _gen) _done(_Outcome.sas(sas, host: host));
    } catch (e) {
      if (mounted && gen == _gen) _fail(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qr = _qr;
    final left = qr == null
        ? Duration.zero
        : qr.expiresAt.difference(DateTime.now());
    final expired = qr != null && left <= Duration.zero;
    final secs = (left.inMilliseconds / 1000).ceil().clamp(0, 999);
    final Widget body;
    if (_sasMode) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(),
          ),
          Text(_s.waitingForCode, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            '${_s.thisDevice}: ${widget.selfAlias}',
            style: theme.textTheme.titleMedium,
          ),
        ],
      );
    } else if (qr == null) {
      body = const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    } else {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(
            opacity: expired ? 0.15 : 1,
            child: TsuQrView(
              data: qr.uri.isEmpty ? ' ' : qr.uri,
              semanticLabel: _s.showQr,
            ),
          ),
          const SizedBox(height: 12),
          Text(_s.showQrHint),
          const SizedBox(height: 4),
          Text(
            expired
                ? _s.qrExpired
                : '${_s.qrExpiresIn}${secs ~/ 60}:${(secs % 60).toString().padLeft(2, '0')}',
            style: theme.textTheme.bodySmall,
          ),
          if (expired) TextButton(onPressed: _newQr, child: Text(_s.newQr)),
        ],
      );
    }
    return AlertDialog(
      title: Text(_sasMode ? _s.compareCode : _s.showQr),
      content: SingleChildScrollView(child: body),
      actions: [
        if (!_sasMode && _host != null)
          TextButton(onPressed: _useCode, child: Text(_s.useCodeInstead)),
        TextButton(onPressed: () => _done(null), child: Text(_s.cancel)),
      ],
    );
  }
}

/// Tìm máy cùng mạng chưa ghép đôi, chọn ⇒ nối để so mã số.
class _PeerPickerDialog extends StatefulWidget {
  const _PeerPickerDialog({required this.controller, required this.strings});

  final TsuLinkController controller;
  final TsuLinkSyncStrings strings;

  @override
  State<_PeerPickerDialog> createState() => _PeerPickerDialogState();
}

class _PeerPickerDialogState extends State<_PeerPickerDialog> {
  final _discover = TsuLinkCancel();
  TsuLinkCancel? _join;
  StreamSubscription<TsuLinkPeer>? _sub;
  final _peers = <String, TsuLinkPeer>{};
  TsuLinkPeer? _joining;

  TsuLinkSyncStrings get _s => widget.strings;

  @override
  void initState() {
    super.initState();
    _sub = widget.controller
        .discover(cancel: _discover)
        .listen(
          (p) {
            if (!p.paired && mounted) setState(() => _peers[p.fingerprint] = p);
          },
          onError: (Object e) {
            if (e is TsuLinkException && e.kind == TsuLinkErrorKind.cancelled) {
              return;
            }
            _close(_Outcome.error(e));
          },
        );
  }

  @override
  void dispose() {
    _discover.cancel();
    _join?.cancel();
    _sub?.cancel();
    super.dispose();
  }

  void _close(_Outcome? o) {
    if (mounted) Navigator.of(context).pop(o);
  }

  Future<void> _pick(TsuLinkPeer p) async {
    final op = _join = TsuLinkCancel();
    setState(() => _joining = p);
    try {
      _close(_Outcome.sas(await widget.controller.joinSas(p, cancel: op)));
    } catch (e) {
      if (e is TsuLinkException && e.kind == TsuLinkErrorKind.cancelled) return;
      _close(_Outcome.error(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_s.compareCode),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_joining != null || _peers.isEmpty)
              const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Text(
              _peers.isEmpty ? '${_s.searching}\n${_s.noPeers}' : _s.searching,
            ),
            for (final p in _peers.values)
              ListTile(
                leading: const Icon(Icons.devices_other),
                title: Text(p.alias),
                subtitle: Text(_shortFingerprint(p.fingerprint)),
                enabled: _joining == null,
                onTap: () => _pick(p),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => _close(null), child: Text(_s.cancel)),
      ],
    );
  }
}

/// So 6 chữ số: "Khớp" / "Không khớp".
class _SasDialog extends StatefulWidget {
  const _SasDialog({required this.sas, required this.strings});

  final TsuLinkSas sas;
  final TsuLinkSyncStrings strings;

  @override
  State<_SasDialog> createState() => _SasDialogState();
}

class _SasDialogState extends State<_SasDialog> {
  bool _busy = false;

  Future<void> _finish(bool confirmed) async {
    setState(() => _busy = true);
    _Outcome? o;
    try {
      final d = await widget.sas.finish(confirmed: confirmed);
      o = confirmed ? _Outcome.device(d) : null;
    } catch (e) {
      // "Không khớp" ⇒ thư viện báo từ chối: người dùng đã biết, không báo thêm.
      o = confirmed ? _Outcome.error(e) : null;
    }
    if (mounted) Navigator.of(context).pop(o);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(s.sasTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: widget.sas.code.split('').join(' '),
            excludeSemantics: true,
            child: Text(
              _groupCode(widget.sas.code),
              style: theme.textTheme.displaySmall?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${s.sasBody}${widget.sas.peerAlias}?',
            textAlign: TextAlign.center,
          ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: LinearProgressIndicator(),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => _finish(false),
          child: Text(s.noMatch),
        ),
        FilledButton(
          onPressed: _busy ? null : () => _finish(true),
          child: Text(s.match),
        ),
      ],
    );
  }
}
