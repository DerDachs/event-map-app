import 'package:cloud_firestore/cloud_firestore.dart';

/// What a stand operator buys.
enum PromotionKind {
  /// The stand is marked as an ad on the map and in lists.
  highlight,

  /// A voucher or special offer with an optional code.
  voucher;

  static PromotionKind? parse(String? value) => PromotionKind.values.where((k) => k.name == value).firstOrNull;
}

/// Lifecycle of a promotion. Only admins move it to [active]; visitors only
/// ever see active ones (firestore.rules).
enum PromotionStatus {
  draft,
  pending,
  active,
  paused,
  rejected;

  static PromotionStatus parse(String? value) =>
      PromotionStatus.values.where((s) => s.name == value).firstOrNull ?? PromotionStatus.draft;
}

/// An ad or voucher of a stand operator (`promotions/{id}`). Bought and paid
/// outside the app; the app only shows what is active and marks it as an ad.
class Promotion {
  final String id;
  final PromotionKind kind;
  final PromotionStatus status;
  final String vendorId;
  final String eventId;
  final String standId;
  final String title;
  final String text;

  /// Voucher code to show at the stand, if any.
  final String? code;

  /// Conditions, e.g. "one per person".
  final String? terms;
  final DateTime validFrom;
  final DateTime validUntil;

  /// Agreed price in cents, for bookkeeping only (not shown to visitors).
  final int? priceCents;

  const Promotion({
    required this.id,
    required this.kind,
    required this.status,
    required this.vendorId,
    required this.eventId,
    required this.standId,
    required this.title,
    required this.text,
    required this.validFrom,
    required this.validUntil,
    this.code,
    this.terms,
    this.priceCents,
  });

  /// Shown to visitors: approved, and inside its booked period.
  bool isLive(DateTime now) =>
      status == PromotionStatus.active && !now.isBefore(validFrom) && now.isBefore(validUntil);

  static Promotion? fromMap(String id, Map<String, dynamic> m) {
    final kind = PromotionKind.parse(m['kind'] as String?);
    final from = (m['validFrom'] as Timestamp?)?.toDate();
    final until = (m['validUntil'] as Timestamp?)?.toDate();
    final standId = m['standId'] as String?;
    if (kind == null || from == null || until == null || standId == null) return null;
    String? clean(Object? v) {
      final text = v is String ? v.trim() : '';
      return text.isEmpty ? null : text;
    }

    return Promotion(
      id: id,
      kind: kind,
      status: PromotionStatus.parse(m['status'] as String?),
      vendorId: m['vendorId'] as String? ?? '',
      eventId: m['eventId'] as String? ?? '',
      standId: standId,
      title: (m['title'] as String? ?? '').trim(),
      text: (m['text'] as String? ?? '').trim(),
      code: clean(m['code']),
      terms: clean(m['terms']),
      validFrom: from,
      validUntil: until,
      priceCents: (m['priceCents'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'kind': kind.name,
        'status': status.name,
        'vendorId': vendorId,
        'eventId': eventId,
        'standId': standId,
        'title': title,
        'text': text,
        if (code != null) 'code': code,
        if (terms != null) 'terms': terms,
        'validFrom': Timestamp.fromDate(validFrom),
        'validUntil': Timestamp.fromDate(validUntil),
        if (priceCents != null) 'priceCents': priceCents,
      };
}

/// A stand operator who may book promotions (`vendors/{id}`), created by us
/// after they have been recruited.
class Vendor {
  final String id;
  final String name;

  /// The Firebase user who manages this vendor's promotions.
  final String ownerUid;
  final String? contactEmail;
  final List<String> standIds;
  final bool active;

  const Vendor({
    required this.id,
    required this.name,
    required this.ownerUid,
    required this.standIds,
    required this.active,
    this.contactEmail,
  });

  static Vendor? fromMap(String id, Map<String, dynamic> m) {
    final owner = m['ownerUid'] as String?;
    if (owner == null) return null;
    return Vendor(
      id: id,
      name: m['name'] as String? ?? '',
      ownerUid: owner,
      contactEmail: m['contactEmail'] as String?,
      standIds: [for (final s in (m['standIds'] as List? ?? const [])) s.toString()],
      active: m['status'] == 'active',
    );
  }
}
