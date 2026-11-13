import 'package:flutter/material.dart';

class WorkspacePalette {
  WorkspacePalette(Color seedColor)
    : background = _tone(seedColor, 0.075, saturation: 0.78),
      backgroundDeep = _tone(seedColor, 0.045, saturation: 0.82),
      backgroundGlow = _tone(
        seedColor,
        0.34,
        saturation: 0.76,
        alpha: 0.34,
      ),
      accent = _tone(seedColor, 0.58, saturation: 0.82),
      accentBright = _tone(seedColor, 0.70, saturation: 0.78),
      accentDeep = _tone(seedColor, 0.36, saturation: 0.78),
      muted = _tone(seedColor, 0.76, saturation: 0.30),
      surface = _tone(seedColor, 0.17, saturation: 0.76),
      surfaceMid = _tone(seedColor, 0.23, saturation: 0.72),
      surfaceHigh = _tone(seedColor, 0.29, saturation: 0.70),
      outline = _tone(seedColor, 0.68, saturation: 0.56),
      outlineMuted = _tone(seedColor, 0.43, saturation: 0.42),
      glassFill = _tone(
        seedColor,
        0.43,
        saturation: 0.76,
        alpha: 0.22,
      );

  final Color background;
  final Color backgroundDeep;
  final Color backgroundGlow;
  final Color accent;
  final Color accentBright;
  final Color accentDeep;
  final Color muted;
  final Color surface;
  final Color surfaceMid;
  final Color surfaceHigh;
  final Color outline;
  final Color outlineMuted;
  final Color glassFill;

  static Color _tone(
    Color seedColor,
    double lightness, {
    required double saturation,
    double alpha = 1,
  }) {
    final hue = HSLColor.fromColor(seedColor);
    return hue
        .withSaturation(saturation)
        .withLightness(lightness)
        .toColor()
        .withValues(alpha: alpha);
  }
}
