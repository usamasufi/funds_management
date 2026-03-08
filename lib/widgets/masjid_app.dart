import 'package:flutter/material.dart';
import 'package:funds_management/main.dart';
import 'package:funds_management/providers/app_state.dart';
import 'package:funds_management/viewmodels/main_viewmodel.dart';
import 'package:funds_management/viewmodels/settings_viewmodel.dart';
import 'package:funds_management/viewmodels/history_viewmodel.dart';
import 'package:funds_management/viewmodels/donation_viewmodel.dart';
import 'package:funds_management/viewmodels/expense_viewmodel.dart';
import 'package:provider/provider.dart';

class MasjidApp extends StatelessWidget {
  const MasjidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()..loadData()),
        ChangeNotifierProvider(create: (_) => MainViewModel()),
        ChangeNotifierProvider(create: (_) => SettingsViewModel()),
        ChangeNotifierProvider(create: (_) => HistoryViewModel()),
        ChangeNotifierProvider(create: (_) => DonationViewModel()),
        ChangeNotifierProvider(create: (_) => ExpenseViewModel()),
      ],
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: MaterialApp(
          title: 'Masjid Funds Manager',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            scaffoldBackgroundColor: Colors.white,
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xff065f46),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            colorScheme: const ColorScheme.light(
              primary: Color(0xff065f46),
              secondary: Colors.red,
              surface: Colors.white,
              error: Colors.red,
              onPrimary: Colors.white,
              onSecondary: Colors.white,
              onSurface: Colors.black,
              onError: Colors.white,
            ),
            bottomNavigationBarTheme: const BottomNavigationBarThemeData(
              backgroundColor: Colors.white,
              selectedItemColor: Color(0xff065f46),
              unselectedItemColor: Colors.grey,
              showSelectedLabels: false,
              showUnselectedLabels: false,
              elevation: 8,
            ),
            useMaterial3: true,
            fontFamily: 'Roboto',
          ),
          home: const MainScreen(),
        ),
      ),
    );
  }
}
