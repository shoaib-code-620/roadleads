// Walks every screen at the size of a real phone; layout overflows and crashes fail the test.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Page;
import 'package:roadleads/engine.dart';
import 'package:roadleads/main.dart';
import 'package:roadleads/screens/customer.dart';
import 'package:roadleads/screens/more.dart';
import 'package:roadleads/screens/request.dart';
import 'package:roadleads/screens/shared.dart';
import 'package:roadleads/store.dart';
import 'package:roadleads/ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> fonts() async {
  for (final (family, files) in [
    ('Barlow', ['Barlow_500Medium', 'Barlow_600SemiBold', 'Barlow_700Bold']),
    ('BarlowCondensed', ['BarlowCondensed_700Bold', 'BarlowCondensed_800ExtraBold']),
    ('Mdi', ['MaterialCommunityIcons']),
  ]) {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(fonts);

  testWidgets('every screen builds and the main flows work', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3; // 360 wide, narrower than the test phone
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final store = await Store.load();
    await tester.pumpWidget(RoadLeads(store: store));

    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> tap(Finder f) async {
      await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).hitTestable().first);
      await tester.ensureVisible(f);
      await settle();
      await tester.tap(f);
      await settle();
    }

    Future<void> type(String label, String value) async {
      final field = find.descendant(of: find.widgetWithText(Field, label), matching: find.byType(TextField));
      await tester.scrollUntilVisible(field, 200, scrollable: find.byType(Scrollable).hitTestable().first);
      await tester.enterText(field, value);
      await settle();
    }

    Future<void> back() async {
      navigator.currentState!.pop();
      await settle();
    }

    // Sign in.
    await type('Mobile number', '03001234567');
    await tap(find.text('Send code'));
    await tester.enterText(find.byType(TextField), '123456');
    await settle();
    await tap(find.text('Verify'));
    await type('Your name', 'James');
    await tap(find.text('I need help'));
    expect(find.byType(CustomerHome), findsOneWidget);

    // Request, offers, accept, chat, finish, pay, rate.
    await tap(find.text('Tyre puncture'));
    await type('Area', 'Gulberg');
    await type('Exact address (only the provider you accept sees it)', '12 Main Street');
    await tap(find.text('Ask for offers at \$60'));
    final id = store.engine.requests.first.id;
    store.run((e) => e.tick(nowMs() + 15000));
    await settle();
    await tap(find.text('Accept \$60').first);
    await tap(find.text('Chat'));
    await tap(find.text('Where are you?'));
    await back();
    store.run((e) => e.proposePrice(id, 70, nowMs()));
    for (var i = 0; i < 2; i++) {
      store.run((e) => e.advance(id, nowMs()));
    }
    store.run((e) => e.proposePrice(id, 70, nowMs()));
    await settle();
    await tap(find.text('Approve new price'));
    store.run((e) => e.advance(id, nowMs()));
    await settle();
    await tap(find.text('I paid \$70 in cash'));
    await tap(find.bySemanticsLabel('5 stars'));
    await tap(find.text('Send rating'));
    await back();

    // Tabs, places, help, cancel.
    for (final tab in ['Activity', 'Inbox', 'Account']) {
      await tap(find.text(tab).last);
    }
    await tap(find.text('Saved places'));
    await type('Name', 'Home');
    await type('Area', 'Gulberg');
    await type('Address', '12 Main Street');
    await tap(find.text('Save place'));
    expect(store.engine.places, hasLength(1));
    await back();
    await tap(find.text('Help and safety'));
    await tap(find.text('How do I cancel?'));
    await back();
    await tap(find.text('Home').last);
    await tap(find.text('Plumbing'));
    await tap(find.text('Home').last);
    await tap(find.text('Ask for offers at \$90'));
    await tap(find.text('Cancel request'));
    await tap(find.text('Price too high'));
    await tap(find.text('Request again'));
    await back();

    // Provider side.
    await tap(find.text('Account').last);
    await tap(find.text('Switch to provider'));
    await tap(find.text('Finish verification'));
    for (final d in documents) {
      await tap(find.text(d));
    }
    await tap(find.text('Done'));
    expect(find.byType(DocumentsScreen), findsNothing);
    await tap(find.text('Go online'));
    store.run((e) => e.tick(nowMs() + 20000));
    await settle();
    final job = store.engine.requests.firstWhere((r) => !r.mine);
    openRequest(Role.provider, job.id);
    await settle();
    expect(find.byType(JobScreen), findsOneWidget);
    await tap(find.text('Accept at \$${job.fare}'));
    store.run((e) => e.tick(nowMs() + 30000));
    await settle();
    await tap(find.text('Start driving'));
    await tap(find.text('I have arrived'));
    await tap(find.text('Job done'));
    store.run((e) => e.tick(nowMs() + 40000));
    await settle();
    expect(job.status, Status.paid);
    await back();
    for (final tab in ['Earnings', 'Inbox', 'Account']) {
      await tap(find.text(tab).last);
    }
    await tap(find.text('Sign out and clear demo data'));
    expect(find.text('Send code'), findsOneWidget);

    await settle();
    await tester.pumpWidget(const SizedBox());
    store.dispose();
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  });
}
