import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../l10n/l10n.dart';
import '../../../theme/brand_tokens.dart';
import '../providers/promotion_provider.dart';

/// An ad or voucher of the stand operator, always marked "Anzeige" / "Ad".
/// Shows nothing while promotions are switched off or none is live.
class StandPromotionSection extends ConsumerWidget {
  final String standId;

  const StandPromotionSection({super.key, required this.standId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promotion = ref.watch(standPromotionProvider(standId)).valueOrNull;
    if (promotion == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final code = promotion.code;

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: BrandColors.sand,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: BrandColors.red.withValues(alpha: 0.35)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.promotionAdLabel.toUpperCase(),
                  style: text.labelSmall?.copyWith(color: BrandColors.inkSoft, letterSpacing: 1.2)),
              const SizedBox(height: 4),
              if (promotion.title.isNotEmpty) Text(promotion.title, style: text.titleMedium),
              if (promotion.text.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(promotion.text, style: text.bodyMedium),
              ],
              if (code != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${context.l10n.promotionVoucherCode}: $code',
                        style: text.titleSmall?.copyWith(letterSpacing: 1),
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.promotionCopyCode,
                      icon: const Icon(Icons.copy, size: 18),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: code));
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.promotionCodeCopied)));
                        }
                      },
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 6),
              Text(
                [
                  context.l10n.promotionValidUntil(DateFormat.yMd().format(promotion.validUntil)),
                  if (promotion.terms != null) promotion.terms!,
                ].join(' · '),
                style: text.bodySmall?.copyWith(color: BrandColors.inkSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
