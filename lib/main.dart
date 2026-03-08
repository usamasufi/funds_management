import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:funds_management/screens/dashboard_screen.dart';
import 'package:funds_management/screens/donation_screen.dart';
import 'package:funds_management/screens/expense_screen.dart';
import 'package:funds_management/screens/history_screen.dart';
import 'package:funds_management/screens/settings_screen.dart';
import 'package:funds_management/widgets/masjid_app.dart';

import 'package:provider/provider.dart';
import 'package:funds_management/viewmodels/main_viewmodel.dart';
import 'package:funds_management/viewmodels/history_viewmodel.dart';
import 'package:funds_management/providers/app_state.dart';
import 'package:open_file/open_file.dart';
import 'package:funds_management/utils/utils.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MasjidApp());
}

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  static const List<Widget> _screens = [
    DashboardScreen(),
    DonationScreen(),
    ExpenseScreen(),
    HistoryScreen(),
    SettingsScreen(),
  ];

  static const List<String> _titles = [
    'Dashboard',
    'Make Donation',
    'Record Expense',
    'Transactions',
    'Admin Settings',
  ];

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MainViewModel>();
    final currentIndex = viewModel.currentIndex;

    return PopScope(
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && currentIndex != 0) {
          context.read<MainViewModel>().setIndex(0);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _titles[currentIndex],
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          elevation: 2,
          actions: [
            if (currentIndex == 3) // History Screen
              Consumer2<AppState, HistoryViewModel>(
                builder: (context, appState, historyVM, _) => IconButton(
                  icon: const Icon(Icons.download_rounded),
                  tooltip: 'Export Backup (CSV)',
                  onPressed: () async {
                    final filtered = historyVM.getFilteredTransactions(
                      appState.transactions,
                    );
                    if (filtered.isEmpty) {
                      AppUtils.showSnackBar(
                        context,
                        'No data to export',
                        isError: true,
                      );
                      return;
                    }
                    final path = await historyVM.exportToCSV(filtered);
                    if (path != null) {
                      if (context.mounted) {
                        AppUtils.showSnackBar(
                          context,
                          'Backup saved to $path',
                          duration: const Duration(seconds: 5),
                          action: SnackBarAction(
                            label: 'OPEN',
                            textColor: Colors.white,
                            onPressed: () => OpenFile.open(path),
                          ),
                        );
                      }
                    } else {
                      if (context.mounted) {
                        AppUtils.showSnackBar(
                          context,
                          'Export failed',
                          isError: true,
                        );
                      }
                    }
                  },
                ),
              ),
          ],
        ),
        body: IndexedStack(index: currentIndex, children: _screens),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: currentIndex,
          selectedItemColor: const Color(0xff065f46),
          unselectedItemColor: Colors.grey,
          onTap: (index) {
            context.read<MainViewModel>().setIndex(index);
            if (index == 3) {
              context.read<HistoryViewModel>().clearFilters();
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.volunteer_activism),
              label: 'Donate',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.money_off),
              label: 'Expense',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
