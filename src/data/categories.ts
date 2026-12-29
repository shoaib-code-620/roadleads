// Kept as data so a server can supply this list later without an app update.
import type { MaterialCommunityIcons } from '@expo/vector-icons';
import type { ComponentProps } from 'react';

export type IconName = ComponentProps<typeof MaterialCommunityIcons>['name'];

export type Category = {
  id: string;
  name: string;
  group: 'Roadside' | 'Home';
  basePrice: number;
  icon: IconName;
  problems: string[];
};

export const CURRENCY = '$';
export const money = (n: number) => `${CURRENCY}${n}`;

export const CATEGORIES: Category[] = [
  { id: 'tyre', name: 'Tyre puncture', group: 'Roadside', basePrice: 60, icon: 'car-tire-alert', problems: ['Flat tyre, have a spare', 'Flat tyre, no spare', 'Two or more flat'] },
  { id: 'battery', name: 'Battery', group: 'Roadside', basePrice: 55, icon: 'car-battery', problems: ['Needs a jump start', 'Needs a new battery'] },
  { id: 'towing', name: 'Towing', group: 'Roadside', basePrice: 110, icon: 'tow-truck', problems: ['Car will not start', 'Accident damage', 'Stuck off road'] },
  { id: 'fuel', name: 'Fuel delivery', group: 'Roadside', basePrice: 35, icon: 'gas-station', problems: ['Out of petrol', 'Out of diesel'] },
  { id: 'lockout', name: 'Locked out', group: 'Roadside', basePrice: 70, icon: 'car-key', problems: ['Keys inside car', 'Keys lost', 'Locked out of home'] },
  { id: 'plumbing', name: 'Plumbing', group: 'Home', basePrice: 90, icon: 'pipe-wrench', problems: ['Leaking pipe', 'Blocked drain', 'No water'] },
  { id: 'electric', name: 'Electrician', group: 'Home', basePrice: 85, icon: 'lightning-bolt', problems: ['No power', 'Sparking socket', 'Tripping breaker'] },
  { id: 'handyman', name: 'Handyman', group: 'Home', basePrice: 65, icon: 'hammer-wrench', problems: ['Door or window', 'Furniture or fitting', 'Something else'] },
];

export const categoryById = (id: string) => CATEGORIES.find((c) => c.id === id) ?? CATEGORIES[0];
