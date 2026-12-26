/// Forgiving readers: servers send numbers as strings and leave keys out.
int readInt(Object? v) {
  if (v is int) return v;
  if (v is num) return v.round();
  if (v is String) return num.tryParse(v.replaceAll(',', '').trim())?.round() ?? 0;
  return 0;
}

String readString(Object? v) => v == null ? '' : '$v';

Map<String, dynamic> readMap(Object? v) => v is Map ? v.cast<String, dynamic>() : const {};
