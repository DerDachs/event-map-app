import '../models/promotion.dart';

/// The promotion to show for a stand right now: vouchers before plain
/// highlights, then the one that ends first. Null if none is live.
Promotion? pickPromotion(Iterable<Promotion> promotions, DateTime now) {
  final live = promotions.where((p) => p.isLive(now)).toList()
    ..sort((a, b) {
      final byKind = a.kind.index == b.kind.index ? 0 : (a.kind == PromotionKind.voucher ? -1 : 1);
      return byKind != 0 ? byKind : a.validUntil.compareTo(b.validUntil);
    });
  return live.firstOrNull;
}
