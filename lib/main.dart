import 'dart:async';

import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter/services.dart';

import 'engine.dart';
import 'icons.dart';
import 'screens/shared.dart';
import 'screens/welcome.dart';
import 'store.dart';
import 'ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(RoadLeads(store: await Store.load()));
}

class RoadLeads extends StatelessWidget {
  const RoadLeads({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => Scope(
        store: store,
        child: MaterialApp(
          title: 'Road Leads',
          debugShowCheckedModeBanner: false,
          theme: appTheme(),
          navigatorKey: navigator,
          navigatorObservers: [screens],
          builder: (context, child) => Stack(children: [child!, const Banners()]),
          home: const Home(),
        ),
      );
}

/// Sign-in, or the tabs for whichever side the person is using.
class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) {
    final engine = Scope.of(context).engine;
    return engine.signedIn ? Tabs(key: ValueKey(engine.role), role: engine.role) : const Welcome();
  }
}

/// A short banner for a new notification, so nothing happens silently.
class Banners extends StatefulWidget {
  const Banners({super.key});
  @override
  State<Banners> createState() => _BannersState();
}

class _BannersState extends State<Banners> {
  String? _seen;
  Notice? _shown;
  Timer? _timer;
  bool _first = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final engine = Scope.of(context).engine;
    final newest = engine.notices.where((n) => n.role == engine.role && !n.read).firstOrNull;
    final old = _first || newest == null || newest.id == _seen;
    _first = false;
    _seen = newest?.id;
    if (old) return;
    // No banner for something the current screen is already showing.
    final top = screens.current;
    final isMessage = newest.text.startsWith('New message');
    if (top == 'chat/${newest.requestId}' || (!isMessage && top == 'detail/${newest.requestId}')) return;
    HapticFeedback.mediumImpact();
    _shown = newest;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 3500), () => setState(() => _shown = null));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = _shown;
    if (n == null || !Scope.of(context).engine.signedIn) return const SizedBox.shrink();
    return Positioned(
      top: MediaQuery.paddingOf(context).top + 60,
      left: 12,
      right: 12,
      child: Appear(
        key: ValueKey(n.id),
        child: Material(
          type: MaterialType.transparency,
          child: Pressy(
            onTap: () {
              setState(() => _shown = null);
              openRequest(n.role, n.requestId);
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: C.asphalt, borderRadius: BorderRadius.circular(16), boxShadow: shadow),
              child: Row(spacing: 12, children: [
                const Icon(Mdi.bellRing, color: C.amber),
                Expanded(child: Text(n.text, style: T.body.copyWith(color: C.surface))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
