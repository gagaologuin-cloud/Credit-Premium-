import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/premium_service.dart';

class Cat {
  final String name;
  final IconData icon;
  final Color color;
  final bool premium;
  const Cat(this.name, this.icon, this.color, {this.premium = false});
}

class CategoryStore {
  static const _gold = Color(0xFFD4AF37);

  static const List<Cat> builtIn = [
    Cat('Utang Ko', Icons.call_received, _gold),
    Cat('Pinautang Ko', Icons.call_made, _gold),
    Cat('Water Bill', Icons.water_drop, Colors.lightBlueAccent),
    Cat('Electric Bill', Icons.bolt, Colors.amberAccent),
    Cat('Internet / Load', Icons.wifi, Colors.cyanAccent),
    Cat('Others', Icons.category, Colors.white70),
    Cat('Rent', Icons.home, Colors.orangeAccent, premium: true),
    Cat('Phone Bill', Icons.phone_android, Colors.greenAccent, premium: true),
    Cat('School', Icons.school, Colors.purpleAccent, premium: true),
    Cat('Grocery', Icons.shopping_cart, Colors.lightGreenAccent, premium: true),
    Cat('Motor / Car', Icons.directions_car, Colors.redAccent, premium: true),
    Cat('Credit Card', Icons.credit_card, _gold, premium: true),
    Cat('Insurance / SSS / Pag-IBIG', Icons.verified_user, Colors.tealAccent, premium: true),
  ];

  static const List<IconData> iconChoices = [
    Icons.star, Icons.favorite, Icons.pets, Icons.flight, Icons.sports_esports, Icons.local_hospital,
    Icons.fitness_center, Icons.restaurant, Icons.shopping_bag, Icons.build, Icons.child_care, Icons.work,
  ];

  static final List<Color> colorChoices = [
    const Color(0xFFD4AF37), Colors.redAccent, Colors.lightBlueAccent, Colors.greenAccent, Colors.purpleAccent, Colors.orangeAccent,
  ];

  /// Custom categories are saved in SharedPreferences as JSON.
  static List<Cat> custom() {
    try {
      final raw = PremiumService.prefs.getString('custom_cats');
      if (raw == null) return [];
      return (jsonDecode(raw) as List).map((e) {
        final m = Map<String, dynamic>.from(e as Map);
        final i = (m['i'] as int).clamp(0, iconChoices.length - 1);
        return Cat(m['n'] as String, iconChoices[i], Color(m['c'] as int), premium: true);
      }).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> addCustom(String name, int iconIndex, Color color) async {
    final raw = PremiumService.prefs.getString('custom_cats');
    final list = raw == null ? <dynamic>[] : (jsonDecode(raw) as List);
    list.add({'n': name, 'i': iconIndex, 'c': color.value});
    await PremiumService.prefs.setString('custom_cats', jsonEncode(list));
  }
}
