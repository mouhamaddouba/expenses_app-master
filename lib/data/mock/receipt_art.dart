// Pure Dart: draws demo receipts and avatars as SVG text.
// Shared by the in-app demo backend and backend/bin/server.dart.
import 'dart:math' as math;

String _esc(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

String _yen(int v) {
  final s = v.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return 'JPY ${b.toString()}';
}

/// A thermal-paper receipt as an SVG document.
String receiptSvg({
  required String id,
  required String shop,
  required String date,
  required int amount,
  required List<String> items,
  required int seed,
}) {
  const w = 240.0;
  final rnd = math.Random(seed);
  final lines = <String>[];
  var y = 78.0;
  var left = amount;
  for (var i = 0; i < items.length; i++) {
    final last = i == items.length - 1;
    final part = last ? left : ((amount / items.length) * (0.6 + rnd.nextDouble() * 0.6)).round() ~/ 10 * 10;
    left -= part;
    lines.add('<text x="22" y="$y" font-family="IBM Plex Sans Arabic" font-size="11" fill="#3a3340">${_esc(items[i])}</text>'
        '<text x="${w - 22}" y="$y" font-family="IBM Plex Sans Arabic" font-size="11" fill="#3a3340" text-anchor="end">${_esc(_yen(math.max(part, 0)))}</text>');
    y += 20;
  }
  final totalY = y + 26;
  final barsY = totalY + 30;
  final h = barsY + 64;
  final bars = StringBuffer();
  var x = 34.0;
  while (x < w - 34) {
    final bw = 1.0 + rnd.nextInt(3);
    bars.write('<rect x="$x" y="$barsY" width="$bw" height="34" fill="#2b2530"/>');
    x += bw + 1 + rnd.nextInt(3);
  }
  // Zig-zag torn edge at the bottom.
  final zig = StringBuffer('M0 0 H$w V${h - 8}');
  for (var zx = w; zx > 0; zx -= 12) {
    zig.write(' L${zx - 6} $h L${zx - 12} ${h - 8}');
  }
  zig.write(' Z');
  return '''<svg xmlns="http://www.w3.org/2000/svg" width="$w" height="$h" viewBox="0 0 $w $h">
<path d="$zig" fill="#fffdf8"/>
<rect x="0" y="0" width="$w" height="5" fill="#ead9e4"/>
<text x="${w / 2}" y="34" font-family="Alexandria" font-size="17" font-weight="600" fill="#2b2530" text-anchor="middle">${_esc(shop)}</text>
<text x="${w / 2}" y="52" font-family="IBM Plex Sans Arabic" font-size="10" fill="#8a8290" text-anchor="middle">${_esc(date)}  ·  No. ${_esc(id.substring(math.max(0, id.length - 6)).toUpperCase())}</text>
<line x1="18" y1="62" x2="${w - 18}" y2="62" stroke="#cfc6d4" stroke-dasharray="3 3"/>
${lines.join('\n')}
<line x1="18" y1="${y - 4}" x2="${w - 18}" y2="${y - 4}" stroke="#cfc6d4" stroke-dasharray="3 3"/>
<text x="22" y="$totalY" font-family="Alexandria" font-size="14" font-weight="600" fill="#2b2530">TOTAL</text>
<text x="${w - 22}" y="$totalY" font-family="Alexandria" font-size="14" font-weight="600" fill="#2b2530" text-anchor="end">${_esc(_yen(amount))}</text>
$bars
<text x="${w / 2}" y="${barsY + 50}" font-family="IBM Plex Sans Arabic" font-size="10" fill="#8a8290" text-anchor="middle">Thank you for your visit</text>
</svg>''';
}

/// A round avatar with initials.
String avatarSvg(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  final initials = parts.take(2).map((e) => e[0].toUpperCase()).join();
  return '''<svg xmlns="http://www.w3.org/2000/svg" width="160" height="160" viewBox="0 0 160 160">
<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#b0357f"/><stop offset="1" stop-color="#5e1645"/></linearGradient></defs>
<circle cx="80" cy="80" r="80" fill="url(#g)"/>
<circle cx="122" cy="40" r="26" fill="#f2a93b" opacity="0.9"/>
<text x="80" y="96" font-family="Alexandria" font-size="48" font-weight="600" fill="#fffdf8" text-anchor="middle">${_esc(initials)}</text>
</svg>''';
}
