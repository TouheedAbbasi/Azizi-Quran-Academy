import 'package:flutter/material.dart';

import 'l10n.dart';
import 'theme.dart';

/// Headline voice: Marcellus for English/Hinglish, Nastaliq for Urdu.
TextStyle display(BuildContext c, double size, {Color color = AqaColors.green}) {
  if (c.lang == Lang.ur) {
    return TextStyle(fontFamily: 'NotoNastaliq', fontSize: size * 0.82, height: 1.9, color: color);
  }
  return TextStyle(fontFamily: 'Marcellus', fontSize: size, height: 1.2, color: color, letterSpacing: 0.2);
}

/// Quranic Arabic (Bismillah, para names).
TextStyle quranText(double size, {Color color = AqaColors.green, bool bold = false}) => TextStyle(
      fontFamily: 'Amiri',
      fontSize: size,
      height: 1.7,
      color: color,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
    );
