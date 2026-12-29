import { router, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';
import { Linking, View } from 'react-native';

import { DemoMap, RoadProgress } from '@/components/road';
import { STATUS_LABEL } from '@/components/shared';
import { colors, space } from '@/components/theme';
import { Body, Button, Card, Chip, Empty, Field, Heading, Icon, IconTile, Muted, Price, Row, Screen, Strong, Tag } from '@/components/ui';
import { categoryById, money } from '@/data/categories';
import { useApp } from '@/store/app';
import { isActive, isMyJob, ME } from '@/store/engine';

const NEXT_LABEL = { accepted: 'Start driving', on_the_way: 'I have arrived', arrived: 'Job done' };
const ETAS = [10, 15, 25, 40];

export default function Job() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { state, dispatch } = useApp();
  const request = state.requests.find((r) => r.id === id && r.owner === 'demo');
  const [price, setPrice] = useState('');
  const [eta, setEta] = useState(ETAS[1]);
  const [newPrice, setNewPrice] = useState('');

  if (!request) return <Screen><Empty icon="file-question-outline" title="Job not found" hint="It is no longer available." /></Screen>;

  const mine = isMyJob(request);
  const myOffer = request.offers.find((o) => o.providerId === ME.id);
  const next = NEXT_LABEL[request.status as keyof typeof NEXT_LABEL];
  const offer = (amount: number) => dispatch({ type: 'sendOffer', id, price: amount, etaMinutes: eta });

  return (
    <Screen>
      <Row>
        <IconTile name={categoryById(request.categoryId).icon} />
        <View style={{ flex: 1 }}>
          <Heading>{categoryById(request.categoryId).name}</Heading>
          <Muted>{request.problem}</Muted>
        </View>
        <Tag label={STATUS_LABEL[request.status]} tint={colors.amberSoft} />
      </Row>
      {mine && (isActive(request) || request.status === 'completed') && <RoadProgress status={request.status} />}
      <DemoMap height={170} progress={mine && isActive(request) ? (request.status === 'arrived' ? 1 : request.status === 'on_the_way' ? 0.6 : 0) : undefined} />
      <Card>
        {request.details ? <Body>{request.details}</Body> : null}
        <Row style={{ gap: space.s }}>
          <Icon name="map-marker-outline" />
          <Strong>{request.area}</Strong>
        </Row>
        {mine && request.status !== 'cancelled' ? (
          <Body>{request.customerName}, {request.address}</Body>
        ) : (
          <Muted>Name and exact address appear if your offer is accepted.</Muted>
        )}
        <Muted>{mine ? 'Agreed price' : 'Customer offers'}</Muted>
        <Price style={{ fontSize: 46, lineHeight: 50 }}>{money(request.price ?? request.fare)}</Price>
        <Muted>Paid by {request.payment}</Muted>
      </Card>

      {request.status === 'open' && myOffer && (
        <Card>
          <Heading>Offer sent: {money(myOffer.price)}, {myOffer.etaMinutes} min</Heading>
          <Muted>Waiting for the customer. A price far above theirs may not be accepted, so you can send a lower one.</Muted>
        </Card>
      )}

      {request.status === 'open' && (
        <Card>
          <Muted>You can reach them in</Muted>
          <Row style={{ flexWrap: 'wrap', gap: space.s }}>
            {ETAS.map((m) => (
              <Chip key={m} label={`${m} min`} selected={eta === m} onPress={() => setEta(m)} />
            ))}
          </Row>
          <Button label={`Accept at ${money(request.fare)}`} onPress={() => offer(request.fare)} />
          <Field label="Or ask a different price" value={price} onChangeText={setPrice} keyboardType="number-pad" placeholder={String(request.fare + 10)} />
          <Button label="Send my price" kind="secondary" disabled={!(Number(price) > 0)} onPress={() => offer(Number(price))} />
        </Card>
      )}

      {mine && isActive(request) && (
        <Row>
          <Button style={{ flex: 1 }} label="Chat" icon="chat-outline" kind="secondary" onPress={() => router.push({ pathname: '/chat/[id]', params: { id } })} />
          <Button style={{ flex: 1 }} label="Navigate" icon="navigation-variant-outline" kind="secondary" onPress={() => { Linking.openURL(`https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(request.address)}`).catch(() => {}); }} />
          <Button style={{ flex: 1 }} label="Safety" icon="shield-alert-outline" kind="secondary" onPress={() => router.push('/support')} />
        </Row>
      )}

      {mine && request.status === 'arrived' && (
        <Card>
          {request.proposedPrice !== undefined ? (
            <Body>Waiting for the customer to answer your price of {money(request.proposedPrice)}.</Body>
          ) : (
            <>
              <Field label="New price, if the job is different from the request" value={newPrice} onChangeText={setNewPrice} keyboardType="number-pad" />
              <Button label="Ask customer to approve" kind="secondary" disabled={!(Number(newPrice) > 0)} onPress={() => { dispatch({ type: 'proposePrice', id, price: Number(newPrice) }); setNewPrice(''); }} />
            </>
          )}
        </Card>
      )}

      {mine && next && (
        <Button label={next} disabled={request.status === 'arrived' && request.proposedPrice !== undefined} onPress={() => dispatch({ type: 'advance', id })} />
      )}
      {mine && request.status === 'completed' && <Body>Waiting for the customer to pay.</Body>}
      {mine && request.status === 'paid' && <Body>Paid. This job is in your earnings.</Body>}
      {mine && (request.status === 'accepted' || request.status === 'on_the_way') && (
        <Button label="Cancel this job" kind="danger" onPress={() => dispatch({ type: 'cancel', id, reason: 'Cancelled by provider' })} />
      )}
    </Screen>
  );
}
