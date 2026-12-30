// Connects the rules in engine.dart to the screens and saves state on the phone.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'engine.dart';

const _key = 'roadleads.state.v1';

int nowMs() => DateTime.now().millisecondsSinceEpoch;

class Store extends ChangeNotifier {
  Store(this.engine, this._prefs) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => run((e) => e.tick(nowMs())));
  }

  Engine engine;
  final SharedPreferences _prefs;
  late final Timer _timer;

  static Future<Store> load() async {
    final prefs = await SharedPreferences.getInstance();
    var engine = Engine();
    try {
      final saved = prefs.getString(_key);
      if (saved != null) engine = Engine.fromJson(jsonDecode(saved));
    } catch (_) {
      // Unreadable saved data: start fresh instead of showing a blank screen.
    }
    return Store(engine, prefs);
  }

  void run(void Function(Engine engine) change) {
    final before = engine.revision;
    change(engine);
    if (engine.revision == before) return;
    _prefs.setString(_key, jsonEncode(engine.toJson()));
    notifyListeners();
  }

  void signOut() {
    engine = Engine();
    _prefs.remove(_key);
    notifyListeners();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}

class Scope extends InheritedNotifier<Store> {
  const Scope({super.key, required Store store, required super.child}) : super(notifier: store);
  static Store of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<Scope>()!.notifier!;
}
