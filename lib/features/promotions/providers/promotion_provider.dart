import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logic/promotion_picker.dart';
import '../models/promotion.dart';
import '../services/promotion_service.dart';

final promotionServiceProvider = Provider((ref) => PromotionService());

/// Promotions are built but not released: they only show when the Firestore
/// document `config/features` has `promotions: true`, or when the build sets
/// `--dart-define=PROMOTIONS=true` (for TestFlight tests). Any error means off.
final promotionsEnabledProvider = Provider<bool>((ref) {
  if (const bool.fromEnvironment('PROMOTIONS')) return true;
  final flags = ref.watch(_featureFlagsProvider).valueOrNull;
  return flags?['promotions'] == true;
});

final _featureFlagsProvider = StreamProvider<Map<String, dynamic>>(
  (ref) => ref.watch(promotionServiceProvider).watchFeatureFlags(),
);

/// The promotion to show in the details of a stand, or null.
final standPromotionProvider = StreamProvider.autoDispose.family<Promotion?, String>((ref, standId) {
  if (!ref.watch(promotionsEnabledProvider)) return Stream.value(null);
  return ref.watch(promotionServiceProvider).watchForStand(standId).map((list) => pickPromotion(list, DateTime.now()));
});
