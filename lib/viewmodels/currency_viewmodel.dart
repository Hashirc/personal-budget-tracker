import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/currency_service.dart';

class CurrencyViewModel extends ChangeNotifier {
  final CurrencyService _currencyService = CurrencyService();
  String _baseCurrency = 'USD';

  String get baseCurrency => _baseCurrency;
  List<String> get availableCurrencies => _currencyService.getAvailableCurrencies();

  CurrencyViewModel() {
    _init();
  }

  Future<void> _init() async {
    await _currencyService.fetchRates();
    final prefs = await SharedPreferences.getInstance();
    _baseCurrency = prefs.getString('base_currency') ?? 'USD';
    notifyListeners();
  }

  Future<void> setBaseCurrency(String currency) async {
    _baseCurrency = currency;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('base_currency', currency);
    notifyListeners();
  }

  double convert(double amount, String fromCurrency) {
    return _currencyService.convert(amount, fromCurrency, _baseCurrency);
  }
}
