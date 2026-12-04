import '../badge/tsu_badge_kind.dart';
import 'tsu_license.dart';

/// Thời hạn Pro mà phần nhắc gia hạn (PRODUCT_POLICY 7.6) cần.
abstract interface class TsuProTerm {
  /// `null` khi không có Pro hoặc không rõ ngày hết hạn.
  DateTime? get proUntil;
}

/// Quyền lợi trên thiết bị (PRODUCT_POLICY 3.6, 7.4): từ `.tsulic`
/// ([TsuProStatus.fromLicenses]) hoặc do app dựng từ thư viện cửa hàng.
class TsuProStatus implements TsuProTerm {
  const TsuProStatus({this.proUntil, this.donor = false}) : _activeNow = false;

  /// Cửa hàng báo gói Pro đang hiệu lực nhưng không cho biết ngày hết hạn (Play
  /// Billing phía app) ⇒ có Pro, không nhắc gia hạn. App `MUST` hỏi lại cửa
  /// hàng mỗi lần mở, không lưu trạng thái này.
  const TsuProStatus.activeNow({this.donor = false})
    : proUntil = null,
      _activeNow = true;

  /// [licenses] đã qua [TsuLicenseVerifier].
  factory TsuProStatus.fromLicenses(Iterable<TsuLicense> licenses) {
    var status = free;
    for (final l in licenses) {
      status = status.merge(switch (l.kind) {
        TsuLicenseKind.pro => TsuProStatus(proUntil: l.proUntil),
        TsuLicenseKind.donor => const TsuProStatus(donor: true),
      });
    }
    return status;
  }

  static const free = TsuProStatus();

  @override
  final DateTime? proUntil;

  /// Đã ủng hộ (vĩnh viễn).
  final bool donor;
  final bool _activeNow;

  bool isPro(DateTime now) =>
      _activeNow || (proUntil?.isAfter(now.toUtc()) ?? false);

  /// Huy hiệu được hiện: quyền lợi đang có, lọc theo lựa chọn [display] của
  /// người dùng (PRODUCT_POLICY 4.1; [TsuBadgeKind.none] = ẩn).
  TsuBadgeKind badge(
    DateTime now, {
    TsuBadgeKind display = TsuBadgeKind.both,
  }) => switch ((isPro(now) && display.showsPro, donor && display.showsDonor)) {
    (true, true) => TsuBadgeKind.both,
    (true, false) => TsuBadgeKind.pro,
    (false, true) => TsuBadgeKind.donor,
    (false, false) => TsuBadgeKind.none,
  };

  /// Gộp hai nguồn (ví dụ cửa hàng và `.tsulic`): lấy thời hạn xa hơn.
  TsuProStatus merge(TsuProStatus other) {
    final donor = this.donor || other.donor;
    if (_activeNow || other._activeNow) {
      return TsuProStatus.activeNow(donor: donor);
    }
    final a = proUntil, b = other.proUntil;
    return TsuProStatus(
      proUntil: a == null || (b != null && b.isAfter(a)) ? b : a,
      donor: donor,
    );
  }
}
