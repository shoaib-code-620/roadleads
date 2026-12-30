// Saved places, verification, and help.
import 'package:material_ui/material_ui.dart' hide Page;

import '../engine.dart';
import '../icons.dart';
import '../store.dart';
import '../ui.dart';

class PlacesScreen extends StatefulWidget {
  const PlacesScreen({super.key});
  @override
  State<PlacesScreen> createState() => _PlacesState();
}

class _PlacesState extends State<PlacesScreen> {
  final _label = TextEditingController();
  final _area = TextEditingController();
  final _address = TextEditingController();

  @override
  void dispose() {
    _label.dispose();
    _area.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = Scope.of(context);
    final ready = [_label, _area, _address].every((c) => c.text.trim().isNotEmpty);
    return Page(title: 'Saved places', children: [
      if (store.engine.places.isEmpty) const Empty(Mdi.mapMarkerPlusOutline, 'No saved places', 'Save home or work to book faster.'),
      for (final p in store.engine.places)
        Item(
          icon: Mdi.mapMarkerOutline,
          title: p.label,
          subtitle: '${p.address}, ${p.area}',
          right: IconButton(tooltip: 'Remove ${p.label}', icon: const Icon(Mdi.trashCanOutline), onPressed: () => store.run((e) => e.removePlace(p.label))),
        ),
      const Text('Add a place', style: T.heading),
      Field('Name', controller: _label, hint: 'Home, Work', onChanged: (_) => setState(() {})),
      Field('Area', controller: _area, onChanged: (_) => setState(() {})),
      Field('Address', controller: _address, onChanged: (_) => setState(() {})),
      Button('Save place', onTap: ready
          ? () {
              store.run((e) => e.savePlace(Place(_label.text.trim(), _area.text.trim(), _address.text.trim())));
              FocusScope.of(context).unfocus();
              setState(() {
                _label.clear();
                _area.clear();
                _address.clear();
              });
            }
          : null),
    ]);
  }
}

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final store = Scope.of(context);
    return Page(
      title: 'Verification',
      footer: Button('Done', onTap: store.engine.verified ? () => Navigator.of(context).pop() : null),
      children: [
        const Text('Demo: tap each check to mark it approved. No file is uploaded. A real version needs document upload and review by your team.', style: T.muted),
        for (final name in documents)
          Item(
            icon: Mdi.fileDocumentOutline,
            title: name,
            subtitle: store.engine.approved.contains(name) ? 'Approved (demo)' : 'Not submitted',
            onTap: () => store.run((e) => e.approve(name)),
            right: Icon(store.engine.approved.contains(name) ? Mdi.checkCircle : Mdi.circleOutline, color: store.engine.approved.contains(name) ? C.go : C.muted),
          ),
      ],
    );
  }
}

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});
  @override
  State<SupportScreen> createState() => _SupportState();
}

class _SupportState extends State<SupportScreen> {
  static const _questions = [
    ('How is the price decided?', 'The customer suggests a price. Providers accept it or ask for another, and the customer picks an offer.'),
    ('Can the price change?', 'Only if the provider asks after arriving and the customer approves it in the app.'),
    ('When is my address shared?', 'Only with the provider whose offer you accept.'),
    ('How do I cancel?', 'Open the request and tap Cancel. You can cancel until the provider arrives.'),
  ];
  String _open = '';

  @override
  Widget build(BuildContext context) => Page(title: 'Help and safety', children: [
        const Box(children: [
          Text('In danger?', style: T.heading),
          Text('Call your local emergency number. Road Leads does not send police or ambulance.', style: T.body),
          Text('Move away from traffic and switch on your hazard lights while you wait.', style: T.muted),
        ]),
        for (final (q, a) in _questions) Item(icon: Mdi.helpCircleOutline, title: q, subtitle: _open == q ? a : null, onTap: () => setState(() => _open = _open == q ? '' : q)),
        const Text('A support inbox will be added once you choose a support email or phone number.', style: T.muted),
      ]);
}
