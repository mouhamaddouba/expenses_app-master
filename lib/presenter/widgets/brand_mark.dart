import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/motion.dart';

/// The Baitoko mark, drawn as its three strokes. With [animate] they arrive
/// one after another and settle, the way a brush lays down ink.
class BrandMark extends StatefulWidget {
  const BrandMark({super.key, this.size = 56, this.animate = true, this.light = false});

  final double size;
  final bool animate;
  final bool light;

  @override
  State<BrandMark> createState() => _BrandMarkState();
}

class _BrandMarkState extends State<BrandMark> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1300), value: widget.animate ? 0 : 1);

  static const _paths = [
    // Tall stem, plum.
    ('M88.1,42.437v-.012h0c-.034-.127-.057-.253-.091-.38H88.1V16.75A10.179,10.179,0,0,0,78,6.5h0V42.035h0v.92A19.569,19.569,0,0,0,97.1,62.477h0v-.265c.011-3.417.023-6.822.045-10.238A9.485,9.485,0,0,1,88.1,42.437Z',
        'translate(-78 -6.5)', '#a4226f', '#ffffff'),
    // Bowl, deep plum.
    ('M166.3,166.384c.034.127.057.253.091.38h0a9.424,9.424,0,1,1,18.36,3.037c.431.15.873.3,1.315.449,2.756.909,5.477,1.921,8.21,2.887a19.906,19.906,0,0,0,1.021-6.35A19.646,19.646,0,0,0,175.792,147a19.134,19.134,0,0,0-9.4,2.45V166.4H166.3Z',
        'translate(-156.287 -130.837)', '#7d1e62', '#f4e4ef'),
    // Saffron tail.
    ('M265.381,348.336c-2.733-.966-5.455-1.967-8.21-2.887-.442-.15-.873-.3-1.315-.449a9.434,9.434,0,0,1-8.936,6.534H246.9a3.438,3.438,0,0,1-.352-.012c-.011,3.417-.023,6.822-.045,10.238v.265h0c8.086.564,16.885-5.786,18.938-13.689A.05.05,0,0,1,265.381,348.336Z',
        'translate(-227.392 -306.06)', '#ffb74d', '#ffc56e'),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  String _svg(int i) {
    final (d, t, color, lightColor) = _paths[i];
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 39.01 56"><path d="$d" transform="$t" fill="${widget.light ? lightColor : color}"/></svg>';
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.size * 39.01 / 56;
    return SizedBox(
      width: w,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Stack(
          children: [
            for (var i = 0; i < 3; i++)
              Builder(builder: (context) {
                final start = i * 0.22;
                final t = Motion.enter.transform(((_c.value - start) / 0.56).clamp(0.0, 1.0));
                return Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, (1 - t) * widget.size * 0.18),
                    child: Transform.scale(
                      scale: 0.86 + 0.14 * t,
                      child: SvgPicture.string(_svg(i), width: w, height: widget.size),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
