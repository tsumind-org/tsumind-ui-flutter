// Giao diện trừu tượng của màn "Đồng bộ thiết bị" (ADR-0003, LOCAL_SYNC.md mục 8).
//
// Kiểu ở đây thuần Dart: `tsumind_ui` không kéo thư viện native. Cài đặt bọc `LinkNode` của `tsulink` nằm ở gói con
// `packages/tsumind_ui_link`; app có lõi Rust riêng tự cài [TsuLinkController]. Mật mã, giao thức thuộc `tsulink` (L7).

import 'dart:async';

/// Máy đang chạy app.
class TsuLinkSelf {
  const TsuLinkSelf({required this.alias, required this.fingerprint});

  /// Tên hiển thị.
  final String alias;

  /// Vân tay (chuỗi hex của `tsulink`).
  final String fingerprint;
}

/// Kiểu quyền GHI của một thiết bị ở máy này (`LinkAccessMode` của `tsulink`, ADR-0008 của tsulink).
enum TsuLinkAccessMode {
  /// Nhận mọi bản ghi, mọi tài liệu từ thiết bị đó (mặc định).
  readWrite,

  /// Không nhận thay đổi nào từ thiết bị đó; thiết bị đó vẫn nhận dữ liệu của máy này.
  readOnly,

  /// Chỉ nhận bản ghi của [TsuLinkAccess.tables] và tài liệu có mã trong [TsuLinkAccess.docs].
  limited,
}

/// Máy này nhận gì từ một thiết bị đã ghép. Kiểm ở bên NHẬN (máy này), không phụ thuộc máy kia.
class TsuLinkAccess {
  const TsuLinkAccess({
    required this.mode,
    this.tables = const [],
    this.docs = const [],
  });

  /// Đọc và ghi (mặc định của `tsulink`).
  static const readWrite = TsuLinkAccess(mode: TsuLinkAccessMode.readWrite);

  /// Chỉ đọc.
  static const readOnly = TsuLinkAccess(mode: TsuLinkAccessMode.readOnly);

  final TsuLinkAccessMode mode;

  /// Bảng được ghi; chỉ dùng khi [mode] là [TsuLinkAccessMode.limited].
  final List<String> tables;

  /// Mã tài liệu Automerge được ghi; chỉ dùng khi [mode] là [TsuLinkAccessMode.limited].
  final List<String> docs;

  @override
  bool operator ==(Object other) =>
      other is TsuLinkAccess &&
      other.mode == mode &&
      _sameSet(other.tables, tables) &&
      _sameSet(other.docs, docs);

  @override
  int get hashCode => Object.hash(
    mode,
    Object.hashAllUnordered(tables.toSet()),
    Object.hashAllUnordered(docs.toSet()),
  );

  static bool _sameSet(List<String> a, List<String> b) {
    final x = a.toSet();
    final y = b.toSet();
    return x.length == y.length && x.containsAll(y);
  }
}

/// Một mục app cho phép chọn khi đặt quyền "Giới hạn": một bảng hoặc một tài liệu, kèm tên hiện cho người dùng.
class TsuLinkAccessItem {
  /// Bảng `tsulink` có tên [id].
  const TsuLinkAccessItem.table(this.id, this.label) : isDoc = false;

  /// Tài liệu Automerge có mã [id].
  const TsuLinkAccessItem.doc(this.id, this.label) : isDoc = true;

  final String id;

  /// Tên dễ hiểu, vd. "Sổ thu chi".
  final String label;

  /// `true` ⇒ tài liệu, `false` ⇒ bảng.
  final bool isDoc;
}

/// Cài đặt [TsuLinkController] nào đặt được quyền theo thiết bị thì cài thêm giao diện này; màn
/// [TsuLinkSyncScreen] khi đó hiện mục "Quyền của thiết bị". Tách riêng để không phá cài đặt cũ.
abstract interface class TsuLinkAccessControl {
  /// Đặt quyền GHI của thiết bị [fingerprint] ở máy này; `false` nếu không có thiết bị đó. Có hiệu lực từ phiên
  /// đồng bộ kế tiếp (thư viện tải lại nhật ký của thiết bị đó từ đầu).
  Future<bool> setDeviceAccess(String fingerprint, TsuLinkAccess access);
}

/// Thiết bị đã ghép đôi.
class TsuLinkDevice {
  const TsuLinkDevice({
    required this.fingerprint,
    required this.alias,
    required this.pairedAt,
    this.lastSyncAt,
    this.access = TsuLinkAccess.readWrite,
  });

  final String fingerprint;
  final String alias;

  /// Lúc ghép đôi.
  final DateTime pairedAt;

  /// Lần đồng bộ gần nhất, `null` nếu chưa đồng bộ lần nào.
  final DateTime? lastSyncAt;

  /// Máy này nhận gì từ thiết bị đó.
  final TsuLinkAccess access;
}

/// Thiết bị nghe thấy trong mạng nội bộ qua khám phá.
class TsuLinkPeer {
  const TsuLinkPeer({
    required this.fingerprint,
    required this.alias,
    required this.addr,
    required this.paired,
  });

  final String fingerprint;
  final String alias;

  /// `ip:cổng`.
  final String addr;

  /// Đã ghép đôi với máy này chưa.
  final bool paired;
}

/// Mã QR ghép đôi: URI dùng một lần, hết hạn ở [expiresAt] (120 giây, LOCAL_SYNC mục 3).
class TsuLinkQr {
  const TsuLinkQr({required this.uri, required this.expiresAt});

  final String uri;
  final DateTime expiresAt;
}

/// Tiến độ đồng bộ: [done]/[total] của mục [item] (mã tệp hoặc giai đoạn do thư viện đặt).
class TsuLinkProgress {
  const TsuLinkProgress({
    required this.item,
    required this.done,
    required this.total,
  });

  final String item;
  final int done;
  final int total;

  /// 0..1, `null` khi chưa biết tổng.
  double? get fraction => total <= 0 ? null : (done / total).clamp(0.0, 1.0);
}

/// Phiên so 6 chữ số đang chờ người dùng xác nhận.
abstract interface class TsuLinkSas {
  /// Mã để hai người so (6 chữ số).
  String get code;

  String get peerAlias;

  String get peerFingerprint;

  /// "Khớp" (`true`) hay "Không khớp" (`false`); gọi đúng một lần. Khớp ở cả hai máy ⇒ trả thiết bị vừa ghép.
  Future<TsuLinkDevice> finish({required bool confirmed});
}

/// Cổng ghép đôi tạm của máy này (hiện QR hoặc chờ máy khác so mã số).
abstract interface class TsuLinkHost {
  /// Tạo mã QR mới (mã cũ hết hiệu lực).
  Future<TsuLinkQr> qr();

  /// Chờ máy kia quét QR vừa tạo.
  Future<TsuLinkDevice> acceptQr({TsuLinkCancel? cancel});

  /// Chờ máy kia nối để so mã số, tối đa [wait] (trần 10 phút).
  Future<TsuLinkSas> acceptSas({
    Duration wait = const Duration(minutes: 2),
    TsuLinkCancel? cancel,
  });

  /// Đóng cổng ghép đôi.
  Future<void> close();
}

/// Phần nối màn [TsuLinkSyncScreen] với thư viện đồng bộ.
///
/// L4: màn gọi [open] khi hiện (mở cổng đồng bộ, rao máy này, phục vụ máy khác) và [close] khi rời màn hoặc 10 phút
/// không hoạt động. Ngoài khoảng đó cài đặt KHÔNG được giữ cổng nghe hay khám phá. Lỗi ném [TsuLinkException].
abstract interface class TsuLinkController {
  /// Mở cổng đồng bộ; trả máy này. Gọi lại sau [close] được.
  Future<TsuLinkSelf> open();

  /// Đóng cổng nghe, khám phá, cổng ghép đôi; huỷ mọi thao tác đang chờ. Gọi nhiều lần không lỗi.
  Future<void> close();

  /// Báo khi danh sách thiết bị đổi (máy khác vừa đồng bộ hoặc ghép đôi với máy này).
  Stream<void> get changes;

  Future<List<TsuLinkDevice>> devices();

  Future<bool> removeDevice(String fingerprint);

  /// Mở cổng ghép đôi tạm.
  Future<TsuLinkHost> startHost();

  /// Ghép đôi bằng URI quét từ QR của máy kia.
  Future<TsuLinkDevice> joinQr(String uri, {TsuLinkCancel? cancel});

  /// Thiết bị cùng app trong mạng nội bộ; dừng khi [cancel] huỷ.
  Stream<TsuLinkPeer> discover({TsuLinkCancel? cancel});

  /// Nối tới cổng ghép đôi của [peer] để so mã số.
  Future<TsuLinkSas> joinSas(TsuLinkPeer peer, {TsuLinkCancel? cancel});

  /// Đồng bộ với thiết bị đã ghép [fingerprint]; luồng đóng khi xong, lỗi thì ném [TsuLinkException].
  Stream<TsuLinkProgress> sync(String fingerprint, {TsuLinkCancel? cancel});
}

/// Thẻ huỷ thao tác đang chờ (nút "Huỷ", rời màn).
class TsuLinkCancel {
  final _listeners = <void Function()>[];
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    for (final f in List.of(_listeners)) {
      f();
    }
    _listeners.clear();
  }

  /// Gọi [f] khi huỷ (ngay lập tức nếu đã huỷ).
  void onCancel(void Function() f) {
    if (_cancelled) {
      f();
    } else {
      _listeners.add(f);
    }
  }
}

/// Nhóm lỗi để màn chọn thông điệp.
enum TsuLinkErrorKind {
  expired,
  timeout,
  idleTimeout,
  locked,
  rejected,
  schemaMismatch,
  clockSkew,
  cancelled,
  invalidInput,
  storage,
  other,
}

/// Lỗi đồng bộ; [code] khớp `LinkErrorCode` / C ABI của `tsulink` (chỉ thêm, không đổi).
class TsuLinkException implements Exception {
  const TsuLinkException(this.code, [this.message = '']);

  final int code;

  /// Chi tiết kỹ thuật (không hiện nguyên văn cho người dùng).
  final String message;

  static const expired = 4;
  static const timeout = 9;
  static const idleTimeout = 10;
  static const locked = 14;
  static const pairingRejected = 15;
  static const schemaMismatch = 17;
  static const clockSkew = 18;
  static const cancelled = 20;
  static const invalidInput = 21;
  static const storageKey = 24;
  static const storageKeyRequired = 25;

  TsuLinkErrorKind get kind => switch (code) {
    expired => TsuLinkErrorKind.expired,
    timeout => TsuLinkErrorKind.timeout,
    idleTimeout => TsuLinkErrorKind.idleTimeout,
    locked => TsuLinkErrorKind.locked,
    pairingRejected => TsuLinkErrorKind.rejected,
    schemaMismatch => TsuLinkErrorKind.schemaMismatch,
    clockSkew => TsuLinkErrorKind.clockSkew,
    cancelled => TsuLinkErrorKind.cancelled,
    invalidInput => TsuLinkErrorKind.invalidInput,
    storageKey || storageKeyRequired => TsuLinkErrorKind.storage,
    _ => TsuLinkErrorKind.other,
  };

  @override
  String toString() =>
      'TsuLinkException($code${message.isEmpty ? '' : ': $message'})';
}
