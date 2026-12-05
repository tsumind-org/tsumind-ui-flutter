import 'dart:async';

import 'package:tsumind_ui/tsumind_ui.dart';

/// [TsuLinkController] giả cho test widget: ghi lại mọi lời gọi, test điều khiển kết quả qua `Completer`/`StreamController`.
class FakeLinkController implements TsuLinkController, TsuLinkAccessControl {
  FakeLinkController({List<TsuLinkDevice>? devices})
    : deviceList = devices ?? [];

  List<TsuLinkDevice> deviceList;
  int openCount = 0;
  int closeCount = 0;
  bool isOpen = false;
  Object? openError;
  final calls = <String>[];

  final changesCtl = StreamController<void>.broadcast();
  final syncCtl = <String, StreamController<TsuLinkProgress>>{};
  final discoverCtl = StreamController<TsuLinkPeer>.broadcast();
  Completer<TsuLinkDevice> joinQrResult = Completer();
  Completer<TsuLinkSas> joinSasResult = Completer();
  FakeHost? host;

  @override
  Future<TsuLinkSelf> open() async {
    openCount++;
    calls.add('open');
    if (openError != null) throw openError!;
    isOpen = true;
    return const TsuLinkSelf(
      alias: 'Máy tính văn phòng',
      fingerprint: 'a1b2c3d4e5f60718293a4b5c6d7e8f90',
    );
  }

  @override
  Future<void> close() async {
    closeCount++;
    calls.add('close');
    isOpen = false;
  }

  @override
  Stream<void> get changes => changesCtl.stream;

  @override
  Future<List<TsuLinkDevice>> devices() async => List.of(deviceList);

  @override
  Future<bool> removeDevice(String fingerprint) async {
    calls.add('remove:$fingerprint');
    deviceList.removeWhere((d) => d.fingerprint == fingerprint);
    return true;
  }

  @override
  Future<bool> setDeviceAccess(String fingerprint, TsuLinkAccess access) async {
    final i = deviceList.indexWhere((d) => d.fingerprint == fingerprint);
    calls.add(
      'access:$fingerprint:${access.mode.name}:${access.tables.join('+')}:${access.docs.join('+')}',
    );
    if (i < 0) return false;
    final d = deviceList[i];
    deviceList[i] = TsuLinkDevice(
      fingerprint: d.fingerprint,
      alias: d.alias,
      pairedAt: d.pairedAt,
      lastSyncAt: d.lastSyncAt,
      access: access,
    );
    return true;
  }

  @override
  Future<TsuLinkHost> startHost() async {
    calls.add('startHost');
    return host = FakeHost();
  }

  @override
  Future<TsuLinkDevice> joinQr(String uri, {TsuLinkCancel? cancel}) {
    calls.add('joinQr:$uri');
    return joinQrResult.future;
  }

  @override
  Stream<TsuLinkPeer> discover({TsuLinkCancel? cancel}) {
    calls.add('discover');
    cancel?.onCancel(() => calls.add('discover:cancel'));
    return discoverCtl.stream;
  }

  @override
  Future<TsuLinkSas> joinSas(TsuLinkPeer peer, {TsuLinkCancel? cancel}) {
    calls.add('joinSas:${peer.fingerprint}');
    return joinSasResult.future;
  }

  @override
  Stream<TsuLinkProgress> sync(String fingerprint, {TsuLinkCancel? cancel}) {
    calls.add('sync:$fingerprint');
    final c = syncCtl[fingerprint] = StreamController<TsuLinkProgress>();
    cancel?.onCancel(() => calls.add('sync:cancel:$fingerprint'));
    return c.stream;
  }
}

class FakeHost implements TsuLinkHost {
  bool closed = false;
  int qrCount = 0;
  final acceptQrResult = Completer<TsuLinkDevice>();
  final acceptSasResult = Completer<TsuLinkSas>();
  TsuLinkCancel? qrCancel;

  @override
  Future<TsuLinkQr> qr() async {
    qrCount++;
    return TsuLinkQr(
      uri: 'tsulink://pair?v=1&fp=a1b2&t=$qrCount',
      expiresAt: DateTime.now().add(const Duration(seconds: 120)),
    );
  }

  @override
  Future<TsuLinkDevice> acceptQr({TsuLinkCancel? cancel}) {
    qrCancel = cancel;
    return acceptQrResult.future;
  }

  @override
  Future<TsuLinkSas> acceptSas({
    Duration wait = const Duration(minutes: 2),
    TsuLinkCancel? cancel,
  }) => acceptSasResult.future;

  @override
  Future<void> close() async => closed = true;
}

class FakeSas implements TsuLinkSas {
  FakeSas({this.code = '482913', this.peerAlias = 'Điện thoại của An'});

  @override
  final String code;
  @override
  final String peerAlias;
  @override
  String get peerFingerprint => 'ffee0011';

  bool? confirmed;

  @override
  Future<TsuLinkDevice> finish({required bool confirmed}) async {
    this.confirmed = confirmed;
    if (!confirmed) {
      throw const TsuLinkException(TsuLinkException.pairingRejected);
    }
    return TsuLinkDevice(
      fingerprint: peerFingerprint,
      alias: peerAlias,
      pairedAt: DateTime.utc(2026, 12, 4),
    );
  }
}

final sampleDevices = [
  TsuLinkDevice(
    fingerprint: 'aa11',
    alias: 'Điện thoại của An',
    pairedAt: DateTime.utc(2026, 11, 1),
    // Giờ địa phương ⇒ golden giống nhau ở mọi múi giờ.
    lastSyncAt: DateTime(2026, 12, 3, 12),
  ),
  TsuLinkDevice(
    fingerprint: 'bb22',
    alias: 'Máy tính bảng',
    pairedAt: DateTime.utc(2026, 11, 20),
    access: TsuLinkAccess.readOnly,
  ),
];

/// Mục app khai cho quyền "Giới hạn".
const sampleAccessItems = [
  TsuLinkAccessItem.table('giao_dich', 'Sổ thu chi'),
  TsuLinkAccessItem.table('danh_muc', 'Danh mục'),
  TsuLinkAccessItem.doc('ghi_chu', 'Ghi chú'),
];
