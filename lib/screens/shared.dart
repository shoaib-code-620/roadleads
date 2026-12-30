// Navigation and the screens that customers and providers both use.
import 'package:material_ui/material_ui.dart' hide Page;

import '../data.dart';
import '../engine.dart';
import '../icons.dart';
import '../store.dart';
import '../ui.dart';
import 'customer.dart';
import 'more.dart';
import 'provider.dart';
import 'request.dart';

final navigator = GlobalKey<NavigatorState>();

/// Remembers which screen is on top.
class ScreenTracker extends NavigatorObserver {
  final List<Route<dynamic>> _stack = [];
  String? get current => _stack.lastOrNull?.settings.name;
  @override
  void didPush(Route route, Route? previousRoute) => _stack.add(route);
  @override
  void didPop(Route route, Route? previousRoute) => _stack.remove(route);
  @override
  void didRemove(Route route, Route? previousRoute) => _stack.remove(route);
  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    _stack.remove(oldRoute);
    if (newRoute != null) _stack.add(newRoute);
  }
}

final screens = ScreenTracker();

MaterialPageRoute<void> route(Widget screen, [String? name]) => MaterialPageRoute(builder: (_) => screen, settings: RouteSettings(name: name));

void open(Widget screen, [String? name]) => navigator.currentState!.push(route(screen, name));

void openRequest(Role role, String id) => open(role == Role.customer ? RequestScreen(id) : JobScreen(id), 'detail/$id');

const statusLabel = {
  Status.open: 'Waiting for offers',
  Status.accepted: 'Booked',
  Status.onTheWay: 'On the way',
  Status.arrived: 'Arrived',
  Status.completed: 'Waiting for payment',
  Status.paid: 'Paid',
  Status.cancelled: 'Cancelled',
  Status.expired: 'Expired, no offer accepted',
};

String clock(int ms) {
  final t = DateTime.fromMillisecondsSinceEpoch(ms);
  final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$hour:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? 'AM' : 'PM'}';
}

String date(int ms) {
  final t = DateTime.fromMillisecondsSinceEpoch(ms);
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${t.day} ${months[t.month - 1]} ${t.year}';
}

class RequestItem extends StatelessWidget {
  const RequestItem(this.request, this.role, {super.key});
  final Request request;
  final Role role;
  @override
  Widget build(BuildContext context) {
    final category = categoryById(request.categoryId);
    return Item(
      icon: category.icon,
      title: '${category.name}, ${request.area}',
      subtitle: '${statusLabel[request.status]}, ${money(request.price ?? request.fare)}, ${date(request.createdAt)}',
      onTap: () => openRequest(role, request.id),
    );
  }
}

class Tabs extends StatefulWidget {
  const Tabs({super.key, required this.role});
  final Role role;
  @override
  State<Tabs> createState() => _TabsState();
}

class _TabsState extends State<Tabs> {
  int _tab = 0;

  void _select(int tab) {
    final store = Scope.of(context);
    // Leaving the inbox marks everything in it as read.
    if (_tab == 2 && tab != 2) store.run((e) => e.readNotices(widget.role));
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final role = widget.role;
    final customer = role == Role.customer;
    final unread = Scope.of(context).engine.notices.where((n) => n.role == role && !n.read).length;
    final pages = [
      customer ? const CustomerHome() : const ProviderHome(),
      customer ? History(role) : const Earnings(),
      Inbox(role),
      Account(role),
    ];
    final items = [
      customer ? (Mdi.homeVariantOutline, 'Home') : (Mdi.briefcaseOutline, 'Jobs'),
      customer ? (Mdi.history, 'Activity') : (Mdi.cash, 'Earnings'),
      (Mdi.bellOutline, 'Inbox'),
      (Mdi.accountOutline, 'Account'),
    ];
    return Scaffold(
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _select,
        destinations: [
          for (final (i, item) in items.indexed)
            NavigationDestination(
              icon: Badge(isLabelVisible: i == 2 && unread > 0, label: Text('$unread'), child: Icon(item.$1, color: _tab == i ? C.ink : C.muted)),
              label: item.$2,
            ),
        ],
      ),
    );
  }
}

class History extends StatefulWidget {
  const History(this.role, {super.key});
  final Role role;
  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final customer = widget.role == Role.customer;
    final mine = Scope.of(context).engine.requests.where((r) => customer ? r.mine : !r.mine && r.isMyJob);
    final shown = mine.where((r) => switch (_filter) {
          'Active' => r.status == Status.open || r.isActive || r.status == Status.completed,
          'Paid' => r.status == Status.paid,
          'Cancelled' => r.status == Status.cancelled,
          _ => true,
        });
    return Page(title: 'Activity', children: [
      Chips([for (final f in ['All', 'Active', 'Paid', 'Cancelled']) Choice(f, selected: _filter == f, onTap: () => setState(() => _filter = f))]),
      if (shown.isEmpty) Empty(Mdi.history, 'Nothing here yet', customer ? 'Your requests will appear here.' : 'Jobs you win will appear here.'),
      for (final r in shown) RequestItem(r, widget.role),
    ]);
  }
}

class Inbox extends StatelessWidget {
  const Inbox(this.role, {super.key});
  final Role role;
  @override
  Widget build(BuildContext context) {
    final store = Scope.of(context);
    final notices = store.engine.notices.where((n) => n.role == role).toList();
    return Page(title: 'Inbox', children: [
      if (notices.any((n) => !n.read)) Button('Mark all as read', kind: Kind.secondary, onTap: () => store.run((e) => e.readNotices(role))),
      if (notices.isEmpty) const Empty(Mdi.bellOutline, 'No notifications', 'Offers, messages and job updates appear here.'),
      for (final n in notices)
        Box(unread: !n.read, onTap: () => openRequest(role, n.requestId), children: [
          Text(n.text, style: T.body),
          Text(clock(n.at), style: T.muted),
        ]),
    ]);
  }
}

class Account extends StatelessWidget {
  const Account(this.role, {super.key});
  final Role role;
  @override
  Widget build(BuildContext context) {
    final store = Scope.of(context);
    final e = store.engine;
    final customer = role == Role.customer;
    return Page(title: 'Account', children: [
      Box(children: [
        Text(e.userName ?? '', style: T.heading),
        Text(e.userPhone ?? '', style: T.muted),
      ]),
      if (customer) ...[
        Item(icon: Mdi.mapMarkerOutline, title: 'Saved places', subtitle: '${e.places.length} saved', onTap: () => open(const PlacesScreen())),
        Box(children: [
          const Text('Pay with', style: T.heading),
          Chips([
            Choice('Cash', selected: e.cash, onTap: () => store.run((e) => e.setCash(true))),
            Choice('Card (demo)', selected: !e.cash, onTap: () => store.run((e) => e.setCash(false))),
          ]),
        ]),
      ] else
        Item(icon: Mdi.shieldCheckOutline, title: 'Verification', subtitle: '${e.approved.length} of 4 checks done', onTap: () => open(const DocumentsScreen())),
      Item(icon: Mdi.lifebuoy, title: 'Help and safety', onTap: () => open(const SupportScreen())),
      Item(icon: Mdi.swapHorizontal, title: customer ? 'Switch to provider' : 'Switch to customer', onTap: () => store.run((e) => e.setRole(customer ? Role.provider : Role.customer))),
      Button('Sign out and clear demo data', kind: Kind.danger, icon: Mdi.logout, onTap: store.signOut),
    ]);
  }
}
