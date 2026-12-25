import 'dart:convert';
import 'dart:math' show max;

import 'package:flutter/foundation.dart';
import 'package:tsumind_ui/tsumind_ui.dart' show TsuKeyValueStore, demBanCham;

import 'app_version.dart';
import 'manifest.dart';
import 'package_signer.dart';
import 'source.dart';

/// Quyết định khoá: bản kê (vừa tải hoặc đã đệm) có bản mới hơn trên kênh của app.
///
/// Tải bản kê mới trước; chỉ khi không tải được bản nào dùng được mới xét bản đệm. Không có bản kê nào còn hạn thì giữ nguyên trạng thái
/// đang có. Máy chủ hạ `latest` (nâng nhầm) thì lượt kiểm sau tự mở khoá.
class TsuUpdateGate extends ChangeNotifier {
  TsuUpdateGate({
    required this.product,
    required this.channel,
    required this.platform,
    required String version,
    required this._store,
    TsuManifestSource? source,
    this._keys = tsuVersionKeys,
    this._now = DateTime.now,
    String officialCerts = tsuApkCerts,
    this._readSigners = readTsuPackageSigners,
  }) : current = TsuAppVersion.tryParse(version),
       _source = source ?? HttpTsuManifestSource(),
       _certs = platform == 'android' ? tsuParseCerts(officialCerts) : const {};

  static const cacheKey = 'tsu.version_manifest';

  final String product;
  final String channel;
  final String platform;

  /// `null` = phiên bản sai khuôn: cổng không áp dụng và không gọi mạng.
  final TsuAppVersion? current;

  /// Cổng có hiệu lực không. Test phát hành của app MUST kiểm cờ này: truyền `v26.12.2401` hay `26.12.2401+7` là cổng tắt.
  bool get isActive => current != null;

  final TsuKeyValueStore _store;
  final TsuManifestSource _source;
  final Map<String, String> _keys;
  final DateTime Function() _now;
  final Set<String> _certs;
  final TsuSignerReader _readSigners;

  TsuAppVersion? _required;
  int _soBanCham = 0;
  bool _unofficial = false;
  bool _daKiemChuKy = false;

  /// Bản kê tải được gần nhất: ghi kho lỗi (ổ đầy) thì lượt mất mạng sau vẫn không tụt về bản đệm cũ.
  TsuSignedManifest? _last;
  Future<void>? _running;
  bool _disposed = false;

  /// Bản phải cập nhật lên; khác `null` là app đang bị khoá.
  TsuAppVersion? get requiredVersion => _required;

  /// Gói app không ký bằng khoá chính thức, hoặc không đọc được chữ ký (APP_INTEGRITY 2.3). Chỉ có trên Android.
  bool get isUnofficial => _unofficial;
  bool get isLocked => _required != null || _unofficial;

  /// Số bản app đang chậm, cho huy hiệu bản cũ (2.6): 0 không huy hiệu, 1 vàng, từ 2 đỏ.
  int get soBanCham => _soBanCham;

  /// Nút Quay lại khi đang khoá; `null` khi không khoá. Do `TsuUpdateGateView` đặt.
  @internal
  Future<bool> Function()? onBack;

  /// Kiểm một lượt. Gọi chồng thì dùng chung lượt đang chạy; không bao giờ ném lỗi.
  Future<void> check() =>
      _running ??= _check().whenComplete(() => _running = null);

  Future<void> _check() async {
    await _kiemChuKy();
    if (!isActive) return;
    final dem = await _cached();
    TsuSignedManifest? tai;
    TsuVersionManifest? moi;
    try {
      tai = await _source.fetch();
      moi = await _verify(tai);
    } on Object catch (e) {
      debugPrint('Cổng cập nhật: không tải được bản kê (${e.runtimeType})');
    }
    // Cũ hơn bản đệm là có người phát lại bản kê cũ: bỏ, xét bản đệm.
    if (moi != null && dem != null && moi.issuedAt.isBefore(dem.issuedAt)) {
      moi = null;
    }
    final dung = moi ?? dem;
    if (dung != null) _apply(dung);
    if (moi == null) return;
    _last = tai;
    try {
      await _store.write(
        cacheKey,
        jsonEncode({'p': base64.encode(tai!.payload), 's': tai.signature}),
      );
    } on Object catch (e) {
      debugPrint('Cổng cập nhật: không ghi được bản đệm (${e.runtimeType})');
    }
  }

  /// Chữ ký gói không đổi khi app đang chạy nên đọc được một lần là đủ. Đọc lỗi thì khoá, lượt [check] sau đọc lại.
  Future<void> _kiemChuKy() async {
    if (_certs.isEmpty || _daKiemChuKy) return;
    var dung = false;
    try {
      final ky = await _readSigners();
      _daKiemChuKy = true;
      dung = ky.isNotEmpty && ky.every((c) => _certs.contains(c.toLowerCase()));
    } on Object catch (e) {
      debugPrint('Cổng cập nhật: không đọc được chữ ký (${e.runtimeType})');
    }
    if (_disposed || _unofficial == !dung) return;
    _unofficial = !dung;
    notifyListeners();
  }

  Future<TsuVersionManifest> _verify(TsuSignedManifest s) =>
      TsuVersionManifest.verify(
        s.payload,
        s.signature,
        now: _now().toUtc(),
        keys: _keys,
      );

  /// Bản kê mới nhất trong hai chỗ đệm. Kho nằm ở chỗ người dùng ghi được, bản trong bộ nhớ thì có thể đã hết hạn: kiểm lại cả hai.
  Future<TsuVersionManifest?> _cached() async {
    TsuVersionManifest? moiNhat;
    for (final doc in [_fromStore, () async => _last]) {
      try {
        final s = await doc();
        if (s == null) continue;
        final m = await _verify(s);
        if (moiNhat == null || m.issuedAt.isAfter(moiNhat.issuedAt)) {
          moiNhat = m;
        }
      } on Object {
        continue;
      }
    }
    return moiNhat;
  }

  Future<TsuSignedManifest?> _fromStore() async {
    final t = await _store.read(cacheKey);
    if (t == null) return null;
    final d = jsonDecode(t) as Map<String, Object?>;
    return (
      payload: base64.decode(d['p']! as String),
      signature: d['s']! as String,
    );
  }

  void _apply(TsuVersionManifest m) {
    final v = m.newerThan(
      current!,
      product: product,
      channel: channel,
      platform: platform,
    );
    // Đang khoá thì chậm ít nhất 1 bản: bản kê thiếu `recent`, hoặc bản mới là bản thử không nằm trong đó.
    final cham = v == null
        ? 0
        : max(
            1,
            demBanCham(
              current: current!.text,
              recent: m.recent(
                product: product,
                channel: channel,
                platform: platform,
              ),
            ),
          );
    if (_disposed || (v?.text == _required?.text && cham == _soBanCham)) return;
    _required = v;
    _soBanCham = cham;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
