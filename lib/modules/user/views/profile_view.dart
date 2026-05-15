import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../../../core/viewmodels/currency_viewmodel.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../../../core/utils/theme.dart';
import '../../auth/views/auth_wrapper.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({Key? key}) : super(key: key);

  @override
  _ProfileViewState createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  @override
  Widget build(BuildContext context) {
    final authViewModel = Provider.of<AuthViewModel>(context);
    final currencyViewModel = Provider.of<CurrencyViewModel>(context);
    final settingsViewModel = Provider.of<SettingsViewModel>(context);
    final user = authViewModel.currentUser;
    final displayName = user?.displayName ?? authViewModel.currentDemoName ?? 'User';
    final displayEmail = user?.email ?? authViewModel.currentDemoEmail ?? 'welcome@smartbudget.com';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildUserInfo(displayName, displayEmail),
              const SizedBox(height: 32),
              const Text('Preferences', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 16),
              _buildSettingsCard(
                children: [
                  _buildCurrencySetting(currencyViewModel),
                  const Divider(height: 1),
                  _buildToggleSetting(
                    title: 'Dark Mode',
                    icon: Icons.dark_mode_rounded,
                    value: settingsViewModel.isDarkMode,
                    onChanged: (val) => settingsViewModel.toggleTheme(val),
                  ),
                  const Divider(height: 1),
                  _buildToggleSetting(
                    title: 'Notifications',
                    icon: Icons.notifications_active_rounded,
                    value: settingsViewModel.notificationsEnabled,
                    onChanged: (val) => settingsViewModel.toggleNotifications(val),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              const Text('Account', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 16),
              _buildSettingsCard(
                children: [
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: AppTheme.errorColor.withOpacity(0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.logout_rounded, color: AppTheme.errorColor),
                    ),
                    title: const Text('Logout', style: TextStyle(color: AppTheme.errorColor, fontWeight: FontWeight.w600)),
                    onTap: () async {
                      await authViewModel.logout();
                      if (context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => AuthWrapper()),
                          (route) => false,
                        );
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfo(String name, String email) {
    return Column(
      children: [
        Container(
          height: 100,
          width: 100,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3), width: 2),
          ),
          child: const Icon(Icons.person_rounded, size: 50, color: AppTheme.primaryColor),
        ),
        const SizedBox(height: 16),
        Text('Welcome, $name!', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(email, style: const TextStyle(color: Colors.grey, fontSize: 14)),
      ],
    );
  }

  Widget _buildSettingsCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildCurrencySetting(CurrencyViewModel vm) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppTheme.primaryColor.withOpacity(0.1), shape: BoxShape.circle),
        child: const Icon(Icons.attach_money_rounded, color: AppTheme.primaryColor),
      ),
      title: const Text('Base Currency'),
      trailing: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: vm.availableCurrencies.contains(vm.baseCurrency) ? vm.baseCurrency : null,
          icon: const Icon(Icons.expand_more_rounded),
          items: vm.availableCurrencies.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontWeight: FontWeight.bold)))).toList(),
          onChanged: (val) {
            if (val != null) vm.setBaseCurrency(val);
          },
        ),
      ),
    );
  }

  Widget _buildToggleSetting({required String title, required IconData icon, required bool value, required ValueChanged<bool> onChanged}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppTheme.primaryColor.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(icon, color: AppTheme.primaryColor),
      ),
      title: Text(title),
      trailing: Switch(
        value: value,
        activeColor: AppTheme.primaryColor,
        onChanged: onChanged,
      ),
    );
  }
}
