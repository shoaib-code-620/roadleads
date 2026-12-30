// Kept as data so a server can supply this list later without an app update.
import 'package:flutter/widgets.dart';

import 'icons.dart';

class Category {
  const Category(this.id, this.name, this.group, this.basePrice, this.icon, this.problems);
  final String id;
  final String name;
  final String group;
  final int basePrice;
  final IconData icon;
  final List<String> problems;
}

String money(num n) => '\$${n == n.roundToDouble() ? n.toInt() : n.toStringAsFixed(2)}';

const categories = <Category>[
  Category('tyre', 'Tyre puncture', 'Roadside', 60, Mdi.carTireAlert, ['Flat tyre, have a spare', 'Flat tyre, no spare', 'Two or more flat']),
  Category('battery', 'Battery', 'Roadside', 55, Mdi.carBattery, ['Needs a jump start', 'Needs a new battery']),
  Category('towing', 'Towing', 'Roadside', 110, Mdi.towTruck, ['Car will not start', 'Accident damage', 'Stuck off road']),
  Category('fuel', 'Fuel delivery', 'Roadside', 35, Mdi.gasStation, ['Out of petrol', 'Out of diesel']),
  Category('lockout', 'Locked out', 'Roadside', 70, Mdi.carKey, ['Keys inside car', 'Keys lost', 'Locked out of home']),
  Category('plumbing', 'Plumbing', 'Home', 90, Mdi.pipeWrench, ['Leaking pipe', 'Blocked drain', 'No water']),
  Category('electric', 'Electrician', 'Home', 85, Mdi.lightningBolt, ['No power', 'Sparking socket', 'Tripping breaker']),
  Category('handyman', 'Handyman', 'Home', 65, Mdi.hammerWrench, ['Door or window', 'Furniture or fitting', 'Something else']),
];

Category categoryById(String id) => categories.firstWhere((c) => c.id == id, orElse: () => categories.first);
