import 'package:flutter/widgets.dart';

/// Demo localisation: every user-facing string is written inline as tr(english, hindi).
final ValueNotifier<bool> hindi = ValueNotifier<bool>(false);

String tr(String en, String hi) => hindi.value ? hi : en;

/// Flip the language and rebuild every widget in place (keeps navigation and form state).
void toggleLanguage() {
  hindi.value = !hindi.value;
  void rebuild(Element e) { e.markNeedsBuild(); e.visitChildren(rebuild); }
  final root = WidgetsBinding.instance.rootElement;
  if (root != null) rebuild(root);
}
