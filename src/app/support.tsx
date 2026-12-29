import { useState } from 'react';

import { Body, Card, Heading, ListItem, Muted, Screen } from '@/components/ui';

const QUESTIONS = [
  ['How is the price decided?', 'The customer suggests a price. Providers accept it or ask for another, and the customer picks an offer.'],
  ['Can the price change?', 'Only if the provider asks after arriving and the customer approves it in the app.'],
  ['When is my address shared?', 'Only with the provider whose offer you accept.'],
  ['How do I cancel?', 'Open the request and tap Cancel. You can cancel until the provider arrives.'],
];

export default function Support() {
  const [open, setOpen] = useState('');
  return (
    <Screen>
      <Card>
        <Heading>In danger?</Heading>
        <Body>Call your local emergency number. Road Leads does not send police or ambulance.</Body>
        <Muted>Move away from traffic and switch on your hazard lights while you wait.</Muted>
      </Card>
      {QUESTIONS.map(([question, answer]) => (
        <ListItem key={question} icon="help-circle-outline" title={question} subtitle={open === question ? answer : undefined} onPress={() => setOpen(open === question ? '' : question)} />
      ))}
      <Muted>A support inbox will be added once you choose a support email or phone number.</Muted>
    </Screen>
  );
}
