import 'package:material_ui/material_ui.dart';

import '../../../theme/palette.dart';

Color categoryColor(Palette p, String type) => switch (type) {
      'transport' => p.plum,
      'meals' => p.saffron,
      'supplies' => const Color(0xFF4F93A3),
      'lodging' => const Color(0xFF6370C4),
      'books' => p.accept,
      'client' => const Color(0xFFD9775C),
      _ => p.inkFaint,
    };

IconData categoryIcon(String type) => switch (type) {
      'transport' => Icons.local_taxi_rounded,
      'meals' => Icons.ramen_dining_rounded,
      'supplies' => Icons.edit_note_rounded,
      'lodging' => Icons.hotel_rounded,
      'books' => Icons.menu_book_rounded,
      'client' => Icons.handshake_rounded,
      _ => Icons.receipt_long_rounded,
    };

const categoryKeys = ['transport', 'meals', 'supplies', 'lodging', 'books', 'client', 'other'];
