import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'manifest.dart';

/// Bản kê và chữ ký, chưa kiểm.
typedef TsuSignedManifest = ({Uint8List payload, String signature});

abstract interface class TsuManifestSource {
  Future<TsuSignedManifest> fetch();
}

/// Tải bản kê từ `tsumind.com`: không theo chuyển hướng, không cookie, có trần kích thước.
class HttpTsuManifestSource implements TsuManifestSource {
  HttpTsuManifestSource({HttpClient Function()? client, Uri? url})
    : _client = client ?? HttpClient.new,
      _url = url ?? Uri.parse(manifestUrl);

  /// Đường dẫn là hợp đồng vĩnh viễn (XD-0062), không đổi theo tên hệ.
  static const manifestUrl =
      'https://tsumind.com/.well-known/tsudev/versions.json'; // TMNC-EXCEPTION: XD-0062

  static const timeout = Duration(seconds: 5);

  final HttpClient Function() _client;
  final Uri _url;

  @override
  Future<TsuSignedManifest> fetch() async {
    final c = _client()..connectionTimeout = timeout;
    try {
      return await () async {
        final payload = await _get(c, _url, TsuVersionManifest.maxBytes);
        final sig = await _get(c, _url.replace(path: '${_url.path}.sig'), 1024);
        return (payload: payload, signature: ascii.decode(sig));
      }().timeout(timeout);
    } finally {
      c.close(force: true);
    }
  }

  Future<Uint8List> _get(HttpClient c, Uri u, int max) async {
    final rq = await c.getUrl(u);
    rq.followRedirects = false;
    final rs = await rq.close();
    if (rs.statusCode != HttpStatus.ok) {
      throw HttpException('mã ${rs.statusCode}', uri: u);
    }
    final out = BytesBuilder(copy: false);
    await for (final b in rs) {
      out.add(b);
      if (out.length > max) throw HttpException('quá lớn', uri: u);
    }
    return out.takeBytes();
  }
}
