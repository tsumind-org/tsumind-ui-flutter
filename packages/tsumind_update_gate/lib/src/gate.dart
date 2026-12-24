import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:tsumind_ui/tsumind_ui.dart' show TsuKeyValueStore;

import 'app_version.dart';
import 'manifest.dart';
import 'source.dart';

/// Quyết định khoá: bản kê (vừa tải hoặc đã đệm) có bản mới hơn trên kênh của app.
///
/// Mất mạng, bản kê hỏng hay hết hạn thì không khoá. Đã khoá thì giữ khoá tới khi mở lại app.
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
  }) : current = TsuAppVersion.tryParse(version),
       _source = source ?? HttpTsuManifestSource();

  static const cacheKey = 'tsu.version_manifest';

  final String product;
  final String channel;
  final String platform;

  /// `null` = bản tự dựng: cổng không áp dụng và không gọi mạng.
  final TsuAppVersion? current;

  final TsuKeyValueStore _store;
  final TsuManifestSource _source;
  final Map<String, String> _keys;
  final DateTime Function() _now;

  TsuAppVersion? _required;
  Future<void>? _running;
  bool _disposed = false;

  /// Bản phải cập nhật lên; khác `null` là app đang bị khoá.
  TsuAppVersion? get requiredVersion => _required;
  bool get isLocked => _required != null;

  /// Kiểm một lượt. Gọi chồng thì dùng chung lượt đang chạy; không bao giờ ném lỗi.
  Future<void> check() =>
      _running ??= _check().whenComplete(() => _running = null);

  Future<void> _check() async {
    if (current == null || isLocked) return;
    final dem = await _cached();
    if (dem != null) _apply(dem);
    if (isLocked) return;
    try {
      final s = await _source.fetch();
      final m = await _verify(s);
      // Cũ hơn bản đã đệm: có người phát lại bản kê cũ, bỏ.
      if (dem != null && m.issuedAt.isBefore(dem.issuedAt)) return;
      _apply(m);
      await _store.write(
        cacheKey,
        jsonEncode({'p': base64.encode(s.payload), 's': s.signature}),
      );
    } on Object catch (e) {
      debugPrint('Cổng cập nhật: bỏ qua lượt kiểm (${e.runtimeType})');
    }
  }

  Future<TsuVersionManifest> _verify(TsuSignedManifest s) =>
      TsuVersionManifest.verify(
        s.payload,
        s.signature,
        now: _now().toUtc(),
        keys: _keys,
      );

  /// Bản đệm nằm ở chỗ người dùng ghi được nên phải kiểm lại chữ ký mỗi lần đọc.
  Future<TsuVersionManifest?> _cached() async {
    try {
      final t = await _store.read(cacheKey);
      if (t == null) return null;
      final d = jsonDecode(t) as Map<String, Object?>;
      return await _verify((
        payload: base64.decode(d['p']! as String),
        signature: d['s']! as String,
      ));
    } on Object {
      return null;
    }
  }

  void _apply(TsuVersionManifest m) {
    final v = m.newerThan(
      current!,
      product: product,
      channel: channel,
      platform: platform,
    );
    if (v == null || _disposed) return;
    _required = v;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
