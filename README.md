# Road Leads app

Emergency roadside and home services where the customer names a price and providers make offers.
Expo SDK 58, one app with a customer side and a provider side.

## Run

Needs Node 22.13 or newer.

    npm install
    npx expo start     # scan the QR code with Expo Go
    npm test           # rules for requests, offers, payment and expiry

## Layout

- `src/store/engine.ts`: all app rules, plus the simulated providers and customers
- `src/store/app.tsx`: saves state on the device
- `src/app/`: screens
- `src/components/`: design system

## What is real and what is a demo

Works on the device: sign-up steps, requests, offers, acceptance, price changes, chat, notifications inside the app,
history, receipts, ratings, saved places, earnings, data kept between launches, current location, share trip.

Simulated, to be connected:

| Demo now | Needed for real use |
|---|---|
| Other providers and customers are simulated; data stays on one phone | Backend and database (for example Supabase or Firebase) |
| Login code is always 123456 | SMS provider |
| Drawn map, no live positions | Google Maps key, background location |
| Notifications only inside the app | Push notifications (development build) |
| Card payment only marks the job paid | Payment provider and payouts |
| Verification checks approved by tapping | Document upload and staff review |
| No photos of the problem or finished job | Camera and file storage |
| No support inbox or admin panel | Support contact and admin web app |

Publishing needs Google Play and Apple developer accounts, a privacy policy, terms and an app icon.
The icon and splash art are a first design, drawn by `scripts/make_icons.py`.
