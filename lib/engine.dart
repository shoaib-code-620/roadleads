// All app rules live here: no widgets, no storage, no network. Time is passed in.
// `tick` plays the part of other people (providers and customers) in the demo.
// A backend will replace `tick` and enforce the same rules on the server.
import 'data.dart';

enum Role { customer, provider }

enum Status { open, accepted, onTheWay, arrived, completed, paid, cancelled, expired }

const feeRate = 0.1;
const expiryMs = 10 * 60 * 1000;
const documents = ['Photo ID', 'Proof of address', 'Trade or driving licence', 'Selfie'];
const me = 'me';

const _demoProviders = [
  (id: 'p1', name: 'Ali Rescue', rating: 4.9, jobs: 812, factor: 1.1, eta: 9, after: 3000),
  (id: 'p2', name: 'QuickFix Co.', rating: 4.6, jobs: 340, factor: 1.0, eta: 16, after: 6000),
  (id: 'p3', name: 'Sam Services', rating: 4.3, jobs: 97, factor: 0.95, eta: 28, after: 10000),
];

const _demoJobs = [
  (category: 'tyre', customer: 'Maria', area: 'Riverside', address: '14 Mill Road', problem: 'Flat tyre, have a spare'),
  (category: 'plumbing', customer: 'Imran', area: 'Old Town', address: '7 Garden Street', problem: 'Leaking pipe'),
  (category: 'battery', customer: 'Chen', area: 'Station Quarter', address: 'Car park B, Station Road', problem: 'Needs a jump start'),
];

class Offer {
  Offer({required this.id, required this.providerId, required this.providerName, required this.rating, required this.jobs, required this.price, required this.eta, required this.at});
  final String id, providerId, providerName;
  final double rating;
  final int jobs, price, eta, at;

  Map<String, dynamic> toJson() => {'id': id, 'providerId': providerId, 'providerName': providerName, 'rating': rating, 'jobs': jobs, 'price': price, 'eta': eta, 'at': at};
  factory Offer.fromJson(Map<String, dynamic> j) => Offer(id: j['id'], providerId: j['providerId'], providerName: j['providerName'], rating: (j['rating'] as num).toDouble(), jobs: j['jobs'], price: j['price'], eta: j['eta'], at: j['at']);
}

class Message {
  Message(this.id, this.from, this.text, this.at);
  final String id, text;
  final Role from;
  final int at;

  Map<String, dynamic> toJson() => {'id': id, 'from': from.name, 'text': text, 'at': at};
  factory Message.fromJson(Map<String, dynamic> j) => Message(j['id'], Role.values.byName(j['from']), j['text'], j['at']);
}

class Request {
  Request({required this.id, required this.mine, required this.categoryId, required this.customerName, required this.problem, this.details = '', required this.area, required this.address, this.cash = true, required this.fare, required this.createdAt, this.status = Status.open, int? statusAt})
      : statusAt = statusAt ?? createdAt;

  final String id, categoryId, customerName, problem, details, area, address;
  final bool mine; // posted from this phone; otherwise a demo customer's job
  final bool cash;
  final int createdAt;
  int fare; // what the customer is offering to pay
  Status status;
  int statusAt;
  final List<Offer> offers = [];
  String? acceptedOfferId;
  int? price;
  int? proposedPrice;
  final List<Message> messages = [];
  int? stars;
  List<String> tags = [];
  String? cancelReason;

  bool get isActive => status == Status.accepted || status == Status.onTheWay || status == Status.arrived;
  bool get canCancel => status == Status.open || status == Status.accepted || status == Status.onTheWay;
  Offer? get accepted => offers.where((o) => o.id == acceptedOfferId).firstOrNull;
  bool get isMyJob => accepted?.providerId == me;

  Map<String, dynamic> toJson() => {
        'id': id, 'mine': mine, 'categoryId': categoryId, 'customerName': customerName, 'problem': problem, 'details': details, 'area': area, 'address': address, 'cash': cash, 'fare': fare,
        'createdAt': createdAt, 'status': status.name, 'statusAt': statusAt, 'offers': [for (final o in offers) o.toJson()], 'acceptedOfferId': acceptedOfferId, 'price': price,
        'proposedPrice': proposedPrice, 'messages': [for (final m in messages) m.toJson()], 'stars': stars, 'tags': tags, 'cancelReason': cancelReason,
      };

  factory Request.fromJson(Map<String, dynamic> j) => Request(id: j['id'], mine: j['mine'], categoryId: j['categoryId'], customerName: j['customerName'], problem: j['problem'], details: j['details'], area: j['area'], address: j['address'], cash: j['cash'], fare: j['fare'], createdAt: j['createdAt'], status: Status.values.byName(j['status']), statusAt: j['statusAt'])
    ..offers.addAll([for (final o in j['offers']) Offer.fromJson(o)])
    ..messages.addAll([for (final m in j['messages']) Message.fromJson(m)])
    ..acceptedOfferId = j['acceptedOfferId']
    ..price = j['price']
    ..proposedPrice = j['proposedPrice']
    ..stars = j['stars']
    ..tags = List<String>.from(j['tags'])
    ..cancelReason = j['cancelReason'];
}

class Notice {
  Notice(this.id, this.role, this.requestId, this.text, this.at, {this.read = false});
  final String id, requestId, text;
  final Role role;
  final int at;
  bool read;

  Map<String, dynamic> toJson() => {'id': id, 'role': role.name, 'requestId': requestId, 'text': text, 'at': at, 'read': read};
  factory Notice.fromJson(Map<String, dynamic> j) => Notice(j['id'], Role.values.byName(j['role']), j['requestId'], j['text'], j['at'], read: j['read']);
}

class Place {
  Place(this.label, this.area, this.address);
  final String label, area, address;

  Map<String, dynamic> toJson() => {'label': label, 'area': area, 'address': address};
  factory Place.fromJson(Map<String, dynamic> j) => Place(j['label'], j['area'], j['address']);
}

class Engine {
  String? userName;
  String? userPhone;
  Role role = Role.customer;
  bool cash = true;
  final List<Place> places = [];
  bool online = false;
  final Set<String> serving = {'tyre', 'battery', 'plumbing', 'handyman'};
  final Set<String> approved = {};
  final List<Request> requests = [];
  final List<Notice> notices = [];
  int _seq = 1;

  /// Goes up on every change, so the app only saves and redraws when something happened.
  int revision = 0;
  void _changed() => revision++;

  bool get signedIn => userName != null;
  bool get verified => approved.containsAll(documents);
  Request? find(String id) => requests.where((r) => r.id == id).firstOrNull;

  void signIn(String name, String phone, Role as) {
    userName = name.trim();
    userPhone = phone.trim();
    role = as;
    _changed();
  }

  void setRole(Role value) {
    role = value;
    _changed();
  }

  void setCash(bool value) {
    cash = value;
    _changed();
  }

  void savePlace(Place place) {
    places.removeWhere((p) => p.label == place.label);
    places.add(place);
    _changed();
  }

  void removePlace(String label) {
    places.removeWhere((p) => p.label == label);
    _changed();
  }

  void setOnline(bool value) {
    online = value && verified;
    _changed();
  }

  void toggleServing(String categoryId) {
    if (!serving.remove(categoryId)) serving.add(categoryId);
    _changed();
  }

  void approve(String document) {
    if (approved.add(document)) _changed();
  }

  void create(String id, {required String categoryId, required String problem, String details = '', required String area, required String address, required int fare, bool cash = true, required int now}) {
    requests.insert(0, Request(id: id, mine: true, categoryId: categoryId, customerName: userName ?? '', problem: problem, details: details, area: area, address: address, cash: cash, fare: fare, createdAt: now));
    _changed();
  }

  void raiseFare(String id, int by) {
    final r = find(id);
    if (r == null || r.status != Status.open) return;
    r.fare += by;
    _changed();
  }

  void sendOffer(String id, int price, int eta, int now) {
    final r = find(id);
    if (r == null || r.status != Status.open || r.mine || price <= 0 || eta <= 0) return;
    r.offers.removeWhere((o) => o.providerId == me);
    r.offers.add(Offer(id: '$id-me', providerId: me, providerName: userName ?? 'You', rating: 4.8, jobs: 0, price: price, eta: eta, at: now));
    _changed();
  }

  void _notify(Role to, String requestId, String text, int now) {
    notices.insert(0, Notice('n${_seq++}', to, requestId, text, now));
    if (notices.length > 50) notices.removeLast();
  }

  // Tell whichever side of the request is the real person using this phone.
  void _tell(Request r, Role to, String text, int now) {
    if (to == Role.customer ? r.mine : !r.mine) _notify(to, r.id, text, now);
  }

  void accept(String id, String offerId, int now) {
    final r = find(id);
    final offer = r?.offers.where((o) => o.id == offerId).firstOrNull;
    if (r == null || offer == null || r.status != Status.open) return;
    r
      ..status = Status.accepted
      ..statusAt = now
      ..acceptedOfferId = offer.id
      ..price = offer.price;
    _tell(r, Role.provider, '${r.customerName} accepted your offer of ${money(offer.price)}', now);
    _changed();
  }

  void advance(String id, int now) {
    final r = find(id);
    if (r == null || !r.isActive) return;
    final next = switch (r.status) { Status.accepted => Status.onTheWay, Status.onTheWay => Status.arrived, _ => Status.completed };
    // A job cannot be completed while a new price is waiting for an answer.
    if (next == Status.completed && r.proposedPrice != null) return;
    r
      ..status = next
      ..statusAt = now;
    _tell(r, Role.customer, switch (next) { Status.onTheWay => 'Your provider is on the way', Status.arrived => 'Your provider has arrived', _ => 'Job done. Please pay and rate.' }, now);
    _changed();
  }

  void proposePrice(String id, int price, int now) {
    final r = find(id);
    if (r == null || r.status != Status.arrived || price <= 0) return;
    r
      ..proposedPrice = price
      ..statusAt = now;
    _tell(r, Role.customer, 'Your provider asks to change the price to ${money(price)}', now);
    _changed();
  }

  void answerPrice(String id, bool approve, int now) {
    final r = find(id);
    if (r == null || r.proposedPrice == null) return;
    if (approve) r.price = r.proposedPrice;
    r
      ..proposedPrice = null
      ..statusAt = now;
    _changed();
  }

  void pay(String id, int now) {
    final r = find(id);
    if (r == null || r.status != Status.completed) return;
    r
      ..status = Status.paid
      ..statusAt = now;
    _tell(r, Role.provider, '${r.customerName} paid ${money(r.price ?? 0)}', now);
    _changed();
  }

  void rate(String id, int stars, List<String> tags) {
    final r = find(id);
    if (r == null || r.status != Status.paid) return;
    r
      ..stars = stars
      ..tags = tags;
    _changed();
  }

  void cancel(String id, String reason, int now) {
    final r = find(id);
    if (r == null || !r.canCancel) return;
    r
      ..status = Status.cancelled
      ..statusAt = now
      ..cancelReason = reason;
    _changed();
  }

  void message(String id, Role from, String text, int now) {
    final r = find(id);
    final body = text.trim();
    if (r == null || body.isEmpty || !r.isActive) return;
    r.messages.add(Message('m${_seq++}', from, body, now));
    _tell(r, from == Role.customer ? Role.provider : Role.customer, 'New message: $body', now);
    _changed();
  }

  void readNotices(Role of) {
    var any = false;
    for (final n in notices.where((n) => n.role == of && !n.read)) {
      n.read = any = true;
    }
    if (any) _changed();
  }

  void tick(int now) {
    for (final r in List.of(requests)) {
      if (r.status == Status.open && now - r.createdAt > expiryMs) {
        if (r.mine) {
          r
            ..status = Status.expired
            ..statusAt = now;
        } else {
          // Unanswered demo jobs are dropped so they do not pile up on the device.
          requests.remove(r);
          notices.removeWhere((n) => n.requestId == r.id);
        }
        _changed();
      } else if (r.mine) {
        _playProvider(r, now);
      } else {
        _playCustomer(r, now);
      }
    }
    _seedDemoJobs(now);
  }

  void _playProvider(Request r, int now) {
    if (r.status == Status.open) {
      for (final p in _demoProviders) {
        if (now - r.createdAt < p.after || r.offers.any((o) => o.providerId == p.id)) continue;
        // Providers price from the going rate, but take the customer's fare if it is high enough.
        final asking = (categoryById(r.categoryId).basePrice * p.factor).round();
        final price = asking > r.fare ? asking : r.fare;
        r.offers.add(Offer(id: '${r.id}-${p.id}', providerId: p.id, providerName: p.name, rating: p.rating, jobs: p.jobs, price: price, eta: p.eta, at: now));
        _notify(Role.customer, r.id, '${p.name} offered ${money(price)}', now);
        _changed();
      }
      return;
    }
    if (!r.isActive) return;
    final last = r.messages.lastOrNull;
    if (last?.from == Role.customer && now - last!.at > 2000) {
      message(r.id, Role.provider, 'Got it, see you soon.', now);
      return;
    }
    final wait = switch (r.status) { Status.accepted => 5000, Status.onTheWay => 25000, _ => 20000 };
    if (now - r.statusAt > wait) advance(r.id, now);
  }

  void _playCustomer(Request r, int now) {
    final age = now - r.statusAt;
    final mine = r.offers.where((o) => o.providerId == me).firstOrNull;
    if (r.status == Status.open && mine != null && now - mine.at > 5000) {
      // The demo customer turns down offers far above their fare.
      if (mine.price <= r.fare * 1.3) accept(r.id, mine.id, now);
      return;
    }
    if (r.proposedPrice != null && age > 4000) {
      answerPrice(r.id, r.proposedPrice! <= (r.price ?? 0) * 1.5, now);
      return;
    }
    if (r.status == Status.completed && age > 4000) {
      pay(r.id, now);
      return;
    }
    final last = r.messages.lastOrNull;
    if (r.isActive && last?.from == Role.provider && now - last!.at > 2000) {
      message(r.id, Role.customer, 'Okay, thank you.', now);
    }
  }

  void _seedDemoJobs(int now) {
    if (!online) return;
    if (requests.any((r) => !r.mine && r.status == Status.open && serving.contains(r.categoryId))) return;
    // Wait a little after the last demo job before sending another.
    if (requests.any((r) => !r.mine && now - r.createdAt < 8000)) return;
    final options = _demoJobs.where((j) => serving.contains(j.category)).toList();
    if (options.isEmpty) return;
    final job = options[_seq % options.length];
    final category = categoryById(job.category);
    final id = 'r${_seq++}';
    requests.insert(0, Request(id: id, mine: false, categoryId: job.category, customerName: job.customer, problem: job.problem, area: job.area, address: job.address, fare: category.basePrice, createdAt: now));
    _notify(Role.provider, id, 'New ${category.name.toLowerCase()} request in ${job.area}', now);
    _changed();
  }

  Map<String, dynamic> toJson() => {
        'userName': userName, 'userPhone': userPhone, 'role': role.name, 'cash': cash, 'places': [for (final p in places) p.toJson()], 'online': online,
        'serving': serving.toList(), 'approved': approved.toList(), 'requests': [for (final r in requests) r.toJson()], 'notices': [for (final n in notices) n.toJson()], 'seq': _seq,
      };

  static Engine fromJson(Map<String, dynamic> j) => Engine()
    ..userName = j['userName']
    ..userPhone = j['userPhone']
    ..role = Role.values.byName(j['role'])
    ..cash = j['cash']
    ..places.addAll([for (final p in j['places']) Place.fromJson(p)])
    ..online = j['online']
    ..serving.clear()
    ..serving.addAll(List<String>.from(j['serving']))
    ..approved.addAll(List<String>.from(j['approved']))
    ..requests.addAll([for (final r in j['requests']) Request.fromJson(r)])
    ..notices.addAll([for (final n in j['notices']) Notice.fromJson(n)])
    .._seq = j['seq'];
}
