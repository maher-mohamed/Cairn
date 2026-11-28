import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'cairn_colors.dart';

/// Editorial serif + technical monospace typography scale for Cairn.
abstract final class CairnTypography {
  static const List<String> _serifFallback = <String>[
    'Georgia',
    'Times New Roman',
    'serif',
  ];

  static const List<String> _monoFallback = <String>[
    'Consolas',
    'Courier New',
    'monospace',
  ];

  static TextStyle _serif({
    required double size,
    FontWeight weight = FontWeight.w400,
    Color color = CairnColors.textPrimary,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.lora(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    ).copyWith(fontFamilyFallback: _serifFallback);
  }

  static TextStyle displayLarge({Color color = CairnColors.textPrimary}) =>
      _serif(size: 30, weight: FontWeight.w700, color: color, height: 1.18);

  static TextStyle displayMedium({Color color = CairnColors.textPrimary}) =>
      _serif(size: 26, weight: FontWeight.w700, color: color, height: 1.2);

  static TextStyle heroNumber({Color color = CairnColors.textPrimary}) =>
      _serif(size: 34, weight: FontWeight.w700, color: color, height: 1.05);

  static TextStyle brandTitle({
    double size = 21,
    Color color = CairnColors.textPrimary,
  }) => _serif(size: size, weight: FontWeight.w500, color: color, height: 1.15);

  static TextStyle headline({Color color = CairnColors.textPrimary}) =>
      _serif(size: 20, weight: FontWeight.w700, color: color, height: 1.25);

  static TextStyle title({Color color = CairnColors.textPrimary}) =>
      _serif(size: 17, weight: FontWeight.w700, color: color, height: 1.3);

  static TextStyle subtitle({Color color = CairnColors.textPrimary}) =>
      _serif(size: 16, weight: FontWeight.w600, color: color, height: 1.35);

  static TextStyle bodyLarge({Color color = CairnColors.textPrimary}) =>
      _serif(size: 15, weight: FontWeight.w400, color: color, height: 1.45);

  static TextStyle body({Color color = CairnColors.textSecondary}) =>
      _serif(size: 14, weight: FontWeight.w400, color: color, height: 1.45);

  static TextStyle label({Color color = CairnColors.textSecondary}) =>
      _serif(size: 13.5, weight: FontWeight.w400, color: color, height: 1.35);

  static TextStyle button({Color color = CairnColors.onPrimary}) =>
      _serif(size: 15.5, weight: FontWeight.w700, color: color, height: 1.2);

  static TextStyle sectionHeader({Color color = CairnColors.textSecondary}) =>
      _serif(
        size: 12,
        weight: FontWeight.w600,
        color: color,
        letterSpacing: 1.3,
        height: 1.2,
      );

  static TextStyle badge({Color color = CairnColors.emeraldBadgeText}) =>
      _serif(size: 12, weight: FontWeight.w600, color: color, height: 1.1);

  static TextStyle navLabel({
    required bool active,
  }) => _serif(
    size: 11,
    weight: active ? FontWeight.w600 : FontWeight.w400,
    color: active ? CairnColors.primary : CairnColors.textSecondary,
    height: 1.2,
  );

  static TextStyle mono({Color color = CairnColors.textPrimary}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        color: color,
        height: 1.5,
      ).copyWith(fontFamilyFallback: _monoFallback);
}
