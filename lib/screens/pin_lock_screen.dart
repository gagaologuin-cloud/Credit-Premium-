import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../config/theme.dart';
import '../services/premium_service.dart';

String hashPin(String pin) => sha256.convert(utf8.encode('cp_$pin')).toString();

class PinGate extends StatefulWidget {
  final Widget child;
  const PinGate({super.key, required this.child});
  @override
  State<PinGate> createState() => _PinGateState();
}

class _PinGateState extends State<PinGate> {
  String? _pin = PremiumService.prefs.getString('pin');
  bool _unlocked = false;
  String _entry = '';
  String? _first;
  String _msg = '';

  @override
  void initState() {
    super.initState();
    if (_pin != null && (PremiumService.prefs.getBool('bio') ?? false)) _bio();
  }

  Future<void> _bio() async {
    try {
      final ok = await LocalAuthentication().authenticate(localizedReason: 'Unlock Credit Premium');
      if (ok && mounted) setState(() => _unlocked = true);
    } catch (_) {}
  }

  void _press(String d) {
    if (_entry.length >= 4) return;
    setState(() { _entry += d; _msg = ''; });
    if (_entry.length == 4) _submit();
  }

  Future<void> _submit() async {
    if (_pin == null) {
      if (_first == null) {
        setState(() { _first = _entry; _entry = ''; });
      } else if (_first == _entry) {
        await PremiumService.prefs.setString('pin', hashPin(_entry));
        setState(() { _pin = hashPin(_entry); _unlocked = true; });
      } else {
        setState(() { _first = null; _entry = ''; _msg = 'PINs do not match. Try again.'; });
      }
    } else if (hashPin(_entry) == _pin) {
      setState(() => _unlocked = true);
    } else {
      setState(() { _entry = ''; _msg = 'Wrong PIN'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_unlocked) return widget.child;
    final setup = _pin == null;
    final title = setup ? (_first == null ? 'Create your 4-digit PIN' : 'Confirm your PIN') : 'Enter PIN';
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const Spacer(),
          const Icon(Icons.lock_rounded, color: gold, size: 56),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          if (setup && _first == null)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Your utang data stays on this phone only. No account, no cloud, no tracking.',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.white60)),
            ),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(4, (i) => Container(
            margin: const EdgeInsets.all(8), width: 16, height: 16,
            decoration: BoxDecoration(shape: BoxShape.circle, color: i < _entry.length ? gold : Colors.white12),
          ))),
          SizedBox(height: 24, child: Text(_msg, style: const TextStyle(color: Colors.redAccent))),
          const Spacer(),
          for (final row in [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], ['bio', '0', 'del']])
            Row(mainAxisAlignment: MainAxisAlignment.center, children: row.map((k) => Padding(
              padding: const EdgeInsets.all(8),
              child: SizedBox(
                width: 76, height: 76,
                child: k == 'bio'
                    ? (!setup && (PremiumService.prefs.getBool('bio') ?? false)
                        ? IconButton(onPressed: _bio, icon: const Icon(Icons.fingerprint, color: gold, size: 34))
                        : const SizedBox())
                    : k == 'del'
                        ? IconButton(onPressed: () => setState(() { if (_entry.isNotEmpty) _entry = _entry.substring(0, _entry.length - 1); }), icon: const Icon(Icons.backspace_outlined))
                        : TextButton(
                            style: TextButton.styleFrom(backgroundColor: panel, shape: const CircleBorder()),
                            onPressed: () => _press(k),
                            child: Text(k, style: const TextStyle(fontSize: 26, color: Colors.white)),
                          ),
              ),
            )).toList()),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }
}
