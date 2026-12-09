import 'package:flutter/material.dart';
import 'package:market_mates/l10n/l10n.dart';

import '../../../theme/brand_tokens.dart';
import '../logic/geo_math.dart';

/// Top banner while walking to a stand or a friend: arrow, distance and
/// direction, a check mark on arrival, Apple Maps and stop buttons.
class NavBanner extends StatelessWidget {
  final String name;
  final double? distance;
  final double? bearing;
  final VoidCallback onStop;
  final VoidCallback onMaps;

  const NavBanner({
    super.key,
    required this.name,
    required this.distance,
    required this.bearing,
    required this.onStop,
    required this.onMaps,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final arrived = distance != null && distance! <= arrivalMeters;
    final directions = [
      l.navDirection0, l.navDirection1, l.navDirection2, l.navDirection3,
      l.navDirection4, l.navDirection5, l.navDirection6, l.navDirection7,
    ];
    final separator = Localizations.localeOf(context).languageCode == 'de' ? ',' : '.';
    final subtitle = distance == null
        ? l.navWaitingForLocation
        : arrived
            ? l.navArrived
            : l.navDistance(formatDistance(distance!, decimalSeparator: separator), directions[compassIndex(bearing!)]);

    return Material(
      color: BrandColors.white,
      elevation: 3,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
        child: Row(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: arrived ? BrandColors.green : BrandColors.red,
              shape: BoxShape.circle,
            ),
            child: distance == null
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: BrandColors.white),
                  )
                : arrived
                    ? const Icon(Icons.check, color: BrandColors.white, size: 28)
                    : AnimatedRotation(
                        turns: (bearing ?? 0) / 360,
                        duration: const Duration(milliseconds: 300),
                        child: const Icon(Icons.navigation, color: BrandColors.white, size: 26),
                      ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.navTo(name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: BrandColors.ink)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: arrived ? FontWeight.w700 : FontWeight.w500,
                      color: arrived ? BrandColors.green : BrandColors.inkSoft,
                    )),
              ],
            ),
          ),
          IconButton(tooltip: l.navOpenMaps, icon: const Icon(Icons.map_outlined), onPressed: onMaps),
          IconButton(tooltip: l.navStop, icon: const Icon(Icons.close), onPressed: onStop),
        ]),
      ),
    );
  }
}
