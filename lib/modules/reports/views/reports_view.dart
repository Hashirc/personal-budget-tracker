import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/viewmodels/transaction_viewmodel.dart';
import '../../../core/viewmodels/currency_viewmodel.dart';
import '../../../core/utils/theme.dart';
import '../../../core/utils/category_utils.dart';

class ReportsView extends StatelessWidget {
  const ReportsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<TransactionViewModel>(context);
    final cvm = Provider.of<CurrencyViewModel>(context);
    final fmt = NumberFormat.simpleCurrency(name: cvm.baseCurrency);

    double totalIncome = 0;
    double totalExpense = 0;
    for (var tx in vm.transactions) {
      double converted = cvm.convert(tx.amount, tx.currency ?? 'USD');
      if (tx.type == TransactionType.income) totalIncome += converted;
      else totalExpense += converted;
    }
    final savings = totalIncome - totalExpense;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSummaryCards(context, totalIncome, totalExpense, savings, fmt),
              const SizedBox(height: 32),
              const Text('Monthly Spending', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildMonthlyBarChart(context, vm.transactions, cvm),
              const SizedBox(height: 32),
              const Text('Expenses by Category', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildCategoryPieChart(context, vm.transactions, cvm, fmt),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context, double income, double expense, double savings, NumberFormat fmt) {
    return Row(
      children: [
        Expanded(child: _buildMiniCard(context, 'Income', fmt.format(income), AppTheme.successColor, Icons.arrow_downward_rounded)),
        const SizedBox(width: 12),
        Expanded(child: _buildMiniCard(context, 'Expense', fmt.format(expense), AppTheme.errorColor, Icons.arrow_upward_rounded)),
        const SizedBox(width: 12),
        Expanded(child: _buildMiniCard(context, 'Savings', fmt.format(savings), AppTheme.primaryColor, Icons.account_balance_wallet_rounded)),
      ],
    );
  }

  Widget _buildMiniCard(BuildContext context, String title, String amount, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          const SizedBox(height: 4),
          Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _buildMonthlyBarChart(BuildContext context, List<TransactionModel> txs, CurrencyViewModel cvm) {
    final now = DateTime.now();
    List<double> monthlyTotals = List.filled(6, 0.0);
    List<String> monthLabels = [];

    for (int i = 5; i >= 0; i--) {
      DateTime targetMonth = DateTime(now.year, now.month - i, 1);
      monthLabels.add(DateFormat.MMM().format(targetMonth));
      
      double total = 0;
      for (var tx in txs) {
        if (tx.type == TransactionType.expense &&
            tx.date.year == targetMonth.year &&
            tx.date.month == targetMonth.month) {
          total += cvm.convert(tx.amount, tx.currency ?? 'USD');
        }
      }
      monthlyTotals[5 - i] = total;
    }

    double maxY = monthlyTotals.reduce((a, b) => a > b ? a : b);
    if (maxY == 0) maxY = 100;
    else maxY = maxY * 1.2;

    return Container(
      height: 220,
      padding: const EdgeInsets.only(top: 24, bottom: 16, left: 16, right: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY,
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(monthLabels[value.toInt()], style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY == 0 ? 25 : maxY / 4,
            getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.withOpacity(0.1), strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(6, (i) {
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: monthlyTotals[i],
                  color: AppTheme.primaryColor,
                  width: 16,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                )
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildCategoryPieChart(BuildContext context, List<TransactionModel> txs, CurrencyViewModel cvm, NumberFormat fmt) {
    final now = DateTime.now();
    Map<String, double> categoryTotals = {};
    for (var tx in txs) {
      if (tx.type == TransactionType.expense && tx.date.year == now.year && tx.date.month == now.month) {
        double converted = cvm.convert(tx.amount, tx.currency ?? 'USD');
        categoryTotals[tx.category] = (categoryTotals[tx.category] ?? 0) + converted;
      }
    }

    if (categoryTotals.isEmpty) {
      return Container(
        height: 150,
        alignment: Alignment.center,
        child: const Text('No expenses this month.', style: TextStyle(color: Colors.grey)),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 50,
                sections: _buildPieSections(categoryTotals),
              ),
            ),
          ),
          const SizedBox(height: 24),
          ...categoryTotals.entries.map((e) {
            Color c = CategoryUtils.getColor(e.key);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                children: [
                  Container(width: 12, height: 12, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w500))),
                  Text(fmt.format(e.value), style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            );
          }).toList()
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildPieSections(Map<String, double> data) {
    final total = data.values.fold(0.0, (a, b) => a + b);
    return data.entries.map((e) {
      final percentage = (e.value / total) * 100;
      return PieChartSectionData(
        color: CategoryUtils.getColor(e.key),
        value: e.value,
        title: '${percentage.toStringAsFixed(0)}%',
        radius: 40,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();
  }

  // CategoryUtils fully replaces private color map grab
}
