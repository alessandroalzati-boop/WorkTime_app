import 'package:shared_preferences/shared_preferences.dart';

class NotificationSettings {
  static const String _keyHours = 'notification_hours';
  static const int _defaultHours = 9;

  // Legge le ore di avviso salvate (default 9).
  static Future<int> getHours() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyHours) ?? _defaultHours;
  }

  // Salva le ore di avviso.
  static Future<void> setHours(int hours) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyHours, hours);
  }
}