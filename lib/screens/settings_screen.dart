import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/legal_config.dart';
import '../config/theme.dart';
import '../main.dart';
import '../services/alarm_service.dart';
import '../services/database_service.dart';
import '../services/premium_service.dart';
import 'pin_lock_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _open(String url) async {
    var ok = false;
    try { ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication); } catch (_) {}
    if (!ok && mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot open link. Check internet.')));
  }

  Future<void> _changePin() async {
    final ctrl = TextEditingController();
    final v = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('New 4-digit PIN'),
        content: TextField(controller: ctrl, keyboardType: TextInputType.number, maxLength: 4, obscureText: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(d, ctrl.text), child: const Text('Save')),
        ],
      ),
    );
    if (v != null && RegExp(r'^\d{4}$').hasMatch(v)) {
      await PremiumService.prefs.setString('pin', hashPin(v));
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN changed')));
    }
  }

  Future<void> _pickSound() async {
    if (!PremiumService.active) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Custom alarm tunes are a Premium feature')));
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Alarm sound'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final n in AlarmService.sounds.keys)
              ListTile(
                title: Text(n),
                trailing: n == AlarmService.soundName ? const Icon(Icons.check, color: gold) : null,
                onTap: () async {
                  await PremiumService.prefs.setString('alarmSound', n);
                  AlarmService.preview(n);
                  setD(() {});
                },
              ),
          ]),
          actions: [TextButton(onPressed: () { AlarmService.stopRing(); Navigator.pop(d); }, child: const Text('Done'))],
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _wipe() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Delete all my data?'),
        content: const Text('All credits, payments, PIN and settings will be permanently erased from this phone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Delete everything', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (ok != true) return;
    await AlarmService.cancelAll();
    await DB.wipe();
    await PremiumService.prefs.clear();
    runApp(const CreditApp());
  }

  @override
  Widget build(BuildContext context) {
    final bio = PremiumService.prefs.getBool('bio') ?? false;
    Widget sect(String t) => Padding(padding: const EdgeInsets.fromLTRB(4, 18, 0, 6), child: Text(t, style: const TextStyle(color: gold, fontWeight: FontWeight.w800)));
    return SafeArea(
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Settings', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: gold)),
        sect('Account'),
        ListTile(
          leading: const Icon(Icons.workspace_premium, color: gold),
          title: const Text('Premium status'),
          subtitle: Text(PremiumService.active
              ? 'Premium until ${DateFormat('MMM d, y • h:mm a').format(PremiumService.expiry!)}'
              : 'Free'),
        ),
        sect('Security'),
        ListTile(leading: const Icon(Icons.pin_outlined), title: const Text('Change PIN'), onTap: _changePin),
        SwitchListTile(
          secondary: const Icon(Icons.fingerprint), title: const Text('Biometric unlock'), value: bio, activeColor: gold,
          onChanged: (v) async { await PremiumService.prefs.setBool('bio', v); setState(() {}); },
        ),
        sect('Legal'),
        ListTile(leading: const Icon(Icons.shield_outlined), title: const Text('Privacy Policy'), subtitle: const Text('Opens in browser'), onTap: () => _open(LegalConfig.privacyPolicyUrl)),
        ListTile(leading: const Icon(Icons.description_outlined), title: const Text('Terms of Use'), subtitle: const Text('Opens in browser'), onTap: () => _open(LegalConfig.termsUrl)),
        sect('Alarm'),
        ListTile(
          leading: const Icon(Icons.music_note),
          title: const Text('Alarm sound'),
          subtitle: Text(PremiumService.active ? AlarmService.soundName : 'Premium Ring (custom tunes need Premium)'),
          onTap: _pickSound,
        ),
        sect('Data'),
        ListTile(leading: const Icon(Icons.delete_forever, color: Colors.redAccent), title: const Text('Delete All My Data'), onTap: _wipe),
        sect('About'),
        const ListTile(leading: Icon(Icons.info_outline), title: Text('Credit Premium'), subtitle: Text('Version 1.0.0')),
      ]),
    );
  }
}
