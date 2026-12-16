/// Số bản phát hành app đang chậm (`k`), APP_INTEGRITY.md mục 2.6.
///
/// [recent] và [latest] lấy từ bản kê **đã kiểm chữ ký** (ưu tiên `platforms.<nền tảng>`); hàm không gọi mạng.
/// - Có [recent]: `k` = số phiên bản khác nhau lớn hơn [current].
/// - Thiếu [recent] mà [current] < [latest]: `k` = 1 (không đoán số bản từ hiệu số phiên bản).
/// - Không đọc được bản kê hoặc phiên bản đang chạy: `k` = 0 (không biết thì không báo).
int demBanCham({
  required String current,
  List<String>? recent,
  String? latest,
}) {
  final cur = _Version.tryParse(current);
  if (cur == null) return 0;
  bool newer(_Version v) => v.compareTo(cur) > 0;

  final listed = {
    for (final s in recent ?? const <String>[]) ?_Version.tryParse(s),
  };
  if (listed.isNotEmpty) {
    // Bỏ trùng theo giá trị: `26.12.0101` và `26.12.101` là một bản.
    final distinct = <_Version>[];
    for (final v in listed.where(newer)) {
      if (distinct.every((d) => d.compareTo(v) != 0)) distinct.add(v);
    }
    return distinct.length;
  }

  final top = latest == null ? null : _Version.tryParse(latest);
  return top != null && newer(top) ? 1 : 0;
}

/// `YY.M.DDNN[-beta.N|-rc.N][+build]` (VERSIONING.md mục 2); bỏ qua `+build`.
class _Version implements Comparable<_Version> {
  const _Version(this.parts, this.stage, this.stageNumber);

  final List<int> parts;

  /// 0 = beta, 1 = rc, 2 = chính thức.
  final int stage;
  final int stageNumber;

  static final _pattern = RegExp(
    r'^(\d{1,9})\.(\d{1,9})\.(\d{1,9})(?:-(beta|rc)\.(\d{1,9}))?(?:\+[0-9A-Za-z.-]+)?$',
  );

  static _Version? tryParse(String s) {
    final m = _pattern.firstMatch(s);
    if (m == null) return null;
    return _Version(
      [for (var i = 1; i <= 3; i++) int.parse(m[i]!)],
      switch (m[4]) {
        'beta' => 0,
        'rc' => 1,
        _ => 2,
      },
      int.parse(m[5] ?? '0'),
    );
  }

  @override
  int compareTo(_Version other) {
    for (var i = 0; i < 3; i++) {
      final c = parts[i].compareTo(other.parts[i]);
      if (c != 0) return c;
    }
    final c = stage.compareTo(other.stage);
    return c != 0 ? c : stageNumber.compareTo(other.stageNumber);
  }
}
