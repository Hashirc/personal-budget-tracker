import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CurrencyService {
  final String _cacheKey = 'exchange_rates';
  final String _apiUrl = 'https://api.exchangerate-api.com/v4/latest/USD';

  Map<String, double> _rates = {'USD': 1.0};

  Future<void> fetchRates() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final Map<String, dynamic> apiRates = data['rates'];
        
        _rates = apiRates.map((key, value) => MapEntry(key, (value as num).toDouble()));
        
        // Cache rates
        final prefs = await SharedPreferences.getInstance();
        prefs.setString(_cacheKey, json.encode(_rates));
      } else {
        await _loadCachedRates();
      }
    } catch (e) {
      await _loadCachedRates();
      print("Error fetching rates: \$e");
    }
  }

  Future<void> _loadCachedRates() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedData = prefs.getString(_cacheKey);
    if (cachedData != null) {
      final Map<String, dynamic> data = json.decode(cachedData);
      _rates = data.map((key, value) => MapEntry(key, (value as num).toDouble()));
    }
  }

  // Convert amount from one currency to another
  double convert(double amount, String fromCurrency, String toCurrency) {
    if (_rates.isEmpty || !_rates.containsKey(fromCurrency) || !_rates.containsKey(toCurrency)) {
      return amount; // Fallback
    }

    // Convert from 'fromCurrency' to USD
    double amountInUsd = amount / _rates[fromCurrency]!;
    // Convert from USD to 'toCurrency'
    return amountInUsd * _rates[toCurrency]!;
  }

  List<String> getAvailableCurrencies() {
    return _rates.keys.toList()..sort();
  }
}
