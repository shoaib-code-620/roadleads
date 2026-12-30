// One request from the customer's side, the same job from the provider's side, and the chat between them.
import 'dart:async';

import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data.dart';
import '../engine.dart';
import '../icons.dart';
import '../road.dart';
import '../store.dart';
import '../ui.dart';
import 'customer.dart';
import 'more.dart';
import 'shared.dart';

const _reasons = ['Found other help', 'Taking too long', 'Price too high', 'Made a mistake'];
const _praise = ['On time', 'Fair price', 'Skilled', 'Polite', 'Clean work'];

Widget _title(Request r) {
  final category = categoryById(r.categoryId);
  return Row(spacing: 12, children: [
    IconTile(category.icon),
    Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(category.name, style: T.heading),
        Text(r.problem, style: T.muted),
      ]),
    ),
    Flexible(child: Tag(statusLabel[r.status]!, tint: r.status == Status.paid ? C.goSoft : C.amberSoft)),
  ]);
}

Widget _who(Offer o, int price) => Row(spacing: 12, children: [
      Avatar(o.providerName),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(o.providerName, style: T.strong),
          Row(spacing: 4, children: [const Icon(Mdi.star, size: 16, color: C.amber), Text('${o.rating} from ${o.jobs} jobs', style: T.muted)]),
        ]),
      ),
      Text(money(price), style: T.price),
    ]);

Widget _actions(List<Widget> buttons) => Row(spacing: 8, children: [for (final b in buttons) Expanded(child: b)]);

class RequestScreen extends StatefulWidget {
  const RequestScreen(this.id, {super.key});
  final String id;
  @override
  State<RequestScreen> createState() => _RequestState();
}

class _RequestState extends State<RequestScreen> {
  String _sort = 'Cheapest';
  bool _cancelling = false;
  int _stars = 0;
  final Set<String> _tags = {};
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = Scope.of(context);
    final r = store.engine.find(widget.id);
    if (r == null || !r.mine) return const Page(title: 'Your request', children: [Empty(Mdi.fileQuestionOutline, 'Request not found', 'It may have been cleared. Go back and start a new one.')]);
    final chosen = r.accepted;
    final offers = [...r.offers]..sort((a, b) => switch (_sort) { 'Fastest' => a.eta - b.eta, 'Top rated' => b.rating.compareTo(a.rating), _ => a.price - b.price });
    final fastest = offers.fold<int>(1 << 30, (m, o) => o.eta < m ? o.eta : m);
    final left = ((r.createdAt + expiryMs - nowMs()) / 1000).ceil().clamp(0, expiryMs ~/ 1000);
    final travel = switch (r.status) { Status.onTheWay => (nowMs() - r.statusAt) / 25000, Status.accepted => 0.0, _ => 1.0 };

    return Page(title: 'Your request', children: [
      _title(r),
      if (r.status == Status.open) ...[
        const DemoMap(height: 150, searching: true),
        Box(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Your price', style: T.muted), Text(money(r.fare), style: T.price)]),
            Button('Raise by ${money(5)}', icon: Mdi.arrowUp, kind: Kind.dark, onTap: () => store.run((e) => e.raiseFare(r.id, 5))),
          ]),
          LinearProgressIndicator(value: left / (expiryMs / 1000), minHeight: 6, color: C.amber, backgroundColor: C.line, borderRadius: BorderRadius.circular(3)),
          Text('Offers close in ${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}', style: T.muted),
        ]),
        if (offers.isEmpty)
          const Column(spacing: 8, children: [
            Pulse(color: C.amber, child: IconTile(Mdi.radar, size: 64)),
            Text('Contacting nearby providers', style: T.heading),
            Text('Offers usually arrive within a few seconds.', style: T.muted),
          ])
        else
          Chips([for (final s in ['Cheapest', 'Fastest', 'Top rated']) Choice(s, selected: _sort == s, onTap: () => setState(() => _sort = s))]),
        for (final o in offers)
          Appear(
            key: ValueKey(o.id),
            child: Box(children: [
              _who(o, o.price),
              Chips([
                Tag('${o.eta} min away', icon: Mdi.clockOutline),
                if (offers.length > 1 && o.eta == fastest) const Tag('Fastest', icon: Mdi.lightningBolt, tint: C.skySoft, color: C.sky),
                if (o.price <= r.fare) const Tag('Your price', icon: Mdi.check, tint: C.goSoft, color: C.go),
              ]),
              Button('Accept ${money(o.price)}', onTap: () {
                HapticFeedback.mediumImpact();
                store.run((e) => e.accept(r.id, o.id, nowMs()));
              }),
            ]),
          ),
      ],
      if (r.isActive || r.status == Status.completed) RoadProgress(r.status),
      if (r.isActive) DemoMap(progress: travel.toDouble()),
      if (r.proposedPrice != null)
        Box(color: C.amberSoft, children: [
          Text('New price: ${money(r.proposedPrice!)}', style: T.heading),
          Text('After checking the problem, your provider asks to change the price from ${money(r.price ?? 0)}.', style: T.body),
          Button('Approve new price', onTap: () => store.run((e) => e.answerPrice(r.id, true, nowMs()))),
          Button('Keep agreed price', kind: Kind.secondary, onTap: () => store.run((e) => e.answerPrice(r.id, false, nowMs()))),
        ]),
      if (chosen != null && r.status != Status.cancelled)
        Box(children: [
          _who(chosen, r.price ?? 0),
          if (r.isActive)
            _actions([
              Button('Chat', stacked: true, icon: Mdi.chatOutline, kind: Kind.secondary, onTap: () => open(ChatScreen(r.id), 'chat/${r.id}')),
              // The exact address is left out on purpose: the message can be sent to anyone.
              Button('Share', stacked: true, icon: Mdi.shareVariantOutline, kind: Kind.secondary, onTap: () => SharePlus.instance.share(ShareParams(text: 'I booked ${categoryById(r.categoryId).name.toLowerCase()} with ${chosen.providerName} through Road Leads, near ${r.area}.'))),
              Button('Safety', stacked: true, icon: Mdi.shieldAlertOutline, kind: Kind.secondary, onTap: () => open(const SupportScreen())),
            ]),
        ]),
      if (r.status == Status.completed)
        Button(r.cash ? 'I paid ${money(r.price ?? 0)} in cash' : 'Pay ${money(r.price ?? 0)} by card (demo)', onTap: () => store.run((e) => e.pay(r.id, nowMs()))),
      if (r.status == Status.paid) ...[
        if (r.stars == null)
          Column(spacing: 8, children: [
            TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: 1), duration: const Duration(milliseconds: 500), curve: Curves.elasticOut, builder: (_, t, child) => Transform.scale(scale: t, child: child), child: const IconTile(Mdi.checkBold, size: 84, tint: C.go, color: C.surface)),
            const Text('All done', style: T.hero),
          ]),
        Box(children: [
          const Text('Receipt', style: T.heading),
          Line('Service', categoryById(r.categoryId).name),
          Line('Problem', r.problem),
          Line('Provider', chosen?.providerName ?? ''),
          Line('Paid by', r.cash ? 'Cash' : 'Card (demo)'),
          Line('Date', '${date(r.statusAt)}, ${clock(r.statusAt)}'),
          Line('Total', money(r.price ?? 0)),
          if (r.stars != null) Text('You rated ${r.stars} ★ ${r.tags.join(', ')}', style: T.muted),
        ]),
        if (r.stars == null)
          Box(children: [
            const Text('How did it go?', style: T.heading),
            Row(mainAxisAlignment: MainAxisAlignment.center, spacing: 8, children: [
              for (var n = 1; n <= 5; n++) Pressy(label: '$n stars', onTap: () => setState(() => _stars = n), child: Icon(n <= _stars ? Mdi.star : Mdi.starOutline, size: 46, color: n <= _stars ? C.amber : C.faint)),
            ]),
            Chips([for (final t in _praise) Choice(t, selected: _tags.contains(t), onTap: () => setState(() => _tags.contains(t) ? _tags.remove(t) : _tags.add(t)))]),
            Button('Send rating', onTap: _stars == 0 ? null : () => store.run((e) => e.rate(r.id, _stars, _tags.toList()))),
          ]),
      ],
      if (r.status == Status.cancelled || r.status == Status.expired) ...[
        Empty(Mdi.closeCircleOutline, statusLabel[r.status]!, r.cancelReason ?? 'Try again with a higher price.'),
        Button('Request again', onTap: () => Navigator.of(context).pushReplacement(route(NewRequestScreen(r.categoryId)))),
      ],
      if (r.canCancel && !_cancelling) Button('Cancel request', kind: Kind.danger, onTap: () => setState(() => _cancelling = true)),
      if (r.canCancel && _cancelling)
        Box(children: [
          const Text('Why are you cancelling?', style: T.heading),
          for (final reason in _reasons) Button(reason, kind: Kind.secondary, onTap: () => store.run((e) => e.cancel(r.id, reason, nowMs()))),
          Button('Keep my request', onTap: () => setState(() => _cancelling = false)),
        ]),
    ]);
  }
}

class JobScreen extends StatefulWidget {
  const JobScreen(this.id, {super.key});
  final String id;
  @override
  State<JobScreen> createState() => _JobState();
}

class _JobState extends State<JobScreen> {
  final _price = TextEditingController();
  final _newPrice = TextEditingController();
  int _eta = 15;

  @override
  void dispose() {
    _price.dispose();
    _newPrice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = Scope.of(context);
    final r = store.engine.find(widget.id);
    if (r == null || r.mine) return const Page(title: 'Job', children: [Empty(Mdi.fileQuestionOutline, 'Job not found', 'It is no longer available.')]);
    final mine = r.isMyJob;
    final myOffer = r.offers.where((o) => o.providerId == me).firstOrNull;
    final next = switch (r.status) { Status.accepted => 'Start driving', Status.onTheWay => 'I have arrived', Status.arrived => 'Job done', _ => null };
    void offer(int amount) {
      FocusScope.of(context).unfocus();
      store.run((e) => e.sendOffer(r.id, amount, _eta, nowMs()));
    }

    final asked = int.tryParse(_price.text) ?? 0;
    final changed = int.tryParse(_newPrice.text) ?? 0;

    return Page(title: 'Job', children: [
      _title(r),
      if (mine && (r.isActive || r.status == Status.completed)) RoadProgress(r.status),
      DemoMap(height: 170, progress: mine && r.isActive ? switch (r.status) { Status.arrived => 1.0, Status.onTheWay => 0.6, _ => 0.0 } : null),
      Box(children: [
        if (r.details.isNotEmpty) Text(r.details, style: T.body),
        Row(spacing: 8, children: [const Icon(Mdi.mapMarkerOutline, color: C.ink), Expanded(child: Text(r.area, style: T.strong))]),
        mine && r.status != Status.cancelled ? Text('${r.customerName}, ${r.address}', style: T.body) : const Text('Name and exact address appear if your offer is accepted.', style: T.muted),
        Text(mine ? 'Agreed price' : 'Customer offers', style: T.muted),
        Text(money(r.price ?? r.fare), style: T.price.copyWith(fontSize: 46)),
        Text('Paid by ${r.cash ? 'cash' : 'card'}', style: T.muted),
      ]),
      if (r.status == Status.open && myOffer != null)
        Box(children: [
          Text('Offer sent: ${money(myOffer.price)}, ${myOffer.eta} min', style: T.heading),
          const Text('Waiting for the customer. A price far above theirs may not be accepted, so you can send a lower one.', style: T.muted),
        ]),
      if (r.status == Status.open)
        Box(children: [
          const Text('You can reach them in', style: T.muted),
          Chips([for (final m in [10, 15, 25, 40]) Choice('$m min', selected: _eta == m, onTap: () => setState(() => _eta = m))]),
          Button('Accept at ${money(r.fare)}', onTap: () => offer(r.fare)),
          Field('Or ask a different price', controller: _price, keyboard: TextInputType.number, hint: '${r.fare + 10}', onChanged: (_) => setState(() {})),
          Button('Send my price', kind: Kind.secondary, onTap: asked > 0 ? () => offer(asked) : null),
        ]),
      if (mine && r.isActive)
        _actions([
          Button('Chat', stacked: true, icon: Mdi.chatOutline, kind: Kind.secondary, onTap: () => open(ChatScreen(r.id), 'chat/${r.id}')),
          Button('Navigate', stacked: true, icon: Mdi.navigationVariantOutline, kind: Kind.secondary, onTap: () => launchUrl(Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': r.address}), mode: LaunchMode.externalApplication)),
          Button('Safety', stacked: true, icon: Mdi.shieldAlertOutline, kind: Kind.secondary, onTap: () => open(const SupportScreen())),
        ]),
      if (mine && r.status == Status.arrived)
        Box(children: [
          if (r.proposedPrice != null)
            Text('Waiting for the customer to answer your price of ${money(r.proposedPrice!)}.', style: T.body)
          else ...[
            Field('New price, if the job is different from the request', controller: _newPrice, keyboard: TextInputType.number, onChanged: (_) => setState(() {})),
            Button('Ask customer to approve', kind: Kind.secondary, onTap: changed > 0
                ? () {
                    FocusScope.of(context).unfocus();
                    store.run((e) => e.proposePrice(r.id, changed, nowMs()));
                    _newPrice.clear();
                  }
                : null),
          ],
        ]),
      if (mine && next != null) Button(next, onTap: r.status == Status.arrived && r.proposedPrice != null ? null : () => store.run((e) => e.advance(r.id, nowMs()))),
      if (mine && r.status == Status.completed) const Text('Waiting for the customer to pay.', style: T.body),
      if (mine && r.status == Status.paid) const Text('Paid. This job is in your earnings.', style: T.body),
      if (mine && (r.status == Status.accepted || r.status == Status.onTheWay)) Button('Cancel this job', kind: Kind.danger, onTap: () => store.run((e) => e.cancel(r.id, 'Cancelled by provider', nowMs()))),
    ]);
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen(this.id, {super.key});
  final String id;
  @override
  State<ChatScreen> createState() => _ChatState();
}

class _ChatState extends State<ChatScreen> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = Scope.of(context);
    final r = store.engine.find(widget.id);
    if (r == null) return const Page(title: 'Chat', children: [Empty(Mdi.chatRemoveOutline, 'Chat not found', 'Go back and open it from your job.')]);
    final side = r.mine ? Role.customer : Role.provider;
    final quick = r.mine ? ['Where are you?', 'I am waiting outside'] : ['I am on my way', 'I am outside'];
    void send(String message) {
      store.run((e) => e.message(r.id, side, message, nowMs()));
      setState(_text.clear);
    }

    return Page(
      title: 'Chat',
      footer: r.isActive
          ? Gap(children: [
              Chips([for (final q in quick) Choice(q, selected: false, onTap: () => send(q))]),
              Field('Message', controller: _text, action: TextInputAction.send, onSubmitted: send, onChanged: (_) => setState(() {})),
              Button('Send', onTap: _text.text.trim().isEmpty ? null : () => send(_text.text)),
            ])
          : const Text('This job is over, so the chat is closed.', style: T.muted),
      children: [
        if (r.messages.isEmpty) const Empty(Mdi.chatOutline, 'No messages yet', 'Say where to meet or what you see.'),
        for (final m in r.messages)
          Appear(
            key: ValueKey(m.id),
            child: Align(
              alignment: m.from == side ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: m.from == side ? C.asphalt : C.surface,
                  borderRadius: BorderRadius.only(topLeft: const Radius.circular(16), topRight: const Radius.circular(16), bottomRight: Radius.circular(m.from == side ? 4 : 16), bottomLeft: Radius.circular(m.from == side ? 16 : 4)),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(m.text, style: T.body.copyWith(color: m.from == side ? C.surface : C.ink)),
                  Text(clock(m.at), style: T.muted.copyWith(fontSize: 11, color: C.faint)),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}
