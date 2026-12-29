// Run with: npm test
import assert from 'node:assert/strict';
import { test } from 'node:test';

import { acceptedOffer, DOCUMENTS, EXPIRY_MS, initialState, reduce, State } from '../src/store/engine';

const input = { categoryId: 'tyre', problem: 'Flat', details: '', area: 'A', address: 'B', payment: 'cash' as const, fare: 60 };

function run(state: State, from: number, seconds: number) {
  for (let i = 1; i <= seconds; i++) state = reduce(state, { type: 'tick' }, from + i * 1000);
  return state;
}

const signedIn = reduce(initialState, { type: 'signIn', name: 'Test', phone: '0000000' }, 0);
const created = reduce(signedIn, { type: 'create', id: 'c1', input }, 0);
const mine = (s: State) => s.requests.find((r) => r.id === 'c1')!;

test('a customer request gets offers, is accepted, completed, paid and rated', () => {
  let s = run(created, 0, 12);
  assert.equal(mine(s).offers.length, 3);
  assert.ok(mine(s).offers.every((o) => o.price >= input.fare));
  s = reduce(s, { type: 'accept', id: 'c1', offerId: mine(s).offers[0].id }, 12_000);
  s = run(s, 12_000, 60);
  assert.equal(mine(s).status, 'completed');
  s = reduce(s, { type: 'pay', id: 'c1' }, 80_000);
  s = reduce(s, { type: 'rate', id: 'c1', stars: 5, tags: [] }, 81_000);
  assert.equal(mine(s).status, 'paid');
  assert.equal(mine(s).stars, 5);
});

test('rules: no early pay, no second accept, no cancel after arrival', () => {
  let s = run(created, 0, 12);
  assert.equal(mine(reduce(s, { type: 'pay', id: 'c1' }, 1)).status, 'open');
  const [a, b] = mine(s).offers;
  s = reduce(s, { type: 'accept', id: 'c1', offerId: a.id }, 1);
  s = reduce(s, { type: 'accept', id: 'c1', offerId: b.id }, 2);
  assert.equal(acceptedOffer(mine(s))!.id, a.id);
  s = reduce(reduce(s, { type: 'advance', id: 'c1' }, 3), { type: 'advance', id: 'c1' }, 4);
  assert.equal(mine(reduce(s, { type: 'cancel', id: 'c1', reason: 'x' }, 5)).status, 'arrived');
  s = reduce(s, { type: 'proposePrice', id: 'c1', price: 99 }, 6);
  assert.equal(mine(reduce(s, { type: 'advance', id: 'c1' }, 7)).status, 'arrived');
  assert.equal(mine(reduce(s, { type: 'answerPrice', id: 'c1', approve: false }, 8)).price, a.price);
});

test('an unanswered request expires', () => {
  const s = reduce(created, { type: 'tick' }, EXPIRY_MS + 1);
  assert.equal(mine(s).status, 'expired');
});

test('a provider must be verified, then can win and finish a job', () => {
  assert.equal(reduce(signedIn, { type: 'online', online: true }, 0).provider.online, false);
  let s = signedIn;
  for (const name of DOCUMENTS) s = reduce(s, { type: 'document', name }, 0);
  s = run(reduce(s, { type: 'online', online: true }, 0), 100_000, 1);
  const job = () => s.requests.find((r) => r.owner === 'demo' && r.id === first)!;
  const first = s.requests[0].id;
  s = reduce(s, { type: 'sendOffer', id: first, price: job().fare, etaMinutes: 10 }, 102_000);
  s = run(s, 102_000, 7);
  assert.equal(job().status, 'accepted');
  for (let i = 0; i < 3; i++) s = reduce(s, { type: 'advance', id: first }, 120_000);
  s = run(s, 120_000, 6);
  assert.equal(job().status, 'paid');
});
