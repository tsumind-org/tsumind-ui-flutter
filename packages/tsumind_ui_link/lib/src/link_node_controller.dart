import 'dart:async';

import 'package:tsulink/tsulink.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

/// [TsuLinkController] bọc [LinkNode] của `tsulink` (ADR-0003).
///
/// App mở [LinkNode] (sau `RustLib.init()`) rồi truyền vào; gói này KHÔNG tự cài mật mã hay giao thức (L7).
/// L4: chỉ trong khoảng [open] .. [close] mới có cổng đồng bộ (`listen` + `serveOne`), rao/khám phá và cổng ghép đôi.
class LinkNodeController implements TsuLinkController, TsuLinkAccessControl {
  LinkNodeController({
    required this.node,
    required this.alias,
    this.wantedFiles,
    this.announceEvery = const Duration(seconds: 5),
    this.findPeerTimeout = const Duration(seconds: 8),
  });

  final LinkNode node;

  /// Tên máy này (giống `alias` app đưa vào [LinkNode.open]).
  final String alias;

  /// BLAKE3 các tệp app còn thiếu, xin máy kia gửi trong phiên đồng bộ; `null` ⇒ không xin tệp.
  final Future<List<String>> Function()? wantedFiles;

  /// Nhịp rao máy này khi màn mở.
  final Duration announceEvery;

  /// Chờ khám phá thấy địa chỉ của thiết bị cần đồng bộ.
  final Duration findPeerTimeout;

  final _changes = StreamController<void>.broadcast();
  final _peerEvents = StreamController<TsuLinkPeer>.broadcast();
  final _peers = <String, TsuLinkPeer>{};
  final _cancels = <LinkCancel>{};
  final _hosts = <_Host>{};
  LinkListener? _listener;
  LinkDiscovery? _discovery;
  Timer? _announce;
  int _session = 0;
  bool _open = false;

  /// Màn đang mở (có cổng nghe).
  bool get isOpen => _open;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<TsuLinkSelf> open() async {
    if (!_open) {
      _open = true;
      final session = ++_session;
      try {
        final discovery = _discovery = await node.startDiscovery();
        await _listen(session);
        final port = await _listener!.port();
        await discovery.announce(port: port);
        _announce = Timer.periodic(announceEvery, (_) {
          if (_session == session) {
            unawaited(
              discovery.announce(port: port).catchError((Object _) => 0),
            );
          }
        });
        unawaited(_discoverLoop(session, discovery));
      } catch (e) {
        await close();
        throw _map(e);
      }
    }
    return TsuLinkSelf(alias: alias, fingerprint: node.fingerprint);
  }

  /// Mở cổng nghe và phục vụ lần lượt từng máy đã ghép đôi tới đồng bộ.
  Future<void> _listen(int session) async {
    final listener = _listener = await node.listen(port: 0);
    unawaited(_serveLoop(session, listener));
  }

  Future<void> _serveLoop(int session, LinkListener listener) async {
    while (_session == session) {
      final cancel = _token();
      try {
        await listener.serveOne(
          wanted: await _wanted(),
          onProgress: (_, _, _) {},
          cancel: cancel,
        );
        if (_session == session) _changes.add(null);
      } catch (e) {
        if (_session != session) return;
        final code = e is LinkError ? e.code : -1;
        // Cổng tự hết hạn sau 10 phút không có kết nối nhưng màn vẫn mở ⇒ mở cổng mới (cùng cổng rao).
        if (code == LinkErrorCode.idleTimeout) {
          listener.dispose();
          try {
            await _listen(session);
          } catch (_) {}
          return;
        }
        if (code == LinkErrorCode.cancelled) return;
        // Lỗi của một phiên (máy kia rớt mạng, lược đồ khác) không đóng cổng.
      } finally {
        _cancels.remove(cancel);
      }
    }
  }

  Future<void> _discoverLoop(int session, LinkDiscovery discovery) async {
    while (_session == session) {
      final cancel = _token();
      try {
        final p = await discovery.next(waitMs: 1000, cancel: cancel);
        if (p == null ||
            _session != session ||
            p.fingerprint == node.fingerprint) {
          continue;
        }
        final peer = TsuLinkPeer(
          fingerprint: p.fingerprint,
          alias: p.alias,
          addr: p.addr,
          paired: p.paired,
        );
        _peers[p.fingerprint] = peer;
        _peerEvents.add(peer);
      } catch (_) {
        if (_session != session) return;
        await Future<void>.delayed(const Duration(seconds: 1));
      } finally {
        _cancels.remove(cancel);
      }
    }
  }

  @override
  Future<void> close() async {
    _open = false;
    _session++;
    _announce?.cancel();
    _announce = null;
    for (final c in List.of(_cancels)) {
      c.cancel();
    }
    _cancels.clear();
    for (final h in List.of(_hosts)) {
      await h.close();
    }
    _listener?.dispose();
    _listener = null;
    _discovery?.dispose();
    _discovery = null;
    _peers.clear();
  }

  @override
  Future<List<TsuLinkDevice>> devices() async {
    try {
      final list = await node.devices();
      return [for (final d in list) _device(d)];
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<bool> removeDevice(String fingerprint) async {
    try {
      final ok = await node.removeDevice(fingerprint: fingerprint);
      _changes.add(null);
      return ok;
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<bool> setDeviceAccess(String fingerprint, TsuLinkAccess access) async {
    try {
      final ok = await node.setDeviceAccess(
        fingerprint: fingerprint,
        access: LinkAccess(
          mode: switch (access.mode) {
            TsuLinkAccessMode.readWrite => LinkAccessMode.readWrite,
            TsuLinkAccessMode.readOnly => LinkAccessMode.readOnly,
            TsuLinkAccessMode.limited => LinkAccessMode.limited,
          },
          tables: access.tables,
          docs: access.docs,
        ),
      );
      _changes.add(null);
      return ok;
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<TsuLinkHost> startHost() async {
    _requireOpen();
    try {
      final h = _Host(this, await node.openPairingHost(port: 0));
      _hosts.add(h);
      return h;
    } catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<TsuLinkDevice> joinQr(String uri, {TsuLinkCancel? cancel}) async {
    _requireOpen();
    final t = _token(cancel);
    try {
      final d = _device(await node.joinQr(uri: uri, cancel: t));
      _changes.add(null);
      return d;
    } catch (e) {
      throw _map(e);
    } finally {
      _cancels.remove(t);
    }
  }

  @override
  Stream<TsuLinkPeer> discover({TsuLinkCancel? cancel}) {
    _requireOpen();
    final out = StreamController<TsuLinkPeer>();
    StreamSubscription<TsuLinkPeer>? sub;
    out.onListen = () {
      for (final p in _peers.values) {
        out.add(p);
      }
      sub = _peerEvents.stream.listen(out.add);
    };
    void stop() {
      sub?.cancel();
      if (!out.isClosed) out.close();
    }

    out.onCancel = stop;
    cancel?.onCancel(stop);
    return out.stream;
  }

  @override
  Future<TsuLinkSas> joinSas(TsuLinkPeer peer, {TsuLinkCancel? cancel}) async {
    _requireOpen();
    final t = _token(cancel);
    try {
      return _Sas(this, await node.joinSas(addr: peer.addr, cancel: t));
    } catch (e) {
      throw _map(e);
    } finally {
      _cancels.remove(t);
    }
  }

  @override
  Stream<TsuLinkProgress> sync(String fingerprint, {TsuLinkCancel? cancel}) {
    final out = StreamController<TsuLinkProgress>();
    final t = _token(cancel);
    out.onListen = () async {
      try {
        _requireOpen();
        final addr = await _addrOf(fingerprint, t);
        await node.syncWith(
          peer: fingerprint,
          addr: addr,
          wanted: await _wanted(),
          onProgress: (item, done, total) {
            if (!out.isClosed) {
              out.add(TsuLinkProgress(item: item, done: done, total: total));
            }
          },
          cancel: t,
        );
        _changes.add(null);
      } catch (e) {
        if (!out.isClosed) out.addError(_map(e));
      } finally {
        _cancels.remove(t);
        if (!out.isClosed) await out.close();
      }
    };
    out.onCancel = t.cancel;
    return out.stream;
  }

  /// Địa chỉ `ip:cổng` của thiết bị đã ghép, chờ khám phá tối đa [findPeerTimeout].
  Future<String> _addrOf(String fingerprint, LinkCancel cancel) async {
    final known = _peers[fingerprint];
    if (known != null) return known.addr;
    final found = Completer<String>();
    final sub = _peerEvents.stream
        .where((p) => p.fingerprint == fingerprint)
        .listen((p) {
          if (!found.isCompleted) found.complete(p.addr);
        });
    try {
      return await found.future.timeout(
        findPeerTimeout,
        onTimeout: () => throw const TsuLinkException(
          TsuLinkException.timeout,
          'không thấy thiết bị trong mạng nội bộ',
        ),
      );
    } finally {
      await sub.cancel();
    }
  }

  Future<List<String>> _wanted() async => await wantedFiles?.call() ?? const [];

  void _requireOpen() {
    if (!_open) {
      throw const TsuLinkException(
        TsuLinkException.cancelled,
        'màn đồng bộ đã đóng',
      );
    }
  }

  /// Thẻ huỷ của `tsulink`, huỷ theo [outer] và theo [close].
  LinkCancel _token([TsuLinkCancel? outer]) {
    final t = LinkCancel();
    _cancels.add(t);
    outer?.onCancel(t.cancel);
    return t;
  }

  static TsuLinkDevice _device(LinkDevice d) => TsuLinkDevice(
    fingerprint: d.fingerprint,
    alias: d.alias,
    pairedAt: DateTime.fromMillisecondsSinceEpoch(d.pairedAt * 1000),
    lastSyncAt: d.lastSyncAt <= 0
        ? null
        : DateTime.fromMillisecondsSinceEpoch(d.lastSyncAt * 1000),
    access: TsuLinkAccess(
      mode: switch (d.access.mode) {
        LinkAccessMode.readWrite => TsuLinkAccessMode.readWrite,
        LinkAccessMode.readOnly => TsuLinkAccessMode.readOnly,
        LinkAccessMode.limited => TsuLinkAccessMode.limited,
      },
      tables: d.access.tables,
      docs: d.access.docs,
    ),
  );

  static Object _map(Object e) => switch (e) {
    TsuLinkException() => e,
    LinkError(:final code, :final message) => TsuLinkException(code, message),
    _ => TsuLinkException(-1, e.toString()),
  };
}

class _Host implements TsuLinkHost {
  _Host(this._c, this._host);

  final LinkNodeController _c;
  final LinkPairingHost _host;
  bool _closed = false;

  @override
  Future<TsuLinkQr> qr() async {
    try {
      final uri = await _host.qrUri(ips: const []);
      return TsuLinkQr(
        uri: uri,
        expiresAt: DateTime.now().add(const Duration(seconds: 120)),
      );
    } catch (e) {
      throw LinkNodeController._map(e);
    }
  }

  @override
  Future<TsuLinkDevice> acceptQr({TsuLinkCancel? cancel}) async {
    final t = _c._token(cancel);
    try {
      final d = LinkNodeController._device(await _host.acceptQr(cancel: t));
      _c._changes.add(null);
      return d;
    } catch (e) {
      throw LinkNodeController._map(e);
    } finally {
      _c._cancels.remove(t);
    }
  }

  @override
  Future<TsuLinkSas> acceptSas({
    Duration wait = const Duration(minutes: 2),
    TsuLinkCancel? cancel,
  }) async {
    final t = _c._token(cancel);
    try {
      final secs = wait.inSeconds.clamp(1, 600);
      return _Sas(_c, await _host.acceptSas(waitSecs: secs, cancel: t));
    } catch (e) {
      throw LinkNodeController._map(e);
    } finally {
      _c._cancels.remove(t);
    }
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _c._hosts.remove(this);
    _host.dispose();
  }
}

class _Sas implements TsuLinkSas {
  _Sas(this._c, this._sas);

  final LinkNodeController _c;
  final LinkSas _sas;

  @override
  String get code => _sas.code;

  @override
  String get peerAlias => _sas.peerAlias;

  @override
  String get peerFingerprint => _sas.peerFingerprint;

  @override
  Future<TsuLinkDevice> finish({required bool confirmed}) async {
    try {
      final d = LinkNodeController._device(
        await _sas.finish(confirmed: confirmed),
      );
      _c._changes.add(null);
      return d;
    } catch (e) {
      throw LinkNodeController._map(e);
    } finally {
      _sas.dispose();
    }
  }
}
