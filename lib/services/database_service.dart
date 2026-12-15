import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/credit_model.dart';

class DB {
  static late Box _box;
  static final ValueNotifier<int> tick = ValueNotifier<int>(0);

  static Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox('credits');
  }

  static List<Credit> all() {
    final out = <Credit>[];
    for (final e in _box.values) {
      try {
        out.add(Credit.fromMap(Map<String, dynamic>.from(e as Map)));
      } catch (_) {}
    }
    out.sort((a, b) => a.due.compareTo(b.due));
    return out;
  }

  static Future<void> save(Credit c) async {
    await _box.put(c.id, c.toMap());
    tick.value++;
  }

  static Future<void> delete(String id) async {
    await _box.delete(id);
    tick.value++;
  }

  static Future<void> wipe() async {
    await _box.clear();
    tick.value++;
  }
}
