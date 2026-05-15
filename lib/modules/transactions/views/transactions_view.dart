import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../viewmodels/transaction_viewmodel.dart';
import '../../../core/viewmodels/currency_viewmodel.dart';
import '../../../core/utils/theme.dart';
import '../../../core/utils/category_utils.dart';

enum TransactionFilter { all, daily, weekly, monthly }

class TransactionsView extends StatefulWidget {
  const TransactionsView({Key? key}) : super(key: key);

  @override
  _TransactionsViewState createState() => _TransactionsViewState();
}

class _TransactionsViewState extends State<TransactionsView> {
  TransactionFilter _currentFilter = TransactionFilter.all;

  @override
  Widget build(BuildContext context) {
    final transactionViewModel = Provider.of<TransactionViewModel>(context);
    List<TransactionModel> filteredTransactions = _getFilteredTransactions(transactionViewModel.transactions);
    
    final currencyViewModel = Provider.of<CurrencyViewModel>(context);
    final fmt = NumberFormat.simpleCurrency(name: currencyViewModel.baseCurrency);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildFilterTabs(),
            Expanded(
              child: filteredTransactions.isEmpty
                  ? _buildEmptyState()
                  : _buildTransactionList(filteredTransactions, transactionViewModel, currencyViewModel, fmt),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: TransactionFilter.values.map((filter) {
          final isSelected = _currentFilter == filter;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _currentFilter = filter),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isSelected 
                      ? [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] 
                      : [],
                ),
                alignment: Alignment.center,
                child: Text(
                  _filterName(filter),
                  style: TextStyle(
                    color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _filterName(TransactionFilter filter) {
    switch (filter) {
      case TransactionFilter.all: return 'All';
      case TransactionFilter.daily: return 'Daily';
      case TransactionFilter.weekly: return 'Weekly';
      case TransactionFilter.monthly: return 'Monthly';
    }
  }

  List<TransactionModel> _getFilteredTransactions(List<TransactionModel> allTransactions) {
    final now = DateTime.now();
    switch (_currentFilter) {
      case TransactionFilter.daily:
        return allTransactions.where((t) => 
          t.date.year == now.year && t.date.month == now.month && t.date.day == now.day
        ).toList();
      case TransactionFilter.weekly:
        final lastWeek = now.subtract(const Duration(days: 7));
        return allTransactions.where((t) => t.date.isAfter(lastWeek)).toList();
      case TransactionFilter.monthly:
        return allTransactions.where((t) => 
          t.date.year == now.year && t.date.month == now.month
        ).toList();
      case TransactionFilter.all:
      default:
        return allTransactions;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_rounded, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text(
            'No transactions found.',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList(List<TransactionModel> transactions, TransactionViewModel vm, CurrencyViewModel cvm, NumberFormat fmt) {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final tx = transactions[index];
        final isIncome = tx.type == TransactionType.income;
        final convertedAmount = cvm.convert(tx.amount, tx.currency ?? 'USD');

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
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
                    Text('${tx.category} • ${DateFormat.MMMEd().format(tx.date)}', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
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
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => vm.deleteTransaction(tx.id),
                    child: const Icon(Icons.delete_outline_rounded, color: Colors.grey, size: 20),
                  ),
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
