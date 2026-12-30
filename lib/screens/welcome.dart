import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter/services.dart';

import '../engine.dart';
import '../icons.dart';
import '../store.dart';
import '../ui.dart';

// Stand-in until a text message provider is connected.
const _demoCode = '123456';

class Welcome extends StatefulWidget {
  const Welcome({super.key});
  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  final _name = TextEditingController();
  String _step = 'phone';

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  void _go(String step) => setState(() => _step = step);

  Widget _role(IconData icon, String title, String hint, Role role) {
    final ready = _name.text.trim().isNotEmpty;
    return Opacity(
      opacity: ready ? 1 : 0.45,
      child: Item(icon: icon, title: title, subtitle: hint, onTap: ready ? () => Scope.of(context).run((e) => e.signIn(_name.text, _phone.text, role)) : null, right: const Icon(Mdi.arrowRight)),
    );
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Page(
          header: Container(
            clipBehavior: Clip.antiAlias,
            decoration: const BoxDecoration(color: C.asphalt, borderRadius: BorderRadius.vertical(bottom: Radius.circular(26))),
            padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 24),
            child: Gap(gap: 0, children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Gap(gap: 8, children: [
                  Row(spacing: 8, children: [const Icon(Mdi.mapMarker, color: C.amber), Text('Road Leads', style: T.heading.copyWith(color: C.surface))]),
                  Text('Stuck? Name your price.', style: T.hero.copyWith(color: C.surface, fontSize: 46, height: 1)),
                  Text('Road and home emergencies, fixed by people near you.', style: T.body.copyWith(color: C.faint)),
                ]),
              ),
              SizedBox(height: 150, child: CustomPaint(painter: _NightRoad())),
            ]),
          ),
          children: switch (_step) {
            'phone' => [
                Field('Mobile number', controller: _phone, hint: 'Your number', keyboard: TextInputType.phone, onChanged: (_) => setState(() {})),
                Button('Send code', onTap: _phone.text.replaceAll(RegExp(r'\D'), '').length < 7 ? null : () => _go('code')),
              ],
            'code' => [
                const Text('Enter the code', style: T.heading),
                TextField(
                  controller: _code,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  style: T.heading.copyWith(fontSize: 30, letterSpacing: 14),
                  decoration: const InputDecoration(counterText: '', hintText: '······'),
                ),
                const Text('Demo: no text is sent. Enter $_demoCode.', style: T.muted),
                Button('Verify', onTap: _code.text == _demoCode ? () => _go('name') : null),
                Button('Change number', kind: Kind.secondary, onTap: () => _go('phone')),
              ],
            _ => [
                Field('Your name', controller: _name, hint: 'Name', onChanged: (_) => setState(() {})),
                _role(Mdi.carEmergency, 'I need help', 'Post a request and compare offers', Role.customer),
                _role(Mdi.hammerWrench, 'I want to earn as a provider', 'Get requests near you', Role.provider),
              ],
          },
        ),
      );
}

/// An empty road at night running toward the horizon.
class _NightRoad extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate((size.width - 360) / 2, 0);
    void shape(Color c, List<double> p) {
      final path = Path()..moveTo(p[0], p[1]);
      for (var i = 2; i < p.length; i += 2) {
        path.lineTo(p[i], p[i + 1]);
      }
      canvas.drawPath(path..close(), Paint()..color = c);
    }

    final left = -(size.width - 360) / 2, right = 360 - left;
    shape(C.asphaltSoft, [left, 62, 60, 38, 120, 60, 190, 30, 260, 62, 310, 44, right, 62, right, 150, left, 150]);
    shape(const Color(0xFF1E252F), [left, 60, right, 60, right, 150, left, 150]);
    shape(const Color(0xFF2F3846), [163, 60, 197, 60, 330, 150, 30, 150]);
    shape(C.amber, [179, 66, 181, 66, 182, 76, 178, 76]);
    shape(C.amber, [177, 86, 183, 86, 184, 104, 176, 104]);
    shape(C.amber, [174, 118, 186, 118, 189, 150, 171, 150]);
  }

  @override
  bool shouldRepaint(_NightRoad old) => false;
}
