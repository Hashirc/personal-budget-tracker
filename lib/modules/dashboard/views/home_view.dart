import 'package:flutter/material.dart';
import 'dashboard_view.dart';
import '../../transactions/views/transactions_view.dart';
import '../../transactions/views/add_transaction_view.dart';
import '../../reports/views/reports_view.dart';
import '../../user/views/profile_view.dart';
import '../../../core/utils/theme.dart';

class HomeView extends StatefulWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  _HomeViewState createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    DashboardView(),
    TransactionsView(),
    AddTransactionView(),
    ReportsView(),
    ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Allows body to scroll behind the floating nav
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage('assets/images/auth_bg.png'),
            fit: BoxFit.fill,
            colorFilter: ColorFilter.mode(
              Theme.of(context).scaffoldBackgroundColor.withOpacity(0.9),
              BlendMode.dstATop,
            ),
          ),
        ),
        child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _pages[_currentIndex],
      ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.only(left: 24, right: 24, bottom: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color ?? Colors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              backgroundColor: Colors.transparent,
              elevation: 0,
              showSelectedLabels: true,
              showUnselectedLabels: true,
              selectedFontSize: 13,
              unselectedFontSize: 13,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
              selectedItemColor: AppTheme.primaryColor,
              unselectedItemColor: Colors.grey.shade700,
              type: BottomNavigationBarType.fixed,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              items: [
                const BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded, size: 26), label: 'Dashboard'),
                const BottomNavigationBarItem(icon: Icon(Icons.receipt_long_rounded, size: 26), label: 'Transactions'),
                BottomNavigationBarItem(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppTheme.primaryColor, shape: BoxShape.circle),
                    child: const Icon(Icons.add_rounded, size: 28, color: Colors.white),
                  ),
                  label: 'Add',
                ),
                const BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded, size: 26), label: 'Reports'),
                const BottomNavigationBarItem(icon: Icon(Icons.person_rounded, size: 26), label: 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
