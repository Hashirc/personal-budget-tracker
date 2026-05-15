import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../viewmodels/transaction_viewmodel.dart';
import '../../../core/viewmodels/currency_viewmodel.dart';
import '../../user/viewmodels/settings_viewmodel.dart';
import '../../../core/utils/theme.dart';
import '../../../core/utils/category_utils.dart';
import '../../../main.dart';
import 'scan_view.dart';

class AddTransactionView extends StatefulWidget {
  final String? initialTitle;
  final double? initialAmount;
  final DateTime? initialDate;

  const AddTransactionView({
    Key? key,
    this.initialTitle,
    this.initialAmount,
    this.initialDate,
  }) : super(key: key);

  @override
  _AddTransactionViewState createState() => _AddTransactionViewState();
}

class _AddTransactionViewState extends State<AddTransactionView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  
  TransactionType _selectedType = TransactionType.expense;
  String _selectedCategory = 'Food';
  DateTime _selectedDate = DateTime.now();

  final List<String> _expenseCategories = [
    'Shopping', 'Food', 'Phone', 'Entertainment', 'Education', 'Beauty',
    'Sports', 'Social', 'Transportation', 'Clothing', 'Car', 'Alcohol',
    'Cigarettes', 'Electronics', 'Travels', 'Health', 'Pets', 'Repairs',
    'Housing', 'Home', 'Gifts', 'Donations', 'Lottery', 'Snacks', 'Kids',
    'Vegetables', 'Fruits', 'Others'
  ];
  final List<String> _incomeCategories = [
    'Salary', 'Investment', 'Part-time', 'Bonus', 'Others'
  ];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialTitle != null) _titleController.text = widget.initialTitle!;
    if (widget.initialAmount != null) _amountController.text = widget.initialAmount!.toString();
    if (widget.initialDate != null) _selectedDate = widget.initialDate!;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionViewModel = Provider.of<TransactionViewModel>(context, listen: false);

    List<String> currentCategories = _selectedType == TransactionType.expense 
        ? _expenseCategories 
        : _incomeCategories;

    if (!currentCategories.contains(_selectedCategory)) {
        _selectedCategory = currentCategories.first;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Transaction'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTypeSelector(),
                const SizedBox(height: 24),
                _buildCard(
                  child: Column(
                    children: [
                      _buildAmountField(),
                      const Divider(height: 32),
                      _buildTitleField(),
                      const Divider(height: 32),
                      _buildDateField(),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _buildCategoryField(currentCategories),
                const SizedBox(height: 24),
                _buildScanReceiptButton(),
                const SizedBox(height: 32),
                _buildSaveButton(transactionViewModel),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(child: _buildTypeButton(TransactionType.expense, 'Expense', AppTheme.errorColor)),
          Expanded(child: _buildTypeButton(TransactionType.income, 'Income', AppTheme.successColor)),
        ],
      ),
    );
  }

  Widget _buildTypeButton(TransactionType type, String label, Color color) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? color : Colors.grey,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: child,
    );
  }

  Widget _buildAmountField() {
    return TextFormField(
      controller: _amountController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
      decoration: const InputDecoration(
        prefixText: '\$ ',
        prefixStyle: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.grey),
        labelText: 'Amount',
        labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
        border: InputBorder.none,
        errorStyle: TextStyle(height: 0.5),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Please enter an amount';
        if (double.tryParse(value) == null) return 'Invalid number';
        return null;
      },
    );
  }

  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleController,
      decoration: const InputDecoration(
        labelText: 'Notes / Title',
        border: InputBorder.none,
        icon: Icon(Icons.notes_rounded, color: Colors.grey),
      ),
      validator: (value) => value!.isEmpty ? 'Please enter a title' : null,
    );
  }

  Widget _buildCategoryField(List<String> categories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0),
          child: Text('Select Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisExtent: 110, // Locks exact row heights perfectly across devices
            crossAxisSpacing: 4,
            mainAxisSpacing: 8,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            final isSelected = _selectedCategory == category;
            final activeColor = CategoryUtils.getColor(category);
            final isDark = Theme.of(context).brightness == Brightness.dark;
            
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = category),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    height: 58,
                    width: 58,
                    decoration: BoxDecoration(
                      color: isSelected ? activeColor : (isDark ? Colors.grey.shade800 : Colors.grey.shade100),
                      shape: BoxShape.circle,
                      border: isSelected 
                          ? Border.all(color: activeColor, width: 2.0)
                          : null,
                    ),
                    child: Icon(
                      CategoryUtils.getIcon(category), 
                      color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.grey.shade700), 
                      size: 28
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    category,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.1,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? activeColor : Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // CategoryUtils fully replaces private icon grab

  Widget _buildDateField() {
    return InkWell(
      onTap: () async {
        DateTime? picked = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2000),
          lastDate: DateTime(2101),
        );
        if (picked != null) setState(() => _selectedDate = picked);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded, color: Colors.grey),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Date', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                const SizedBox(height: 4),
                Text(DateFormat.yMMMd().format(_selectedDate), style: const TextStyle(fontSize: 16)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanReceiptButton() {
    return OutlinedButton.icon(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ScanView()),
        );
      },
      icon: const Icon(Icons.camera_alt_rounded),
      label: const Text('Scan Receipt'),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: const BorderSide(color: AppTheme.primaryColor),
        foregroundColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildSaveButton(TransactionViewModel vm) {
    return ElevatedButton(
      onPressed: _isLoading ? null : () => _saveTransaction(vm),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        backgroundColor: AppTheme.primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
      ),
      child: _isLoading 
          ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : const Text('Save Transaction', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
    );
  }

  Future<void> _saveTransaction(TransactionViewModel vm) async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final cvm = Provider.of<CurrencyViewModel>(context, listen: false);

        TransactionModel newTx = TransactionModel(
          id: '',
          title: _titleController.text.trim(),
          amount: double.parse(_amountController.text.trim()),
          date: _selectedDate,
          category: _selectedCategory,
          type: _selectedType,
          currency: cvm.baseCurrency,
        );

        await vm.addTransaction(newTx);

        if (mounted) {
          setState(() => _isLoading = false);
          
          final settings = Provider.of<SettingsViewModel>(context, listen: false);
          if (settings.notificationsEnabled) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Transaction saved successfully!'),
                backgroundColor: AppTheme.successColor,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          }

          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          } else {
            _titleController.clear();
            _amountController.clear();
            setState(() => _selectedDate = DateTime.now());
          }
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save transaction: $e'),
              backgroundColor: AppTheme.errorColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      }
    }
  }
}
