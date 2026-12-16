/// Danh sách trắng URL được mở ra ngoài app, ghim trong mã (PRODUCT_POLICY 3.9, mẫu `UNG_HO_VA_MO_NGOAI_APP.md` mục 3).
///
/// Luôn kiểm trên CHUỖI GỐC: `Uri.parse` tự giải mã `%74` thành `t` và gộp `..`, nên một `Uri` đã phân tích không còn đủ
/// thông tin để kiểm. [check] trả `Uri` đã phân tích; chỉ được mở `Uri` đó, không mở chuỗi gốc.
final class TsuLinkPolicy {
  /// [applicationId] và [microsoftStoreId] là mã của CHÍNH app, chỉ cần khi app mở trang cửa hàng của mình.
  const TsuLinkPolicy({this.applicationId, this.microsoftStoreId});

  /// applicationId trên Google Play.
  final String? applicationId;

  /// Mã sản phẩm trên Microsoft Store.
  final String? microsoftStoreId;

  static const _domain = 'tsumind.com';
  static final _shape = RegExp(
    r'^([A-Za-z][A-Za-z0-9+.-]*)://([^/?#]*)([^?#]*)(\?[^#]*)?(#.*)?$',
  );
  static final _httpsAuthority = RegExp(r'^([A-Za-z0-9.-]+)(:443)?$');
  static final _label = RegExp(r'^[a-z0-9]([a-z0-9-]*[a-z0-9])?$');
  static final _storeId = RegExp(r'^[A-Za-z0-9]+([._][A-Za-z0-9]+)*$');

  /// `Uri` được phép mở, hoặc `null` nếu [raw] ngoài danh sách trắng.
  Uri? check(String raw) {
    if (raw.codeUnits.any((c) => c <= 0x20 || c >= 0x7f || c == 0x5c)) {
      return null;
    }
    final m = _shape.firstMatch(raw);
    if (m == null) return null;
    final scheme = m[1]!.toLowerCase();
    final authority = m[2]!;
    if (authority.contains('%') || authority.contains('@')) return null;
    final path = m[3]!, query = m[4] ?? '', fragment = m[5] ?? '';
    final rest = '$authority$path$query$fragment';
    final uri = Uri.tryParse(raw);
    if (uri == null) return null;

    final app = applicationId, ms = microsoftStoreId;
    switch (scheme) {
      case 'https':
        final host = _httpsAuthority.firstMatch(authority)?[1]?.toLowerCase();
        if (host == null || host != uri.host || uri.port != 443) return null;
        final labels = host.split('.');
        if (labels.any((l) => !_label.hasMatch(l) || l.startsWith('xn--'))) {
          return null;
        }
        if (host == _domain || host.endsWith('.$_domain')) return uri;
        if (fragment.isNotEmpty) return null;
        if (host == 'play.google.com' &&
            _validId(app) &&
            path == '/store/apps/details' &&
            query == '?id=$app') {
          return uri;
        }
        if (host == 'apps.microsoft.com' &&
            _validId(ms) &&
            path == '/detail/$ms' &&
            query.isEmpty) {
          return uri;
        }
      case 'market':
        if (_validId(app) && rest == 'details?id=$app') return uri;
      case 'ms-windows-store':
        if (_validId(ms) && rest == 'pdp/?productid=$ms') return uri;
    }
    return null;
  }

  /// [raw] có trong danh sách trắng không.
  bool isAllowed(String raw) => check(raw) != null;

  static bool _validId(String? id) => id != null && _storeId.hasMatch(id);
}
