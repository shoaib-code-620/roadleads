// All app rules live here as pure functions: no React, no storage, no network.
// `tick` plays the part of other people (providers and customers) in the demo.
// A backend will replace `tick` and enforce the same rules on the server.
import { categoryById, money } from '../data/categories';

export type Role = 'customer' | 'provider';
export type Status =
  | 'open'
  | 'accepted'
  | 'on_the_way'
  | 'arrived'
  | 'completed'
  | 'paid'
  | 'cancelled'
  | 'expired';
export type Payment = 'cash' | 'card';

export type Offer = {
  id: string;
  providerId: string;
  providerName: string;
  rating: number;
  jobs: number;
  price: number;
  etaMinutes: number;
  at: number;
};

export type Message = { id: string; from: Role; text: string; at: number };

export type Request = {
  id: string;
  owner: 'me' | 'demo';
  categoryId: string;
  customerName: string;
  problem: string;
  details: string;
  area: string;
  address: string;
  payment: Payment;
  fare: number; // what the customer is offering to pay
  status: Status;
  offers: Offer[];
  acceptedOfferId?: string;
  price?: number;
  proposedPrice?: number;
  createdAt: number;
  statusAt: number;
  messages: Message[];
  stars?: number;
  tags?: string[];
  cancelReason?: string;
};

export type Notice = { id: string; role: Role; text: string; requestId: string; at: number; read: boolean };

export type State = {
  user?: { name: string; phone: string };
  role: Role;
  payment: Payment;
  places: { label: string; area: string; address: string }[];
  provider: { online: boolean; serving: string[]; documents: string[] };
  requests: Request[];
  notices: Notice[];
  seq: number;
};

export const ME = { id: 'me', rating: 4.8, jobs: 0 };
export const FEE_RATE = 0.1;
export const EXPIRY_MS = 10 * 60 * 1000;
export const DOCUMENTS = ['Photo ID', 'Proof of address', 'Trade or driving licence', 'Selfie'];

export const DEMO_PROVIDERS = [
  { id: 'p1', name: 'Ali Rescue', rating: 4.9, jobs: 812, factor: 1.1, etaMinutes: 9, after: 3000 },
  { id: 'p2', name: 'QuickFix Co.', rating: 4.6, jobs: 340, factor: 1.0, etaMinutes: 16, after: 6000 },
  { id: 'p3', name: 'Sam Services', rating: 4.3, jobs: 97, factor: 0.95, etaMinutes: 28, after: 10000 },
];

const DEMO_JOBS = [
  { categoryId: 'tyre', customerName: 'Maria', area: 'Riverside', address: '14 Mill Road', problem: 'Flat tyre, have a spare' },
  { categoryId: 'plumbing', customerName: 'Imran', area: 'Old Town', address: '7 Garden Street', problem: 'Leaking pipe' },
  { categoryId: 'battery', customerName: 'Chen', area: 'Station Quarter', address: 'Car park B, Station Road', problem: 'Needs a jump start' },
];

export const initialState: State = {
  role: 'customer',
  payment: 'cash',
  places: [],
  provider: { online: false, serving: ['tyre', 'battery', 'plumbing', 'handyman'], documents: [] },
  requests: [],
  notices: [],
  seq: 1,
};

export const isActive = (r: Request) => ['accepted', 'on_the_way', 'arrived'].includes(r.status);
export const acceptedOffer = (r: Request) => r.offers.find((o) => o.id === r.acceptedOfferId);
export const isMyJob = (r: Request) => acceptedOffer(r)?.providerId === ME.id;
export const verified = (s: State) => DOCUMENTS.every((d) => s.provider.documents.includes(d));

export type NewRequest = Pick<Request, 'categoryId' | 'problem' | 'details' | 'area' | 'address' | 'payment' | 'fare'>;

export type Action =
  | { type: 'signIn'; name: string; phone: string }
  | { type: 'signOut' }
  | { type: 'role'; role: Role }
  | { type: 'payment'; payment: Payment }
  | { type: 'savePlace'; place: State['places'][number] }
  | { type: 'removePlace'; label: string }
  | { type: 'online'; online: boolean }
  | { type: 'serving'; categoryId: string }
  | { type: 'document'; name: string }
  | { type: 'create'; id: string; input: NewRequest }
  | { type: 'raiseFare'; id: string; by: number }
  | { type: 'sendOffer'; id: string; price: number; etaMinutes: number }
  | { type: 'accept'; id: string; offerId: string }
  | { type: 'advance'; id: string }
  | { type: 'proposePrice'; id: string; price: number }
  | { type: 'answerPrice'; id: string; approve: boolean }
  | { type: 'pay'; id: string }
  | { type: 'rate'; id: string; stars: number; tags: string[] }
  | { type: 'cancel'; id: string; reason: string }
  | { type: 'message'; id: string; from: Role; text: string }
  | { type: 'readNotices'; role: Role }
  | { type: 'tick' };

const NEXT: Partial<Record<Status, Status>> = { accepted: 'on_the_way', on_the_way: 'arrived', arrived: 'completed' };

const patch = (s: State, id: string, change: (r: Request) => Request): State => ({
  ...s,
  requests: s.requests.map((r) => (r.id === id ? change(r) : r)),
});

function notify(s: State, role: Role, requestId: string, text: string, now: number): State {
  const notice = { id: `n${s.seq}`, role, requestId, text, at: now, read: false };
  return { ...s, seq: s.seq + 1, notices: [notice, ...s.notices].slice(0, 50) };
}

// Tell whichever side of the request is the real person using this phone.
function tell(s: State, r: Request, to: Role, text: string, now: number): State {
  const real = to === 'customer' ? r.owner === 'me' : r.owner === 'demo';
  return real ? notify(s, to, r.id, text, now) : s;
}

export function reduce(s: State, a: Action, now: number): State {
  const find = (id: string) => s.requests.find((r) => r.id === id);
  switch (a.type) {
    case 'signIn':
      return { ...s, user: { name: a.name.trim(), phone: a.phone.trim() } };
    case 'signOut':
      return initialState;
    case 'role':
      return { ...s, role: a.role };
    case 'payment':
      return { ...s, payment: a.payment };
    case 'savePlace':
      return { ...s, places: [...s.places.filter((p) => p.label !== a.place.label), a.place] };
    case 'removePlace':
      return { ...s, places: s.places.filter((p) => p.label !== a.label) };
    case 'online':
      return { ...s, provider: { ...s.provider, online: a.online && verified(s) } };
    case 'serving': {
      const on = s.provider.serving.includes(a.categoryId);
      const serving = on ? s.provider.serving.filter((c) => c !== a.categoryId) : [...s.provider.serving, a.categoryId];
      return { ...s, provider: { ...s.provider, serving } };
    }
    case 'document':
      if (s.provider.documents.includes(a.name)) return s;
      return { ...s, provider: { ...s.provider, documents: [...s.provider.documents, a.name] } };
    case 'create': {
      const request: Request = {
        ...a.input,
        id: a.id,
        owner: 'me',
        customerName: s.user?.name ?? '',
        status: 'open',
        offers: [],
        messages: [],
        createdAt: now,
        statusAt: now,
      };
      return { ...s, requests: [request, ...s.requests] };
    }
    case 'raiseFare':
      return patch(s, a.id, (r) => (r.status === 'open' ? { ...r, fare: r.fare + a.by } : r));
    case 'sendOffer': {
      const r = find(a.id);
      if (!r || r.status !== 'open' || r.owner !== 'demo' || !(a.price > 0) || !(a.etaMinutes > 0)) return s;
      const offer: Offer = { id: `${r.id}-me`, providerId: ME.id, providerName: s.user?.name ?? 'You', rating: ME.rating, jobs: ME.jobs, price: a.price, etaMinutes: a.etaMinutes, at: now };
      return patch(s, a.id, (x) => ({ ...x, offers: [...x.offers.filter((o) => o.providerId !== ME.id), offer] }));
    }
    case 'accept': {
      const r = find(a.id);
      const offer = r?.offers.find((o) => o.id === a.offerId);
      if (!r || !offer || r.status !== 'open') return s;
      const next = patch(s, r.id, (x) => ({ ...x, status: 'accepted', statusAt: now, acceptedOfferId: offer.id, price: offer.price }));
      return tell(next, r, 'provider', `${r.customerName} accepted your offer of ${money(offer.price)}`, now);
    }
    case 'advance': {
      const r = find(a.id);
      const status = r && NEXT[r.status];
      // A job cannot be completed while a new price is waiting for an answer.
      if (!r || !status || (status === 'completed' && r.proposedPrice !== undefined)) return s;
      const next = patch(s, r.id, (x) => ({ ...x, status, statusAt: now }));
      const text = { on_the_way: 'Your provider is on the way', arrived: 'Your provider has arrived', completed: 'Job done. Please pay and rate.' }[status as 'on_the_way' | 'arrived' | 'completed'];
      return tell(next, r, 'customer', text, now);
    }
    case 'proposePrice': {
      const r = find(a.id);
      if (!r || r.status !== 'arrived' || !(a.price > 0)) return s;
      const next = patch(s, r.id, (x) => ({ ...x, proposedPrice: a.price, statusAt: now }));
      return tell(next, r, 'customer', `Your provider asks to change the price to ${money(a.price)}`, now);
    }
    case 'answerPrice':
      return patch(s, a.id, (r) =>
        r.proposedPrice === undefined
          ? r
          : { ...r, price: a.approve ? r.proposedPrice : r.price, proposedPrice: undefined, statusAt: now },
      );
    case 'pay': {
      const r = find(a.id);
      if (!r || r.status !== 'completed') return s;
      const next = patch(s, r.id, (x) => ({ ...x, status: 'paid', statusAt: now }));
      return tell(next, r, 'provider', `${r.customerName} paid ${money(r.price ?? 0)}`, now);
    }
    case 'rate':
      return patch(s, a.id, (r) => (r.status === 'paid' ? { ...r, stars: a.stars, tags: a.tags } : r));
    case 'cancel': {
      const r = find(a.id);
      if (!r || !(r.status === 'open' || r.status === 'accepted' || r.status === 'on_the_way')) return s;
      return patch(s, r.id, (x) => ({ ...x, status: 'cancelled', statusAt: now, cancelReason: a.reason }));
    }
    case 'message': {
      const r = find(a.id);
      const text = a.text.trim();
      if (!r || !text || !isActive(r)) return s;
      const message = { id: `m${s.seq}`, from: a.from, text, at: now };
      const next = { ...patch(s, r.id, (x) => ({ ...x, messages: [...x.messages, message] })), seq: s.seq + 1 };
      return tell(next, r, a.from === 'customer' ? 'provider' : 'customer', `New message: ${text}`, now);
    }
    case 'readNotices':
      return { ...s, notices: s.notices.map((n) => (n.role === a.role ? { ...n, read: true } : n)) };
    case 'tick':
      return tick(s, now);
  }
}

// Returns the same object when nothing changes, so the app does not re-render every second.
function tick(start: State, now: number): State {
  let s = start;
  for (const r of start.requests) {
    const age = now - r.statusAt;
    if (r.status === 'open' && now - r.createdAt > EXPIRY_MS) {
      // Unanswered demo jobs are dropped so they do not pile up on the device.
      s = r.owner === 'demo'
        ? { ...s, requests: s.requests.filter((x) => x.id !== r.id), notices: s.notices.filter((n) => n.requestId !== r.id) }
        : patch(s, r.id, (x) => ({ ...x, status: 'expired', statusAt: now }));
      continue;
    }
    if (r.owner === 'me') {
      s = playProvider(s, r, age, now);
    } else {
      s = playCustomer(s, r, age, now);
    }
  }
  return seedDemoJobs(s, now);
}

function playProvider(s: State, r: Request, age: number, now: number): State {
  if (r.status === 'open') {
    for (const p of DEMO_PROVIDERS) {
      if (now - r.createdAt < p.after || r.offers.some((o) => o.providerId === p.id)) continue;
      // Providers price from the going rate, but take the customer's fare if it is high enough.
      const asking = Math.round(categoryById(r.categoryId).basePrice * p.factor);
      const offer: Offer = { id: `${r.id}-${p.id}`, providerId: p.id, providerName: p.name, rating: p.rating, jobs: p.jobs, price: Math.max(asking, r.fare), etaMinutes: p.etaMinutes, at: now };
      s = patch(s, r.id, (x) => ({ ...x, offers: [...x.offers, offer] }));
      s = notify(s, 'customer', r.id, `${p.name} offered ${money(offer.price)}`, now);
    }
    return s;
  }
  if (!isActive(r)) return s;
  const last = r.messages[r.messages.length - 1];
  if (last?.from === 'customer' && now - last.at > 2000) {
    return reduce(s, { type: 'message', id: r.id, from: 'provider', text: 'Got it, see you soon.' }, now);
  }
  const wait = { accepted: 5000, on_the_way: 25000, arrived: 20000 }[r.status as 'accepted' | 'on_the_way' | 'arrived'];
  return age > wait ? reduce(s, { type: 'advance', id: r.id }, now) : s;
}

function playCustomer(s: State, r: Request, age: number, now: number): State {
  const mine = r.offers.find((o) => o.providerId === ME.id);
  if (r.status === 'open' && mine && now - mine.at > 5000) {
    // The demo customer turns down offers far above their fare.
    return mine.price <= r.fare * 1.3 ? reduce(s, { type: 'accept', id: r.id, offerId: mine.id }, now) : s;
  }
  if (r.proposedPrice !== undefined && age > 4000) {
    return reduce(s, { type: 'answerPrice', id: r.id, approve: r.proposedPrice <= (r.price ?? 0) * 1.5 }, now);
  }
  if (r.status === 'completed' && age > 4000) return reduce(s, { type: 'pay', id: r.id }, now);
  const last = r.messages[r.messages.length - 1];
  if (isActive(r) && last?.from === 'provider' && now - last.at > 2000) {
    return reduce(s, { type: 'message', id: r.id, from: 'customer', text: 'Okay, thank you.' }, now);
  }
  return s;
}

function seedDemoJobs(s: State, now: number): State {
  if (!s.provider.online) return s;
  const waiting = s.requests.filter((r) => r.owner === 'demo' && r.status === 'open');
  if (waiting.some((r) => s.provider.serving.includes(r.categoryId))) return s;
  // Wait a little after the last demo job before sending another.
  if (s.requests.some((r) => r.owner === 'demo' && now - r.createdAt < 8000)) return s;
  const options = DEMO_JOBS.filter((j) => s.provider.serving.includes(j.categoryId));
  if (options.length === 0) return s;
  const job = options[s.seq % options.length];
  const request: Request = { ...job, id: `r${s.seq}`, owner: 'demo', details: '', payment: 'cash', fare: categoryById(job.categoryId).basePrice, status: 'open', offers: [], messages: [], createdAt: now, statusAt: now };
  return notify({ ...s, seq: s.seq + 1, requests: [request, ...s.requests] }, 'provider', request.id, `New ${categoryById(job.categoryId).name.toLowerCase()} request in ${job.area}`, now);
}
