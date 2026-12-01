import 'package:flutter/material.dart';
import 'spice_tokens.dart';
export 'spice_tokens.dart';

/// Spice Money (adhikari) app: agent theme from the Helix tokens.
const C = SpiceColors.agent;
const R = SpiceRadius.agent;
const Ty = SpiceType.agent;

String inr(num v) {
  final s = v.toStringAsFixed(0);
  if (s.length <= 3) return '₹$s';
  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final parts = <String>[];
  while (rest.length > 2) { parts.insert(0, rest.substring(rest.length - 2)); rest = rest.substring(0, rest.length - 2); }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '₹${parts.join(',')},$last3';
}

ThemeData buildTheme() {
  final base = ThemeData(useMaterial3: true, fontFamily: Ty.family, fontFamilyFallback: Ty.fallback);
  return base.copyWith(
    scaffoldBackgroundColor: C.bgPage,
    colorScheme: base.colorScheme.copyWith(primary: C.brandSecondary, secondary: C.brandPrimary, surface: C.bgSurface, onSurface: C.textPrimary, error: C.statusDangerText),
    textSelectionTheme: TextSelectionThemeData(cursorColor: C.borderFocus),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: C.bgSurface, showDragHandle: false),
    snackBarTheme: SnackBarThemeData(backgroundColor: C.bgInverse, contentTextStyle: Ty.body.copyWith(color: C.textOnInverse), behavior: SnackBarBehavior.floating),
  );
}
