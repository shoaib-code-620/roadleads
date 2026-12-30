import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import '../data.dart';
import '../engine.dart';
import '../icons.dart';
import '../road.dart';
import '../store.dart';
import '../ui.dart';
import 'request.dart';
import 'shared.dart';

void _newRequest(String category) => open(NewRequestScreen(category));

class CustomerHome extends StatelessWidget {
  const CustomerHome({super.key});

  Widget _tile(Category c) => Expanded(
        child: Pressy(
          onTap: () => _newRequest(c.id),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: C.surface, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 8, children: [
              IconTile(c.icon, tint: c.group == 'Home' ? C.skySoft : C.amberSoft),
              Text(c.name, style: T.strong),
              Text('From about ${money(c.basePrice)}', style: T.muted),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final e = Scope.of(context).engine;
    final current = e.requests.where((r) => r.mine && (r.status == Status.open || r.isActive || r.status == Status.completed));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Page(
        header: Container(
          decoration: const BoxDecoration(color: C.asphalt, borderRadius: BorderRadius.vertical(bottom: Radius.circular(26))),
          padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 16, 16, 24),
          child: Gap(children: [
            Text('Hello, ${e.userName}', style: T.body.copyWith(color: C.faint)),
            Text('What went wrong?', style: T.hero.copyWith(color: C.surface)),
            Pressy(
              label: 'Roadside emergency, request towing',
              onTap: () => _newRequest('towing'),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: C.amber, borderRadius: BorderRadius.circular(16)),
                child: const Row(spacing: 12, children: [
                  IconTile(Mdi.carEmergency, size: 52, tint: C.asphalt, color: C.amber),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('My car has broken down', style: T.heading),
                      Text('Get towing offers now', style: T.body),
                    ]),
                  ),
                  Icon(Mdi.arrowRight, size: 26, color: C.ink),
                ]),
              ),
            ),
          ]),
        ),
        children: [
          for (final r in current) Appear(key: ValueKey(r.id), child: RequestItem(r, Role.customer)),
          for (final group in ['Roadside', 'Home']) ...[
            Text(group == 'Roadside' ? 'On the road' : 'At home', style: T.heading),
            for (final pair in _pairs(categories.where((c) => c.group == group).toList()))
              IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [for (final c in pair) _tile(c)])),
          ],
          const Text('Around you', style: T.heading),
          const DemoMap(height: 170),
          const Text('In danger or hurt? Call your local emergency number first.', style: T.muted),
        ],
      ),
    );
  }

  static List<List<Category>> _pairs(List<Category> all) => [for (var i = 0; i < all.length; i += 2) all.sublist(i, i + 2 > all.length ? all.length : i + 2)];
}

class NewRequestScreen extends StatefulWidget {
  const NewRequestScreen(this.categoryId, {super.key});
  final String categoryId;
  @override
  State<NewRequestScreen> createState() => _NewRequestState();
}

class _NewRequestState extends State<NewRequestScreen> {
  late final Category _category = categoryById(widget.categoryId);
  late String _problem = _category.problems.first;
  late int _fare = _category.basePrice;
  bool? _cash;
  final _details = TextEditingController();
  final _area = TextEditingController();
  final _address = TextEditingController();
  bool _locating = false;
  String _locationError = '';

  @override
  void dispose() {
    _details.dispose();
    _area.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _locationError = '';
    });
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) throw 'denied';
      final p = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(timeLimit: Duration(seconds: 15)));
      if (!mounted) return;
      _address.text = '${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)}';
      if (_area.text.isEmpty) _area.text = 'My location';
    } catch (_) {
      _locationError = 'Could not read your location. Turn location on and allow access, or type the address.';
    }
    if (mounted) setState(() => _locating = false);
  }

  void _submit(bool cash) {
    final id = 'c${nowMs().toRadixString(36)}';
    Scope.of(context).run((e) => e.create(id, categoryId: _category.id, problem: _problem, details: _details.text.trim(), area: _area.text.trim(), address: _address.text.trim(), fare: _fare, cash: cash, now: nowMs()));
    Navigator.of(context).pushReplacement(route(RequestScreen(id), 'detail/$id'));
  }

  @override
  Widget build(BuildContext context) {
    final e = Scope.of(context).engine;
    final cash = _cash ?? e.cash;
    final ready = _area.text.trim().isNotEmpty && _address.text.trim().isNotEmpty;
    return Page(
      title: 'Request help',
      footer: Button('Ask for offers at ${money(_fare)}', onTap: ready ? () => _submit(cash) : null),
      children: [
        Row(spacing: 12, children: [IconTile(_category.icon, size: 56), Expanded(child: Text(_category.name, style: T.hero))]),
        Chips([for (final p in _category.problems) Choice(p, selected: _problem == p, onTap: () => setState(() => _problem = p))]),
        Field('Anything else to know?', controller: _details, hint: 'Car model, floor number, what you see', lines: 3),
        const Text('Where are you?', style: T.heading),
        const DemoMap(height: 110),
        if (e.places.isNotEmpty)
          Chips([
            for (final p in e.places)
              Choice(p.label, selected: _address.text == p.address, onTap: () => setState(() {
                    _area.text = p.area;
                    _address.text = p.address;
                  })),
          ]),
        Button(_locating ? 'Finding you…' : 'Use my current location', kind: Kind.secondary, icon: Mdi.crosshairsGps, onTap: _locating ? null : _locate),
        if (_locationError.isNotEmpty) Text(_locationError, style: T.muted.copyWith(color: C.stop)),
        Field('Area', controller: _area, hint: 'Neighbourhood or town', onChanged: (_) => setState(() {})),
        Field('Exact address (only the provider you accept sees it)', controller: _address, hint: 'Street and number', onChanged: (_) => setState(() {})),
        Box(children: [
          const Text('Your price', style: T.heading),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            SizedBox(width: 72, child: Button('−5', kind: Kind.secondary, onTap: _fare <= 5 ? null : () => setState(() => _fare -= 5))),
            Text(money(_fare), style: T.price.copyWith(fontSize: 56)),
            SizedBox(width: 72, child: Button('+5', kind: Kind.secondary, onTap: () => setState(() => _fare += 5))),
          ]),
          Text('Usual starting price is ${money(_category.basePrice)}. A higher price gets faster offers.', style: T.muted),
        ]),
        Chips([
          Choice('Cash', icon: Mdi.cash, selected: cash, onTap: () => setState(() => _cash = true)),
          Choice('Card (demo)', icon: Mdi.creditCardOutline, selected: !cash, onTap: () => setState(() => _cash = false)),
        ]),
      ],
    );
  }
}
