import 'package:flutter/material.dart';
import 'config/theme.dart';
import 'screens/add_credit_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';
import 'screens/pin_lock_screen.dart';
import 'screens/premium_screen.dart';
import 'screens/settings_screen.dart';
import 'services/ads_service.dart';
import 'services/alarm_service.dart';
import 'services/database_service.dart';
import 'services/premium_service.dart';
import 'widgets/banner_ad_widget.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await PremiumService.init();
    await DB.init();
    await AlarmService.init();
    AdsService.init(); // not awaited: never blocks startup
  } catch (_) {}
  runApp(const CreditApp());
}

class CreditApp extends StatelessWidget {
  const CreditApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        navigatorKey: navKey,
        title: 'Credit Premium',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const Root(),
      );
}

class Root extends StatefulWidget {
  const Root({super.key});
  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  bool _done = PremiumService.prefs.getBool('onboarding_done') ?? false;

  @override
  Widget build(BuildContext context) {
    if (_done) return const PinGate(child: Shell());
    return OnboardingScreen(onDone: () async {
      await PremiumService.prefs.setBool('onboarding_done', true);
      if (mounted) setState(() => _done = true);
    });
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int i = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => AlarmService.handleLaunch());
  }
  static const pages = [HomeScreen(), SizedBox(), CalendarScreen(), PremiumScreen(), SettingsScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[i],
      bottomNavigationBar: ValueListenableBuilder<int>(
        valueListenable: PremiumService.changed,
        builder: (context, _, __) => Column(mainAxisSize: MainAxisSize.min, children: [
          if (!PremiumService.active) const BannerAdWidget(),
          NavigationBar(
            backgroundColor: const Color(0xFF111111),
            indicatorColor: gold.withOpacity(0.25),
            selectedIndex: i,
            onDestinationSelected: (n) {
              if (n == 1) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AddCreditScreen()));
              } else {
                setState(() => i = n);
              }
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: gold), label: 'Home'),
              NavigationDestination(icon: Icon(Icons.add_circle_outline), label: 'Add'),
              NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month, color: gold), label: 'Calendar'),
              NavigationDestination(icon: Icon(Icons.workspace_premium_outlined), selectedIcon: Icon(Icons.workspace_premium, color: gold), label: 'Premium'),
              NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings, color: gold), label: 'Settings'),
            ],
          ),
        ]),
      ),
    );
  }
}
