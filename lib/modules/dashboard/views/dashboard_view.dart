import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/viewmodels/transaction_viewmodel.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../../../core/viewmodels/currency_viewmodel.dart';
import '../../../core/utils/theme.dart';
import '../../../core/utils/category_utils.dart';
import '../../transactions/views/add_transaction_view.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final transactionViewModel = Provider.of<TransactionViewModel>(context);
    final authViewModel = Provider.of<AuthViewModel>(context);
    final currencyViewModel = Provider.of<CurrencyViewModel>(context);
    
    final fmt = NumberFormat.simpleCurrency(name: currencyViewModel.baseCurrency);

    double totalIncome = 0;
    double totalExpense = 0;
    for (var tx in transactionViewModel.transactions) {
      double converted = currencyViewModel.convert(tx.amount, tx.currency ?? 'USD');
      if (tx.type == TransactionType.income) {
        totalIncome += converted;
      } else {
        totalExpense += converted;
      }
    }
    double totalBalance = totalIncome - totalExpense;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildBalanceCard(context, totalBalance, totalIncome, totalExpense, fmt),
              const SizedBox(height: 24),
              _buildQuickActions(context),
              const SizedBox(height: 24),
              _buildVisualChart(context, totalIncome, totalExpense),
              const SizedBox(height: 24),
              const Text(
                'Recent Transactions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildRecentTransactions(context, transactionViewModel, currencyViewModel, fmt),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard(BuildContext context, double balance, double income, double expense, NumberFormat fmt) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF10B981)], // Deep Green to Emerald
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text('Total Balance', style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            fmt.format(balance),
            style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem(context, 'Income', income, AppTheme.successColor, Icons.arrow_downward_rounded, fmt),
              _buildSummaryItem(context, 'Expenses', expense, Colors.redAccent.shade100, Icons.arrow_upward_rounded, fmt),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(BuildContext context, String title, double amount, Color color, IconData icon, NumberFormat fmt) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            Text(fmt.format(amount), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        )
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTransactionView()));
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Income'),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successColor),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTransactionView()));
            },
            icon: const Icon(Icons.remove_rounded),
            label: const Text('Add Expense'),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
          ),
        ),
      ],
    );
  }

  Widget _buildVisualChart(BuildContext context, double totalIncome, double totalExpense) {
    if (totalExpense == 0 && totalIncome == 0) return const SizedBox.shrink();

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sectionsSpace: 0,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(
                    color: AppTheme.successColor,
                    value: totalIncome > 0 ? totalIncome : 1,
                    title: 'Inc',
                    radius: 30,
                    titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  if (totalExpense > 0)
                    PieChartSectionData(
                      color: AppTheme.errorColor,
                      value: totalExpense,
                      title: 'Exp',
                      radius: 30,
                      titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                ],
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildChartLegend('Income', AppTheme.successColor),
              const SizedBox(height: 12),
              _buildChartLegend('Expense', AppTheme.errorColor),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildChartLegend(String label, Color color) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildRecentTransactions(BuildContext context, TransactionViewModel vm, CurrencyViewModel cvm, NumberFormat fmt) {
    if (vm.transactions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        alignment: Alignment.center,
        child: const Text('No transactions yet.\nAdd some to get started!', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
      );
    }
    final recent = vm.transactions.take(5).toList();
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: recent.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final tx = recent[index];
        final isIncome = tx.type == TransactionType.income;
        final convertedAmount = cvm.convert(tx.amount, tx.currency ?? 'USD');

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2)),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isIncome ? AppTheme.successColor.withOpacity(0.1) : AppTheme.errorColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  CategoryUtils.getIcon(tx.category),
                  color: isIncome ? AppTheme.successColor : AppTheme.errorColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tx.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(tx.category, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${isIncome ? '+' : '-'}${fmt.format(convertedAmount)}',
                    style: TextStyle(
                      color: isIncome ? AppTheme.successColor : AppTheme.errorColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(DateFormat.MMMEd().format(tx.date), style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // CategoryUtils fully replaces private icon grab
}
