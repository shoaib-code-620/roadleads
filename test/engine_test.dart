import 'package:flutter_test/flutter_test.dart';
import 'package:roadleads/engine.dart';

Engine signedIn() => Engine()..signIn('Test', '0000000', Role.customer);

Engine created() => signedIn()..create('c1', categoryId: 'tyre', problem: 'Flat', area: 'A', address: 'B', fare: 60, now: 0);

void run(Engine e, int from, int seconds) {
  for (var i = 1; i <= seconds; i++) {
    e.tick(from + i * 1000);
  }
}

void main() {
  test('a customer request gets offers, is accepted, completed, paid and rated', () {
    final e = created();
    run(e, 0, 12);
    final r = e.find('c1')!;
    expect(r.offers.length, 3);
    expect(r.offers.every((o) => o.price >= 60), isTrue);
    e.accept('c1', r.offers.first.id, 12000);
    run(e, 12000, 60);
    expect(r.status, Status.completed);
    e.pay('c1', 80000);
    e.rate('c1', 5, []);
    expect(r.status, Status.paid);
    expect(r.stars, 5);
  });

  test('rules: no early pay, no second accept, no cancel after arrival', () {
    final e = created();
    run(e, 0, 12);
    final r = e.find('c1')!;
    e.pay('c1', 1);
    expect(r.status, Status.open);
    final a = r.offers[0], b = r.offers[1];
    e.accept('c1', a.id, 1);
    e.accept('c1', b.id, 2);
    expect(r.accepted!.id, a.id);
    e.advance('c1', 3);
    e.advance('c1', 4);
    e.cancel('c1', 'x', 5);
    expect(r.status, Status.arrived);
    e.proposePrice('c1', 99, 6);
    e.advance('c1', 7);
    expect(r.status, Status.arrived);
    e.answerPrice('c1', false, 8);
    expect(r.price, a.price);
  });

  test('an unanswered request expires', () {
    final e = created()..tick(expiryMs + 1);
    expect(e.find('c1')!.status, Status.expired);
  });

  test('a provider must be verified, then can win and finish a job', () {
    final e = signedIn()..setOnline(true);
    expect(e.online, isFalse);
    documents.forEach(e.approve);
    e.setOnline(true);
    run(e, 100000, 1);
    final job = e.requests.first;
    e.sendOffer(job.id, job.fare, 10, 102000);
    run(e, 102000, 7);
    expect(job.status, Status.accepted);
    for (var i = 0; i < 3; i++) {
      e.advance(job.id, 120000);
    }
    run(e, 120000, 6);
    expect(job.status, Status.paid);
  });

  test('saved state loads back the same', () {
    final e = created();
    run(e, 0, 12);
    e.accept('c1', e.find('c1')!.offers.first.id, 12000);
    final copy = Engine.fromJson(e.toJson());
    expect(copy.toJson(), e.toJson());
  });
}
