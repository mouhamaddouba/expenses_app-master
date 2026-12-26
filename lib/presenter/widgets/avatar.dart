import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/palette.dart';
import 'receipt_image.dart';

/// The employee's picture, or their initials on plum.
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.url = '', this.size = 44});

  final String name;
  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final initials = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).take(2).map((e) => e[0]).join();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [p.plum, p.plumDeep], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: p.surface, width: 2),
        boxShadow: [BoxShadow(color: p.shadow, blurRadius: 14, offset: const Offset(0, 6))],
      ),
      clipBehavior: Clip.antiAlias,
      child: url.isEmpty
          ? Center(
              child: Text(initials.toUpperCase(),
                  style: TextStyle(fontFamily: Fonts.display, color: Colors.white, fontSize: size * 0.36)))
          : ReceiptImage(url, alignment: Alignment.center),
    );
  }
}
