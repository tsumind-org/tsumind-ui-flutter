/// Phiên bản app theo khuôn `YY.M.DDNN`, thêm `-beta.N` hoặc `-rc.N` cho bản thử (VERSIONING mục 2).
class TsuAppVersion implements Comparable<TsuAppVersion> {
  const TsuAppVersion._(this.text, this._core, this._pre);

  static final _khuon = RegExp(
    r'^(\d{2})\.([1-9]|1[0-2])\.(\d{4})(?:-(beta|rc)\.([1-9]\d{0,3}))?$',
  );

  final String text;
  final int _core;

  /// Thứ tự trong cùng số bản: beta, rồi rc, rồi bản chính thức.
  final int _pre;

  static const _rc = 10000;
  static const _chinhThuc = 20000;

  bool get isPrerelease => _pre < _chinhThuc;

  /// `null` khi sai khuôn, ví dụ bản tự dựng: không biết thì không khoá.
  static TsuAppVersion? tryParse(String? s) {
    final m = s == null ? null : _khuon.firstMatch(s);
    if (m == null) return null;
    final core =
        (int.parse(m[1]!) * 100 + int.parse(m[2]!)) * 10000 + int.parse(m[3]!);
    final pre = switch (m[4]) {
      'beta' => int.parse(m[5]!),
      'rc' => _rc + int.parse(m[5]!),
      _ => _chinhThuc,
    };
    return TsuAppVersion._(s!, core, pre);
  }

  @override
  int compareTo(TsuAppVersion other) {
    if (_core != other._core) return _core.compareTo(other._core);
    return _pre.compareTo(other._pre);
  }

  @override
  String toString() => text;
}
