/// Huy hiệu cần vẽ (PRODUCT_POLICY 4.1).
enum TsuBadgeKind {
  none,
  pro,
  donor,
  both;

  /// Giá trị lạ ⇒ [none] (đóng an toàn: không tự hiện huy hiệu không rõ).
  static TsuBadgeKind parse(Object? raw) => switch (raw) {
    'pro' => pro,
    'donor' => donor,
    'both' => both,
    _ => none,
  };

  bool get showsPro => this == pro || this == both;
  bool get showsDonor => this == donor || this == both;
}
