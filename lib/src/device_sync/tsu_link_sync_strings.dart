import 'tsu_link_controller.dart';

/// Chữ của màn "Đồng bộ thiết bị". Chỉ tiếng Việt (ADR-0021 bộ quy ước); app truyền bản khác qua
/// [TsuLinkSyncScreen.strings] khi có Phase thêm ngôn ngữ.
class TsuLinkSyncStrings {
  const TsuLinkSyncStrings({
    required this.title,
    required this.thisDevice,
    required this.fingerprintPrefix,
    required this.pairedDevices,
    required this.noDevices,
    required this.neverSynced,
    required this.lastSyncPrefix,
    required this.sync,
    required this.cancel,
    required this.close,
    required this.syncedWith,
    required this.removeDevice,
    required this.removeConfirm,
    required this.remove,
    required this.addDevice,
    required this.showQr,
    required this.showQrHint,
    required this.scanQr,
    required this.scanQrHint,
    required this.compareCode,
    required this.compareCodeHint,
    required this.qrExpiresIn,
    required this.qrExpired,
    required this.newQr,
    required this.useCodeInstead,
    required this.waitingForCode,
    required this.searching,
    required this.noPeers,
    required this.sasTitle,
    required this.sasBody,
    required this.match,
    required this.noMatch,
    required this.pairedWith,
    required this.opening,
    required this.idlePaused,
    required this.backgroundPaused,
    required this.resume,
    required this.retry,
    required this.errExpired,
    required this.errTimeout,
    required this.errLocked,
    required this.errRejected,
    required this.errSchema,
    required this.errClock,
    required this.errInvalid,
    required this.errStorage,
    required this.errOther,
    this.deviceAccess = 'Quyền của thiết bị',
    this.accessIntroPrefix = 'Máy này nhận gì từ ',
    this.accessIntroSuffix =
        '. Quyền được kiểm trên máy này và áp dụng từ lần đồng bộ kế tiếp.',
    this.accessReadWrite = 'Đọc và ghi',
    this.accessReadWriteHint = 'Nhận mọi thay đổi từ thiết bị này.',
    this.accessReadOnly = 'Chỉ đọc',
    this.accessReadOnlyHint = 'Thiết bị này chỉ nhận dữ liệu, không thay đổi được dữ liệu trên máy này.',
    this.accessLimited = 'Giới hạn',
    this.accessLimitedHint = 'Chỉ nhận thay đổi của các mục đã chọn.',
    this.accessLimitedPrefix = 'Giới hạn: ',
    this.save = 'Lưu',
    this.accessSavedPrefix = 'Đã lưu quyền của ',
  });

  static const vi = TsuLinkSyncStrings(
    title: 'Đồng bộ thiết bị',
    thisDevice: 'Máy này',
    fingerprintPrefix: 'Vân tay: ',
    pairedDevices: 'Thiết bị đã ghép đôi',
    noDevices:
        'Chưa ghép đôi thiết bị nào. Bấm "Thêm thiết bị" trên cả hai máy, '
        'hai máy cùng mạng Wi-Fi.',
    neverSynced: 'Chưa đồng bộ lần nào',
    lastSyncPrefix: 'Đồng bộ lần cuối: ',
    sync: 'Đồng bộ',
    cancel: 'Huỷ',
    close: 'Đóng',
    syncedWith: 'Đã đồng bộ với ',
    removeDevice: 'Gỡ thiết bị',
    removeConfirm:
        'Máy này sẽ không đồng bộ với thiết bị đó nữa cho tới khi ghép đôi lại. '
        'Dữ liệu đã có trên hai máy giữ nguyên.',
    remove: 'Gỡ',
    addDevice: 'Thêm thiết bị',
    showQr: 'Hiện mã QR',
    showQrHint: 'Máy kia quét mã này',
    scanQr: 'Quét mã QR',
    scanQrHint: 'Quét mã đang hiện trên máy kia',
    compareCode: 'So mã số',
    compareCodeHint: 'Khi máy không có camera',
    qrExpiresIn: 'Mã hết hạn sau ',
    qrExpired: 'Mã đã hết hạn.',
    newQr: 'Tạo mã mới',
    useCodeInstead: 'Dùng mã số',
    waitingForCode:
        'Trên máy kia chọn Thêm thiết bị → So mã số rồi chọn máy này.',
    searching: 'Đang tìm thiết bị cùng mạng…',
    noPeers:
        'Chưa thấy thiết bị nào. Trên máy kia mở Thêm thiết bị → Hiện mã QR '
        '→ Dùng mã số.',
    sasTitle: 'So mã số',
    sasBody: 'Mã này có giống mã đang hiện trên ',
    match: 'Khớp',
    noMatch: 'Không khớp',
    pairedWith: 'Đã ghép đôi với ',
    opening: 'Đang mở cổng đồng bộ…',
    idlePaused:
        'Đã tạm dừng đồng bộ sau 10 phút không dùng, máy này không còn nhận '
        'kết nối.',
    backgroundPaused: 'Đã tạm dừng đồng bộ khi app chạy nền.',
    resume: 'Tiếp tục',
    retry: 'Thử lại',
    errExpired: 'Mã ghép đôi đã hết hạn hoặc đã dùng. Hãy tạo mã mới.',
    errTimeout: 'Không kết nối được. Kiểm tra hai máy cùng mạng Wi-Fi.',
    errLocked: 'Sai mã quá 5 lần. Ghép đôi tạm khoá 10 phút.',
    errRejected: 'Máy kia từ chối hoặc chưa ghép đôi với máy này.',
    errSchema:
        'Hai máy đang dùng phiên bản app khác nhau. Hãy cập nhật app trên cả '
        'hai máy rồi thử lại.',
    errClock: 'Đồng hồ hai máy lệch quá 1 giờ. Hãy chỉnh lại giờ rồi thử lại.',
    errInvalid: 'Mã QR không đúng. Hãy quét lại mã của app này.',
    errStorage: 'Không mở được kho đồng bộ của máy này.',
    errOther: 'Đồng bộ không thành công. Hãy thử lại.',
  );

  final String title;
  final String thisDevice;
  final String fingerprintPrefix;
  final String pairedDevices;
  final String noDevices;
  final String neverSynced;
  final String lastSyncPrefix;
  final String sync;
  final String cancel;
  final String close;
  final String syncedWith;
  final String removeDevice;
  final String removeConfirm;
  final String remove;
  final String addDevice;
  final String showQr;
  final String showQrHint;
  final String scanQr;
  final String scanQrHint;
  final String compareCode;
  final String compareCodeHint;
  final String qrExpiresIn;
  final String qrExpired;
  final String newQr;
  final String useCodeInstead;
  final String waitingForCode;
  final String searching;
  final String noPeers;
  final String sasTitle;

  /// Ghép với tên máy kia và dấu "?".
  final String sasBody;
  final String match;
  final String noMatch;
  final String pairedWith;
  final String opening;
  final String idlePaused;
  final String backgroundPaused;
  final String resume;
  final String retry;
  final String errExpired;
  final String errTimeout;
  final String errLocked;
  final String errRejected;
  final String errSchema;
  final String errClock;
  final String errInvalid;
  final String errStorage;
  final String errOther;
  final String deviceAccess;
  final String accessIntroPrefix;

  /// Ghép sau tên máy kia.
  final String accessIntroSuffix;
  final String accessReadWrite;
  final String accessReadWriteHint;
  final String accessReadOnly;
  final String accessReadOnlyHint;
  final String accessLimited;
  final String accessLimitedHint;

  /// Trước danh sách mục trên dòng thiết bị.
  final String accessLimitedPrefix;
  final String save;

  /// Ghép với tên máy kia.
  final String accessSavedPrefix;

  /// Thông điệp cho lỗi; `null` khi người dùng tự huỷ (không báo).
  String? error(Object e) {
    if (e is! TsuLinkException) return errOther;
    return switch (e.kind) {
      TsuLinkErrorKind.cancelled => null,
      TsuLinkErrorKind.expired => errExpired,
      TsuLinkErrorKind.timeout || TsuLinkErrorKind.idleTimeout => errTimeout,
      TsuLinkErrorKind.locked => errLocked,
      TsuLinkErrorKind.rejected => errRejected,
      TsuLinkErrorKind.schemaMismatch => errSchema,
      TsuLinkErrorKind.clockSkew => errClock,
      TsuLinkErrorKind.invalidInput => errInvalid,
      TsuLinkErrorKind.storage => errStorage,
      TsuLinkErrorKind.other => errOther,
    };
  }
}
