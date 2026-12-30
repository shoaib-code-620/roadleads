# Road Leads

Road and home emergencies, inDrive style: the customer names a price, providers send offers, the customer picks one.

This is a front-end demo built with Flutter. There is no backend: other providers and customers are simulated on the phone, the map is drawn, and card payment, verification and the sign-in code (123456) are stand-ins.

- `flutter test` runs the rule tests and a walk through every screen.
- `flutter build apk` builds for Android.
- The "Build iOS IPA" workflow makes an unsigned IPA. It must be signed with an Apple ID before an iPhone will install it.

A real launch still needs a server and database, SMS sign-in, live maps, push notifications, a payment provider, and document upload with review.
