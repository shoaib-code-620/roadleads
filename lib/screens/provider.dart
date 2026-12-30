import 'package:material_ui/material_ui.dart' hide Page;

import '../data.dart';
import '../engine.dart';
import '../icons.dart';
import '../store.dart';
import '../ui.dart';
import 'more.dart';
import 'shared.dart';

class ProviderHome extends StatelessWidget {
  const ProviderHome({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Scope.of(context);
    final e = store.engine;
    final online = e.online;
    final mine = e.requests.where((r) => !r.mine && r.isMyJob && (r.isActive || r.status == Status.completed)).toList();
    final nearby = e.requests.where((r) => !r.mine && r.status == Status.open && e.serving.contains(r.categoryId)).toList();

    return Page(title: 'Jobs', children: [
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: C.asphalt, borderRadius: BorderRadius.circular(26)),
        child: Gap(children: [
          Center(
            child: online
                ? const Pulse(size: 150, color: C.amber, child: IconTile(Mdi.accessPoint, size: 72, tint: C.amber))
                : const IconTile(Mdi.powerSleep, size: 72, tint: C.asphaltSoft, color: C.faint),
          ),
          Text(online ? 'You are online' : 'You are offline', textAlign: TextAlign.center, style: T.hero.copyWith(color: C.surface)),
          Text(online ? 'New requests appear below.' : e.verified ? 'Go online to receive requests.' : 'Finish verification before going online.', textAlign: TextAlign.center, style: T.body.copyWith(color: C.faint)),
          e.verified
              ? Button(online ? 'Go offline' : 'Go online', kind: online ? Kind.secondary : Kind.primary, icon: Mdi.power, onTap: () => store.run((e) => e.setOnline(!online)))
              : Button('Finish verification', icon: Mdi.shieldCheckOutline, onTap: () => open(const DocumentsScreen())),
        ]),
      ),
      if (mine.isNotEmpty) const Text('Your current jobs', style: T.heading),
      for (final r in mine) RequestItem(r, Role.provider),
      const Text('Requests near you', style: T.heading),
      if (!online) const Empty(Mdi.powerSleep, 'Not receiving requests', 'Switch online when you are ready to work.'),
      if (online && nearby.isEmpty) const Empty(Mdi.radar, 'Looking for requests', 'New ones appear here. Offer more services to see more.'),
      if (online)
        for (final r in nearby)
          Appear(
            key: ValueKey(r.id),
            child: Box(onTap: () => openRequest(Role.provider, r.id), children: [
              Row(spacing: 12, children: [
                IconTile(categoryById(r.categoryId).icon),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(categoryById(r.categoryId).name, style: T.strong),
                    Text(r.problem, style: T.muted),
                  ]),
                ),
                Text(money(r.fare), style: T.price),
              ]),
              Chips([
                Tag(r.area, icon: Mdi.mapMarkerOutline),
                Tag(r.cash ? 'Cash' : 'Card', icon: r.cash ? Mdi.cash : Mdi.creditCardOutline),
                if (r.offers.isNotEmpty) const Tag('Offer sent', icon: Mdi.check, tint: C.goSoft, color: C.go),
              ]),
            ]),
          ),
      const Text('Services you offer', style: T.heading),
      Chips([for (final c in categories) Choice(c.name, selected: e.serving.contains(c.id), onTap: () => store.run((e) => e.toggleServing(c.id)))]),
    ]);
  }
}

class Earnings extends StatelessWidget {
  const Earnings({super.key});

  @override
  Widget build(BuildContext context) {
    final paid = Scope.of(context).engine.requests.where((r) => !r.mine && r.status == Status.paid && r.isMyJob).toList();
    final now = DateTime.now();
    final days = [for (var i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day - i)];
    int since(DateTime from) => paid.where((r) => r.statusAt >= from.millisecondsSinceEpoch).fold(0, (t, r) => t + (r.price ?? 0));
    final sums = [
      for (final d in days)
        paid.where((r) {
          final at = DateTime.fromMillisecondsSinceEpoch(r.statusAt);
          return at.year == d.year && at.month == d.month && at.day == d.day;
        }).fold(0, (t, r) => t + (r.price ?? 0)),
    ];
    final top = sums.fold(1, (m, s) => s > m ? s : m);
    final all = paid.fold(0, (t, r) => t + (r.price ?? 0));
    final fee = (all * feeRate * 100).round() / 100;
    final light = T.muted.copyWith(color: const Color(0xFFC9D1DB));

    return Page(title: 'Earnings', children: [
      Box(color: C.asphalt, children: [
        Text('Today', style: light),
        Text(money(since(days.last)), style: T.hero.copyWith(color: C.amber)),
        Text('Last 7 days: ${money(since(days.first))}', style: light),
        // One bar per day, today on the right.
        Row(crossAxisAlignment: CrossAxisAlignment.end, spacing: 8, children: [
          for (final (i, d) in days.indexed)
            Expanded(
              child: Semantics(
                label: '${'MTWTFSS'[d.weekday - 1]}: ${money(sums[i])}',
                child: Column(spacing: 4, children: [
                  Text(sums[i] == 0 ? '' : money(sums[i]), style: T.muted.copyWith(color: C.surface, fontSize: 11)),
                  Container(height: 4 + sums[i] / top * 76, decoration: BoxDecoration(color: sums[i] == 0 ? C.asphaltSoft : C.amber, borderRadius: BorderRadius.circular(4))),
                  Text('MTWTFSS'[d.weekday - 1], style: T.muted.copyWith(color: C.faint, fontSize: 11)),
                ]),
              ),
            ),
        ]),
      ]),
      Box(children: [
        const Text('All time', style: T.heading),
        Line('Jobs paid', '${paid.length}'),
        Line('Customers paid', money(all)),
        Line('Road Leads fee (10%)', money(fee)),
        Line('You keep', money(all - fee)),
        const Text('Demo figures. Payouts need a payment provider.', style: T.muted),
      ]),
      const Text('Paid jobs', style: T.heading),
      if (paid.isEmpty) const Empty(Mdi.cashClock, 'No earnings yet', 'Win a job from the Jobs tab to see it here.'),
      for (final r in paid) RequestItem(r, Role.provider),
    ]);
  }
}
