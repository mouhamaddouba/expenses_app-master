import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:expenses_app/core/config/app_config.dart';
import 'package:expenses_app/data/mock/mock_engine.dart';
import 'package:expenses_app/injection_container.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

/// Shows a receipt (or avatar) picture from wherever it lives: the built-in
/// demo backend, an SVG link or a normal photo link. While it loads, a soft
/// paper placeholder breathes in its place.
class ReceiptImage extends StatelessWidget {
  const ReceiptImage(this.url, {super.key, this.fit = BoxFit.cover, this.alignment = Alignment.topCenter});

  final String url;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final placeholder = _Placeholder(color: p.line);
    if (url.isEmpty) return placeholder;

    if (url.startsWith(AppConfig.mockImageBase) && sl.isRegistered<MockEngine>()) {
      final res = sl<MockEngine>().asset(url);
      if (res == null || res.status != 200) return placeholder;
      if (res.contentType.contains('svg')) {
        return SvgPicture.string(res.text, fit: fit, alignment: alignment);
      }
      return Image.memory(
        Uint8List.fromList(res.body),
        fit: fit,
        alignment: alignment,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => placeholder,
      );
    }

    if (Uri.tryParse(url)?.path.toLowerCase().endsWith('.svg') ?? false) {
      return SvgPicture.network(url, fit: fit, alignment: alignment, placeholderBuilder: (_) => placeholder);
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      alignment: alignment,
      fadeInDuration: const Duration(milliseconds: 380),
      fadeInCurve: Curves.easeOut,
      placeholder: (_, _) => placeholder,
      errorWidget: (_, _, _) => _Placeholder(color: p.line, broken: true),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.color, this.broken = false});

  final Color color;
  final bool broken;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: color.withValues(alpha: 0.5),
      child: Center(
        child: Icon(
          broken ? Icons.broken_image_outlined : Icons.receipt_long_rounded,
          color: context.palette.inkFaint,
          size: 22,
        ),
      ),
    );
  }
}
