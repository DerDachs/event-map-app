import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/promotion.dart';

/// Reads promotions (`promotions` collection). Writing is done by admins in
/// the Firebase console for now; vendor self-service comes later.
class PromotionService {
  final FirebaseFirestore _db;

  PromotionService([FirebaseFirestore? db]) : _db = db ?? FirebaseFirestore.instance;

  /// Approved promotions of one stand. Whether they are inside their booked
  /// period is checked by the caller (see pickPromotion).
  Stream<List<Promotion>> watchForStand(String standId) => _db
      .collection('promotions')
      .where('standId', isEqualTo: standId)
      .where('status', isEqualTo: PromotionStatus.active.name)
      .snapshots()
      .map((s) => [
            for (final d in s.docs)
              if (Promotion.fromMap(d.id, d.data()) case final p?) p,
          ]);

  /// Switches for features that are built but not released, in `config/features`.
  Stream<Map<String, dynamic>> watchFeatureFlags() =>
      _db.collection('config').doc('features').snapshots().map((d) => d.data() ?? const {});
}
