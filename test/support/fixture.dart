import 'dart:convert';

/// Mốc thời gian chung của test.
final testNow = DateTime.utc(2026, 11, 20);

/// Giây Unix của [t].
int secs(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;

/// base64url không đệm `=`.
String b64(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');
