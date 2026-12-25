import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_ui/tsumind_ui.dart' show InMemoryKeyValueStore;
import 'package:tsumind_update_gate/tsumind_update_gate.dart';

import 'support.dart';

class _KhoHong extends InMemoryKeyValueStore {
  bool hong = false;
  @override
  Future<void> write(String key, String value) async {
    if (hong) throw const FileSystemException('ổ đầy');
    return super.write(key, value);
  }
}

void main() {
  late NguoiKy k;
  setUpAll(() async => k = await NguoiKy.tao());

  const moi = {
    'github': {'latest': '26.12.2501'},
  };

  group('Phiên bản', () {
    TsuAppVersion v(String s) => TsuAppVersion.tryParse(s)!;
    test('so đúng thứ tự', () {
      final ds = [
        '26.9.3001',
        '26.12.2401-beta.2',
        '26.12.2401-beta.10',
        '26.12.2401-rc.1',
        '26.12.2401-rc.2',
        '26.12.2401',
        '26.12.2402',
        '27.1.0101',
      ];
      for (var i = 0; i + 1 < ds.length; i++) {
        expect(v(ds[i]).compareTo(v(ds[i + 1])), lessThan(0), reason: ds[i]);
        expect(v(ds[i + 1]).compareTo(v(ds[i])), greaterThan(0));
      }
      expect(v('26.12.2401').compareTo(v('26.12.2401')), 0);
    });
    test('sai khuôn thì không đọc', () {
      for (final s in [
        '',
        '0',
        '1.2.3',
        '26.13.0101',
        '26.0.0101',
        'v26.12.2401',
        '26.12.2401+7',
        '26.12.2401-alpha.1',
        '26.12.2401-beta.0',
        '26.12.2401\n',
      ]) {
        expect(TsuAppVersion.tryParse(s), isNull, reason: jsonEncode(s));
      }
    });
  });

  group('Kiểm bản kê', () {
    Future<void> hong(
      Future<TsuSignedManifest> f, {
      Map<String, String>? keys,
    }) async {
      final s = await f;
      await expectLater(
        TsuVersionManifest.verify(
          s.payload,
          s.signature,
          now: gio,
          keys: keys ?? k.keys,
        ),
        throwsA(isA<TsuManifestException>()),
      );
    }

    test('bản kê thật của tsumind.com qua kiểm bằng khoá ghim', () async {
      final p = File('test/fixtures/versions-20261225.json').readAsBytesSync();
      final s = File('test/fixtures/versions-20261225.json.sig')
          .readAsStringSync();
      final m = await TsuVersionManifest.verify(p, s, now: gio);
      expect(
        m
            .newerThan(
              TsuAppVersion.tryParse('26.12.1601')!,
              product: 'tsufiles',
              channel: 'github',
              platform: 'windows',
            )
            ?.text,
        '26.12.2401',
      );
      final sua = Uint8List.fromList(p)..[p.length - 3] ^= 1;
      await hong(
        Future.value((payload: sua, signature: s)),
        keys: tsuVersionKeys,
      );
    });
    test(
      'sửa một byte, khoá khác, kid lạ, thuật toán lạ, thừa trường đều bị bỏ',
      () async {
        final s = await k.ky(banKe(moi));
        final p = Uint8List.fromList(s.payload)..[10] ^= 1;
        await hong(Future.value((payload: p, signature: s.signature)));
        await hong(Future.value(s), keys: (await NguoiKy.tao()).keys);
        await hong(k.ky(banKe(moi), header: {'alg': 'EdDSA', 'kid': 'la'}));
        await hong(k.ky(banKe(moi), header: {'alg': 'none', 'kid': kid}));
        await hong(
          k.ky(banKe(moi), header: {'alg': 'EdDSA', 'kid': kid, 'jwk': 'x'}),
        );
      },
    );
    test('chữ ký sai khuôn bị bỏ', () async {
      final s = await k.ky(banKe(moi));
      for (final sig in [
        '',
        'a',
        'a.b.c',
        '..',
        '%%..%%',
        '${s.signature}.x',
        'a' * 2000,
      ]) {
        await hong(Future.value((payload: s.payload, signature: sig)));
      }
    });
    test('hết hạn, quá 7 ngày, ở tương lai, sai định dạng đều bị bỏ', () async {
      await hong(k.ky(banKe(moi, luc: gio.subtract(const Duration(days: 8)))));
      await hong(k.ky(banKe(moi, han: const Duration(days: 8))));
      await hong(k.ky(banKe(moi, luc: gio.add(const Duration(hours: 2)))));
      await hong(k.ky({...banKe(moi), 'v': 2}));
      await hong(k.ky({...banKe(moi), 'issued_at': 'x'}));
      await hong(k.ky({...banKe(moi), 'products': <Object>[]}));
      await hong(k.ky({...banKe(moi), 'expires_at': 1 << 60}));
    });
  });

  group('Quyết định khoá', () {
    Future<TsuUpdateGate> kiem(
      Map<String, Object?> kenh, {
      String version = '26.12.2401',
      String channel = 'github',
      String platform = 'windows',
    }) async {
      final g = cong(
        k,
        NguonGia(() => k.ky(banKe(kenh))),
        version: version,
        channel: channel,
        platform: platform,
      );
      await g.check();
      return g;
    }

    test('có bản mới thì khoá; bằng hoặc mới hơn thì không', () async {
      expect((await kiem(moi)).requiredVersion?.text, '26.12.2501');
      expect((await kiem(moi, version: '26.12.2501')).isLocked, isFalse);
      expect((await kiem(moi, version: '26.12.2502')).isLocked, isFalse);
    });
    test('có bản mới mà chưa dưới mức tối thiểu vẫn khoá', () async {
      final g = await kiem({
        'github': {'latest': '26.12.2501', 'min': '26.1.0101'},
      });
      expect(g.isLocked, isTrue);
    });
    test('kênh khác có bản mới thì không ảnh hưởng', () async {
      final g = await kiem({
        'play': {'latest': '26.12.2501'},
        'github': {'latest': '26.12.2401'},
      });
      expect(g.isLocked, isFalse);
    });
    test('nâng Windows không khoá Android', () async {
      const kenh = {
        'github': {
          'latest': '26.12.2401',
          'platforms': {
            'windows': {'latest': '26.12.2501'},
            'android': {'latest': '26.12.2401', 'paused': true},
          },
        },
      };
      expect((await kiem(kenh)).isLocked, isTrue);
      expect((await kiem(kenh, platform: 'android')).isLocked, isFalse);
    });
    test(
      'bản thử bị khoá bởi bản thử mới hơn, bản chính thức thì không',
      () async {
        const kenh = {
          'github': {'latest_pre': '26.12.2501-beta.2'},
        };
        expect(
          (await kiem(kenh, version: '26.12.2501-beta.1')).isLocked,
          isTrue,
        );
        expect((await kiem(kenh)).isLocked, isFalse);
        for (final v in ['26.12.2501-beta.9', '26.12.2501-rc.1']) {
          expect((await kiem(moi, version: v)).isLocked, isTrue, reason: v);
        }
        expect((await kiem(kenh, version: '26.12.2401-rc.1')).isLocked, isTrue);
      },
    );
    test('bản thử ở nền tảng tạm dừng không bị khoá bởi latest_pre', () async {
      const kenh = {
        'github': {
          'latest_pre': '26.12.2501-beta.2',
          'platforms': {
            'android': {'latest': '26.12.2401', 'paused': true},
          },
        },
      };
      const v = '26.12.2501-beta.1';
      expect((await kiem(kenh, version: v)).isLocked, isTrue);
      expect(
        (await kiem(kenh, version: v, platform: 'android')).isLocked,
        isFalse,
      );
    });
    test('mục hỏng trong bản kê thì bỏ qua, không khoá nhầm', () async {
      for (final Map<String, Object?> kenh in [
        {},
        {'github': null},
        {'github': 'x'},
        {
          'github': {'latest': 5},
        },
        {
          'github': {'latest': 'abc'},
        },
      ]) {
        expect((await kiem(kenh)).isLocked, isFalse, reason: '$kenh');
      }
    });
    test('đếm số bản chậm cho huy hiệu', () async {
      Future<int> dem(Map<String, Object?> muc, {String? ban}) async {
        final g = cong(
          k,
          NguonGia(() => k.ky(banKe({'github': muc}))),
          version: ban ?? '26.12.2401',
        );
        await g.check();
        return g.soBanCham;
      }

      const r = ['26.12.2502', '26.12.2501', '26.12.2401'];
      expect(await dem({'latest': '26.12.2401', 'recent': r.sublist(2)}), 0);
      expect(await dem({'latest': '26.12.2501', 'recent': r.sublist(1)}), 1);
      expect(await dem({'latest': '26.12.2502', 'recent': r}), 2);
      expect(await dem({'latest': '26.12.2502'}), 1, reason: 'thiếu recent');
      expect(await dem({'latest': '26.12.2502', 'recent': 'hỏng'}), 1);
      expect(
        await dem({
          'latest': '26.12.2502',
          'recent': r,
          'platforms': {
            'windows': {'latest': '26.12.2501', 'recent': r.sublist(1)},
          },
        }),
        1,
        reason: 'ưu tiên mục của nền tảng',
      );
      expect(
        await dem({
          'latest': '26.12.2401',
          'recent': r.sublist(2),
          'latest_pre': '26.12.2501-beta.2',
        }, ban: '26.12.2501-beta.1'),
        1,
        reason: 'bản thử mới không nằm trong recent',
      );
    });

    test('bản tự dựng không gọi mạng', () async {
      final n = NguonGia(() => k.ky(banKe(moi)));
      final g = cong(k, n, version: '0');
      await g.check();
      expect((n.luot, g.isLocked, g.isActive), (0, false, false));
      expect(cong(k, n).isActive, isTrue);
    });
    test('gọi chồng chỉ tải một lượt', () async {
      final n = NguonGia(() => k.ky(banKe(moi)));
      final g = cong(k, n);
      await Future.wait([g.check(), g.check()]);
      expect(n.luot, 1);
    });
  });

  group('Mất mạng và bản đệm', () {
    Future<TsuSignedManifest> matMang() async =>
        throw const SocketException('x');

    test('mất mạng, chưa có đệm: không khoá', () async {
      final g = cong(k, NguonGia(matMang));
      await g.check();
      expect(g.isLocked, isFalse);
    });
    test('mất mạng, đệm còn hạn: vẫn khoá; đệm hết hạn: không', () async {
      final kho = InMemoryKeyValueStore();
      await cong(k, NguonGia(() => k.ky(banKe(moi))), kho: kho).check();
      final g = cong(k, NguonGia(matMang), kho: kho);
      await g.check();
      expect(g.isLocked, isTrue);
      final sau = cong(
        k,
        NguonGia(matMang),
        kho: kho,
        luc: gio.add(const Duration(days: 8)),
      );
      await sau.check();
      expect(sau.isLocked, isFalse);
    });
    test('phát lại bản kê cũ hơn bản đệm thì bỏ, không ghi đè đệm', () async {
      const cu = {
        'github': {'latest': '26.12.2401'},
      };
      final kho = InMemoryKeyValueStore();
      await cong(k, NguonGia(() => k.ky(banKe(cu))), kho: kho).check();
      final truoc = kho.snapshot[TsuUpdateGate.cacheKey];
      expect(truoc, isNotNull);
      final cuHon = banKe(moi, luc: gio.subtract(const Duration(hours: 5)));
      final g = cong(k, NguonGia(() => k.ky(cuHon)), kho: kho);
      await g.check();
      expect(g.isLocked, isFalse);
      expect(kho.snapshot[TsuUpdateGate.cacheKey], truoc);
    });
    test(
      'máy chủ hạ latest vì nâng nhầm: mở khoá, cả khi mở lại app',
      () async {
        const dung = {
          'github': {'latest': '26.12.2401'},
        };
        final kho = InMemoryKeyValueStore();
        final n = NguonGia(
          () => k.ky(banKe(moi, luc: gio.subtract(const Duration(hours: 3)))),
        );
        final g = cong(k, n, kho: kho);
        await g.check();
        expect(g.isLocked, isTrue);
        n.tra = matMang;
        await g.check();
        expect(g.isLocked, isTrue, reason: 'mất mạng không mở khoá');
        final moLai = cong(k, NguonGia(() => k.ky(banKe(dung))), kho: kho);
        await moLai.check();
        expect(moLai.isLocked, isFalse);
        n.tra = () => k.ky(banKe(dung));
        await g.check();
        expect(g.isLocked, isFalse);
      },
    );
    test('phát lại bản kê cũ không né được khoá của bản đệm', () async {
      final kho = InMemoryKeyValueStore();
      await cong(k, NguonGia(() => k.ky(banKe(moi))), kho: kho).check();
      final cu = banKe({}, luc: gio.subtract(const Duration(hours: 5)));
      final g = cong(k, NguonGia(() => k.ky(cu)), kho: kho);
      await g.check();
      expect(g.isLocked, isTrue);
    });
    test('ghi đệm lỗi rồi mất mạng: không tụt về bản đệm cũ', () async {
      final kho = _KhoHong();
      final cu = await k.ky(
        banKe({}, luc: gio.subtract(const Duration(hours: 5))),
      );
      await cong(k, NguonGia(() async => cu), kho: kho).check();
      kho.hong = true;
      final n = NguonGia(() => k.ky(banKe(moi)));
      final g = cong(k, n, kho: kho);
      await g.check();
      n.tra = matMang;
      await g.check();
      expect(g.isLocked, isTrue);
    });
    test('đệm bị sửa tay thì bỏ', () async {
      final kho = InMemoryKeyValueStore({
        TsuUpdateGate.cacheKey: jsonEncode({
          'p': base64.encode(utf8.encode(jsonEncode(banKe(moi)))),
          's': 'a..b',
        }),
      });
      final g = cong(k, NguonGia(matMang), kho: kho);
      await g.check();
      expect(g.isLocked, isFalse);
    });
  });

  group('Nguồn HTTP', () {
    Future<HttpServer> may(void Function(HttpRequest) xl) async {
      final s = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      s.listen(xl);
      addTearDown(() => s.close(force: true));
      return s;
    }

    Uri url(HttpServer s) => Uri.parse('http://127.0.0.1:${s.port}/v.json');

    test('lấy hai tệp, không gửi cookie hay thân', () async {
      final duong = <String>[];
      final s = await may((r) {
        duong.add(
          '${r.method} ${r.uri.path} ${r.cookies.length} ${r.headers.value('cookie')}',
        );
        r.response.write(r.uri.path.endsWith('.sig') ? 'a..b' : '{}');
        r.response.close();
      });
      final kq = await HttpTsuManifestSource(url: url(s)).fetch();
      expect((utf8.decode(kq.payload), kq.signature), ('{}', 'a..b'));
      expect(duong, ['GET /v.json 0 null', 'GET /v.json.sig 0 null']);
    });
    test('không theo chuyển hướng', () async {
      var luot = 0;
      final s = await may((r) {
        luot++;
        r.response.redirect(Uri.parse('/khac.json'));
      });
      await expectLater(
        HttpTsuManifestSource(url: url(s)).fetch(),
        throwsA(isA<HttpException>()),
      );
      expect(luot, 1);
    });
    test('quá trần kích thước thì dừng', () async {
      final s = await may((r) {
        r.response.add(Uint8List(TsuVersionManifest.maxBytes + 1));
        r.response.close();
      });
      await expectLater(
        HttpTsuManifestSource(url: url(s)).fetch(),
        throwsA(isA<HttpException>()),
      );
    });
    test('địa chỉ ghim đúng hợp đồng', () {
      expect(
        HttpTsuManifestSource.manifestUrl,
        'https://tsumind.com/.well-known/tsudev/versions.json', // TMNC-EXCEPTION: XD-0062
      );
    });
  });
}
