/// Phiên bản app theo khuôn `YY.M.DDNN` hoặc `YY.M.DDNN-beta.N` (VERSIONING mục 2).
class TsuAppVersion implements Comparable<TsuAppVersion> {
  const TsuAppVersion._(this.text, this._core, this._beta);

  static final _khuon = RegExp(
    r'^(\d{2})\.([1-9]|1[0-2])\.(\d{4})(?:-beta\.([1-9]\d{0,3}))?$',
  );

  final String text;
  final int _core;

  /// Số thứ tự bản thử; `null` = bản chính thức.
  final int? _beta;

  bool get isBeta => _beta != null;

  /// `null` khi sai khuôn, ví dụ bản tự dựng: không biết thì không khoá.
  static TsuAppVersion? tryParse(String? s) {
    final m = s == null ? null : _khuon.firstMatch(s);
    if (m == null) return null;
    final core =
        (int.parse(m[1]!) * 100 + int.parse(m[2]!)) * 10000 + int.parse(m[3]!);
    return TsuAppVersion._(s!, core, m[4] == null ? null : int.parse(m[4]!));
  }

  @override
  int compareTo(TsuAppVersion other) {
    if (_core != other._core) return _core.compareTo(other._core);
    const chinhThuc = 1 << 30; // bản chính thức đứng sau mọi bản thử cùng số
    return (_beta ?? chinhThuc).compareTo(other._beta ?? chinhThuc);
  }

  @override
  String toString() => text;
}
