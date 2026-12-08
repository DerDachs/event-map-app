import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../theme/brand_tokens.dart';

final _cache = <String, BitmapDescriptor>{};

/// Map marker for a team member: their avatar in a red ring with the first
/// name in a pill below – clearly different from the round stand markers.
Future<BitmapDescriptor> avatarMarker(String? avatarAsset, String name) async {
  final key = '$avatarAsset|$name';
  final cached = _cache[key];
  if (cached != null) return cached;

  const scale = 3.0; // drawn at 3x for sharp edges
  const circle = 44.0 * scale, labelH = 18.0 * scale, gap = 3.0 * scale;
  final label = TextPainter(
    text: TextSpan(
      text: name.split(' ').first,
      style: const TextStyle(fontSize: 11 * scale, fontWeight: FontWeight.w700, color: BrandColors.white),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: 90 * scale);
  final labelW = label.width + 14 * scale;
  final width = labelW > circle ? labelW : circle;
  final height = circle + gap + labelH;

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final center = Offset(width / 2, circle / 2);
  canvas.drawCircle(center, circle / 2, Paint()..color = BrandColors.red);
  canvas.drawCircle(center, circle / 2 - 3 * scale, Paint()..color = BrandColors.white);

  final inner = circle / 2 - 5 * scale;
  ui.Image? avatar;
  if (avatarAsset != null && avatarAsset.startsWith('assets/')) {
    try {
      final data = await rootBundle.load(avatarAsset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List(),
          targetWidth: (inner * 2).round(), targetHeight: (inner * 2).round());
      avatar = (await codec.getNextFrame()).image;
    } catch (_) {}
  }
  final clip = Path()..addOval(Rect.fromCircle(center: center, radius: inner));
  canvas.save();
  canvas.clipPath(clip);
  if (avatar != null) {
    canvas.drawImage(avatar, Offset(center.dx - inner, center.dy - inner), Paint());
  } else {
    canvas.drawCircle(center, inner, Paint()..color = BrandColors.sand);
    final initial = TextPainter(
      text: TextSpan(
        text: name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: const TextStyle(fontSize: 20 * scale, fontWeight: FontWeight.w700, color: BrandColors.ink),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    initial.paint(canvas, center - Offset(initial.width / 2, initial.height / 2));
  }
  canvas.restore();

  final pill = RRect.fromRectAndRadius(
    Rect.fromLTWH((width - labelW) / 2, circle + gap, labelW, labelH),
    const Radius.circular(labelH / 2),
  );
  canvas.drawRRect(pill, Paint()..color = BrandColors.ink);
  label.paint(canvas, Offset((width - label.width) / 2, circle + gap + (labelH - label.height) / 2));

  final image = await recorder.endRecording().toImage(width.ceil(), height.ceil());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final descriptor = BitmapDescriptor.bytes(bytes!.buffer.asUint8List(), width: width / scale, height: height / scale);
  _cache[key] = descriptor;
  return descriptor;
}
