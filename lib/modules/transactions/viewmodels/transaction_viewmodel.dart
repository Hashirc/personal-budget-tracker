import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/transaction_model.dart';
import '../services/firestore_service.dart';

class TransactionViewModel extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<TransactionModel> _transactions = [];
  List<TransactionModel> get transactions => _transactions;

  double get totalBalance => totalIncome - totalExpense;

  double get totalIncome {
    return _transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get totalExpense {
    return _transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  TransactionViewModel() {
    _listenToTransactions();
  }

  void _listenToTransactions() {
    if (Firebase.apps.isEmpty) {
      _transactions = [];
      notifyListeners();
      return;
    }
    _firestoreService.getTransactions().listen((data) {
      _transactions = data;
      notifyListeners();
    });
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    if (Firebase.apps.isEmpty) {
      transaction.id = DateTime.now().millisecondsSinceEpoch.toString();
      _transactions.insert(0, transaction);
      notifyListeners();
      return;
    }
    await _firestoreService.addTransaction(transaction);
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    if (Firebase.apps.isEmpty) {
      final index = _transactions.indexWhere((t) => t.id == transaction.id);
      if (index != -1) {
        _transactions[index] = transaction;
        notifyListeners();
      }
      return;
    }
    await _firestoreService.updateTransaction(transaction);
  }

  Future<void> deleteTransaction(String id) async {
    if (Firebase.apps.isEmpty) {
      _transactions.removeWhere((t) => t.id == id);
      notifyListeners();
      return;
    }
    await _firestoreService.deleteTransaction(id);
  }
}
