import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const gold = Color(0xFFD4AF37);
const panel = Color(0xFF161616);
final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();
final money = NumberFormat.currency(symbol: '₱', decimalDigits: 2);

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0A0A0A),
      colorScheme: const ColorScheme.dark(primary: gold, secondary: gold, surface: panel),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0A0A0A), foregroundColor: Colors.white),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: panel,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );

class GoldButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const GoldButton(this.text, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFF1D77A), gold, Color(0xFFA8851F)]),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: gold.withOpacity(0.3), blurRadius: 14, offset: const Offset(0, 5))],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(child: Text(text, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 16))),
            ),
          ),
        ),
      );
}
