import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PremiumService {
  static late SharedPreferences prefs;
  static final ValueNotifier<int> changed = ValueNotifier<int>(0);

  static Future<void> init() async => prefs = await SharedPreferences.getInstance();

  static DateTime? get expiry {
    final ms = prefs.getInt('premium_until');
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  static bool get active => expiry?.isAfter(DateTime.now()) ?? false;

  static Future<void> grant24h() async {
    await prefs.setInt('premium_until', DateTime.now().add(const Duration(hours: 24)).millisecondsSinceEpoch);
    changed.value++;
  }
}
