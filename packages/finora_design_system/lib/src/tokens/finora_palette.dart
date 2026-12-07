import 'dart:ui';

/// Raw brand colours. Nothing outside the theme layer should read these
/// directly; widgets use the semantic `FinoraColors` extension instead.
abstract final class FinoraPalette {
  // Brand: electric indigo running into violet.
  static const indigo50 = Color(0xFFF1EFFF);
  static const indigo100 = Color(0xFFE4E0FF);
  static const indigo300 = Color(0xFFA79DFF);
  static const indigo500 = Color(0xFF5B4CFF);
  static const indigo600 = Color(0xFF4A3AF0);
  static const indigo700 = Color(0xFF3A2DC9);
  static const indigo900 = Color(0xFF1B1660);
  static const violet500 = Color(0xFF8B5CF6);
  static const violet400 = Color(0xFFA78BFA);
  static const fuchsia400 = Color(0xFFE879F9);

  static const teal300 = Color(0xFF5EEAD4);
  static const teal500 = Color(0xFF14B8A6);
  static const teal700 = Color(0xFF0F766E);

  // Semantic
  static const green500 = Color(0xFF16A34A);

  /// Income text on light surfaces: 5.9:1 on white and 5.3:1 on the income
  /// tint, where [green500] reaches only 3.3:1 and 2.9:1.
  static const green700 = Color(0xFF15733A);
  static const green300 = Color(0xFF4ADE80);
  static const rose500 = Color(0xFFE11D48);
  static const rose300 = Color(0xFFFB7185);
  static const amber500 = Color(0xFFF59E0B);
  static const amber300 = Color(0xFFFCD34D);
  static const sky500 = Color(0xFF0EA5E9);

  // Neutrals (light)
  static const ink900 = Color(0xFF0E1020);
  static const ink700 = Color(0xFF3B4058);
  static const ink500 = Color(0xFF6E7390);
  static const ink300 = Color(0xFFB7BBCC);
  static const ink200 = Color(0xFFE3E5EF);
  static const ink100 = Color(0xFFF0F1F7);
  static const ink50 = Color(0xFFF5F6FB);
  static const white = Color(0xFFFFFFFF);

  // Neutrals (dark)
  static const night950 = Color(0xFF070912);
  static const night900 = Color(0xFF0E1019);
  static const night800 = Color(0xFF151826);
  static const night700 = Color(0xFF1F2334);
  static const night500 = Color(0xFF343A52);
  static const night300 = Color(0xFF8E94AC);
  static const night100 = Color(0xFFE9EBF5);

  // Chart series (ordered for maximum adjacent contrast)
  static const chart = <Color>[
    indigo500,
    teal500,
    amber500,
    rose500,
    sky500,
    violet500,
    Color(0xFF84CC16),
    Color(0xFFF97316),
  ];
}
