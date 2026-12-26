import 'package:expenses_app/domain/entities/receipt/receipt_entity.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/strings.dart';
import '../../../motion/widgets.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/palette.dart';
import '../../../widgets/receipt_image.dart';
import '../../../widgets/status_stamp.dart';
import 'category.dart';

/// One receipt as a paper slip: picture, shop, when, how much, status.
class ReceiptTile extends StatelessWidget {
  const ReceiptTile({super.key, required this.receipt, required this.onTap, this.busy = false, this.heroPrefix = 'r'});

  final ReceiptEntity receipt;
  final VoidCallback onTap;
  final bool busy;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = S.of(context);
    final title = receipt.shopName.isNotEmpty ? receipt.shopName : '${s.receipt} ${s.category(receipt.type)}';
    final when = receipt.dateTime;
    final sub = [
      if (receipt.type.isNotEmpty) s.category(receipt.type),
      if (receipt.time.isNotEmpty) receipt.time else if (when == null && receipt.date.isNotEmpty) receipt.date,
    ].join('  ·  ');
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 380),
      opacity: busy ? 0.45 : 1,
      child: Pressable(
        onTap: busy ? null : onTap,
        scale: 0.975,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: p.line.withValues(alpha: 0.8)),
          ),
          child: Row(
            children: [
              Hero(
                tag: '$heroPrefix-${receipt.sId}',
                child: Container(
                  width: 54,
                  height: 66,
                  decoration: BoxDecoration(
                    color: p.paper,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.line),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ReceiptImage(receipt.img),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      if (receipt.type.isNotEmpty) ...[
                        Icon(categoryIcon(receipt.type), size: 15, color: categoryColor(p, receipt.type)),
                        const SizedBox(width: 5),
                      ],
                      Expanded(
                        child: Text(title,
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: T.section(p).copyWith(fontSize: 15)),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: T.small(p)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(yen(receipt.amount),
                      textDirection: TextDirection.ltr, style: T.number(p, size: 16)),
                  const SizedBox(height: 6),
                  StatusPill(receipt.status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
