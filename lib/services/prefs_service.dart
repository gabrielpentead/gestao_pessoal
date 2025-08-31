// services/prefs_service.dart

import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  static const _currencyKey = 'currency';
  static const _dailyLimitKey = 'dailyLimit';

  static Future<void> saveSettings(String currency, double limit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, currency);
    await prefs.setDouble(_dailyLimitKey, limit);
  }

  static Future<String> getCurrency() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currencyKey) ?? 'R\$';
  }

  static Future<double> getDailyLimit() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_dailyLimitKey) ?? 0.0;
  }
}