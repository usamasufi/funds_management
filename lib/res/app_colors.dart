import 'package:material_ui/material_ui.dart';

/// Central place for the app's palette.
///
/// Before this file existed, `Color(0xff065f46)` (and its friends) were
/// copy-pasted across donation_screen.dart, expense_screen.dart,
/// history_screen.dart, settings_screen.dart and transaction_tile.dart.
/// That's harmless until someone wants to re-theme the app or fix a shade —
/// then it becomes 10 find-and-replace edits with room to miss one.
class AppColors {
  AppColors._();

  static const Color primaryGreen = Color(0xff065f46);
  static const Color primaryGreenDark = Color(0xff064e3b);
  static const Color accentTeal = Color(0xff0f766e);

  static const Color primaryRed = Color(0xffdc2626);
  static const Color accentRed = Color(0xff991b1b);

  static const Color canvas = Color(0xfff5f7f4);
  static const Color ink = Color(0xff172c25);
  static const Color secondaryInk = Color(0xff52665e);
  static const Color rule = Color(0xffdbe3dc);
  static const Color expenseInk = Color(0xff853f34);

  static const Color danger = Colors.red;
}
