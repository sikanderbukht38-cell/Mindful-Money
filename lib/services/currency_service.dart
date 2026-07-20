import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CurrencyService {
  static const String _apiKey = '70f7caaf3d5445800b4431c8';
  static const String _baseUrl =
      'https://v6.exchangerate-api.com/v6/$_apiKey/latest/PKR';

  Map<String, double> _rates = {};
  DateTime? _lastFetched;

  Future<Map<String, double>> getRates() async {
    // Return cached if fetched within 1 hour
    if (_rates.isNotEmpty &&
        _lastFetched != null &&
        DateTime.now().difference(_lastFetched!).inHours < 1) {
      return _rates;
    }

    // Try loading from SharedPreferences cache
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('currency_rates');
    final cachedTime = prefs.getInt('currency_rates_time');

    if (cached != null && cachedTime != null) {
      final age = DateTime.now().millisecondsSinceEpoch - cachedTime;
      if (age < 3600000) {
        // 1 hour in ms
        _rates = Map<String, double>.from(
          jsonDecode(cached).map(
                (k, v) => MapEntry(k, (v as num).toDouble()),
          ),
        );
        return _rates;
      }
    }

    // Fetch fresh rates
    try {
      final response = await http.get(Uri.parse(_baseUrl));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final conversionRates =
        data['conversion_rates'] as Map<String, dynamic>;

        _rates = {
          'USD': (conversionRates['USD'] as num).toDouble(),
          'EUR': (conversionRates['EUR'] as num).toDouble(),
          'GBP': (conversionRates['GBP'] as num).toDouble(),
          'SAR': (conversionRates['SAR'] as num).toDouble(),
          'AED': (conversionRates['AED'] as num).toDouble(),
        };

        _lastFetched = DateTime.now();

        // Cache to SharedPreferences
        await prefs.setString('currency_rates', jsonEncode(_rates));
        await prefs.setInt('currency_rates_time',
            DateTime.now().millisecondsSinceEpoch);

        return _rates;
      }
    } catch (e) {
      // Return last cached if available
      if (_rates.isNotEmpty) return _rates;
    }

    // Fallback rates if everything fails
    return {
      'USD': 0.0036,
      'EUR': 0.0033,
      'GBP': 0.0028,
      'SAR': 0.0135,
      'AED': 0.0132,
    };
  }

  double convert(double pkrAmount, double rate) {
    return pkrAmount * rate;
  }

  String formatConverted(double amount, String currency) {
    final symbols = {
      'USD': '\$',
      'EUR': '€',
      'GBP': '£',
      'SAR': '﷼',
      'AED': 'د.إ',
    };
    final symbol = symbols[currency] ?? currency;
    return '$symbol${amount.toStringAsFixed(2)}';
  }
}