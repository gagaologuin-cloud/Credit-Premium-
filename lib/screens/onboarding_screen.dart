import 'package:flutter/material.dart';
import '../config/theme.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onDone;
  const OnboardingScreen({super.key, required this.onDone});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _i = 0;
  static const _pages = [
    [Icons.alarm, 'Track Your Utang', 'Add loans, utang, hulugan in 10 seconds.'],
    [Icons.notifications_active, 'Alarm That Really Rings', 'Never miss a due date with loud alarm.'],
    [Icons.shield, 'Private For You Only', 'Your data stays only on your phone. No selling.'],
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = _i == _pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: widget.onDone, child: const Text('Skip', style: TextStyle(color: Colors.white54))),
          ),
          Expanded(
            child: PageView.builder(
              controller: _ctrl,
              itemCount: _pages.length,
              onPageChanged: (v) => setState(() => _i = v),
              itemBuilder: (_, n) => Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(
                    padding: const EdgeInsets.all(36),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: panel,
                      border: Border.all(color: gold.withOpacity(0.5), width: 2),
                      boxShadow: [BoxShadow(color: gold.withOpacity(0.25), blurRadius: 30)],
                    ),
                    child: Icon(_pages[n][0] as IconData, size: 84, color: gold),
                  ),
                  const SizedBox(height: 36),
                  Text(_pages[n][1] as String, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  Text(_pages[n][2] as String, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Colors.white60)),
                ]),
              ),
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(_pages.length, (n) => AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.all(4),
            width: n == _i ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(color: n == _i ? gold : Colors.white24, borderRadius: BorderRadius.circular(8)),
          ))),
          Padding(
            padding: const EdgeInsets.all(24),
            child: GoldButton(last ? 'Get Started' : 'Next', () {
              if (last) {
                widget.onDone();
              } else {
                _ctrl.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
              }
            }),
          ),
        ]),
      ),
    );
  }
}
