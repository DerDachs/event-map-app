import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:market_mates/features/promotions/logic/promotion_picker.dart';
import 'package:market_mates/features/promotions/models/promotion.dart';

Promotion _promo(
  String id, {
  PromotionKind kind = PromotionKind.voucher,
  PromotionStatus status = PromotionStatus.active,
  DateTime? from,
  DateTime? until,
}) =>
    Promotion(
      id: id,
      kind: kind,
      status: status,
      vendorId: 'v1',
      eventId: 'e1',
      standId: 's1',
      title: 'Titel',
      text: 'Text',
      validFrom: from ?? DateTime(2026, 12, 1),
      validUntil: until ?? DateTime(2026, 12, 31),
    );

void main() {
  final now = DateTime(2026, 12, 17, 12);

  test('only approved promotions inside their period are live', () {
    expect(_promo('a').isLive(now), isTrue);
    expect(_promo('a', status: PromotionStatus.pending).isLive(now), isFalse);
    expect(_promo('a', status: PromotionStatus.paused).isLive(now), isFalse);
    expect(_promo('a', from: DateTime(2026, 12, 18)).isLive(now), isFalse);
    expect(_promo('a', until: DateTime(2026, 12, 17, 12)).isLive(now), isFalse);
  });

  test('pickPromotion prefers vouchers, then the one ending first', () {
    final highlight = _promo('h', kind: PromotionKind.highlight, until: DateTime(2026, 12, 20));
    final late = _promo('v-late', until: DateTime(2026, 12, 31));
    final soon = _promo('v-soon', until: DateTime(2026, 12, 24));
    expect(pickPromotion([highlight, late, soon], now)?.id, 'v-soon');
    expect(pickPromotion([highlight], now)?.id, 'h');
    expect(pickPromotion([_promo('x', status: PromotionStatus.draft)], now), isNull);
    expect(pickPromotion(const [], now), isNull);
  });

  test('fromMap reads a Firestore document and skips broken ones', () {
    final p = Promotion.fromMap('p1', {
      'kind': 'voucher',
      'status': 'active',
      'vendorId': 'v1',
      'eventId': 'e1',
      'standId': 's1',
      'title': ' 2 für 1 ',
      'text': 'Auf alle Waffeln',
      'code': 'WAFFEL',
      'terms': '  ',
      'validFrom': Timestamp.fromDate(DateTime(2026, 12, 1)),
      'validUntil': Timestamp.fromDate(DateTime(2026, 12, 31)),
      'priceCents': 4900,
    });
    expect(p, isNotNull);
    expect(p!.title, '2 für 1');
    expect(p.code, 'WAFFEL');
    expect(p.terms, isNull);
    expect(p.priceCents, 4900);
    expect(Promotion.fromMap('p2', {'kind': 'unknown', 'standId': 's1'}), isNull);
    expect(Promotion.fromMap('p3', {'kind': 'voucher'}), isNull);
  });

  test('a vendor needs an owner', () {
    expect(Vendor.fromMap('v', {'name': 'Waffelhaus'}), isNull);
    final v = Vendor.fromMap('v', {'name': 'Waffelhaus', 'ownerUid': 'u1', 'status': 'active', 'standIds': ['s1']});
    expect(v!.active, isTrue);
    expect(v.standIds, ['s1']);
  });
}
