// Safe reads of the server JSON, the way `/ui` reads it: a missing or odd field never throws.

const flowStatuses = ['confirmed', 'unsure', 'unknown'];

Map<String, dynamic> asMap(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : const <String, dynamic>{};

List<dynamic> asList(Object? v) => v is List ? v : const [];

String str(Object? v) => v == null ? '' : '$v';

bool isNum(Object? v) => v is num && v.isFinite;

/// `fixed()`: a number with [k] decimals, or a dash.
String fixed(Object? v, int k) => isNum(v) ? (v as num).toStringAsFixed(k) : '—';

int toInt(Object? v, [int d = 0]) => isNum(v) ? (v as num).round() : d;

/// confirmed / unsure / unknown; anything else counts as unknown.
String statusOf(Map<String, dynamic> p) {
  final s = p['status'];
  return flowStatuses.contains(s) ? s as String : 'unknown';
}

/// [x1, y1, x2, y2], or null when the server sent something else.
List<double>? boxOf(Object? v) {
  if (v is! List || v.length != 4 || !v.every(isNum)) return null;
  return v.map((e) => (e as num).toDouble()).toList();
}

List<String> strings(Object? v) =>
    asList(v).where((e) => e != null).map((e) => '$e').toList();

List<Map<String, dynamic>> maps(Object? v) =>
    asList(v).whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
