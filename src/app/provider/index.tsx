import { router } from 'expo-router';
import { View } from 'react-native';

import { Appear, Pulse } from '@/components/motion';
import { openRequest, RequestItem } from '@/components/shared';
import { colors, radius, space } from '@/components/theme';
import { Body, Button, Card, Chip, Empty, Heading, Hero, IconTile, Muted, Price, Row, Screen, Strong, Tag } from '@/components/ui';
import { CATEGORIES, categoryById, money } from '@/data/categories';
import { useApp } from '@/store/app';
import { isActive, isMyJob, verified } from '@/store/engine';

export default function ProviderHome() {
  const { state, dispatch } = useApp();
  const { online, serving } = state.provider;
  const ready = verified(state);
  const mine = state.requests.filter((r) => r.owner === 'demo' && isMyJob(r) && (isActive(r) || r.status === 'completed'));
  const nearby = state.requests.filter((r) => r.owner === 'demo' && r.status === 'open' && serving.includes(r.categoryId));

  return (
    <Screen>
      <View style={{ backgroundColor: colors.asphalt, borderRadius: radius.l, padding: space.xl, gap: space.m, alignItems: 'center' }}>
        {online ? (
          <Pulse size={150} color={colors.amber}>
            <IconTile name="access-point" size={72} tint={colors.amber} />
          </Pulse>
        ) : (
          <IconTile name="power-sleep" size={72} tint={colors.asphaltSoft} color={colors.faint} />
        )}
        <Hero style={{ color: '#FFFFFF' }}>{online ? 'You are online' : 'You are offline'}</Hero>
        <Body style={{ color: colors.faint, textAlign: 'center' }}>
          {online ? 'New requests appear below.' : ready ? 'Go online to receive requests.' : 'Finish verification before going online.'}
        </Body>
        <View style={{ alignSelf: 'stretch' }}>
          {ready ? (
            <Button label={online ? 'Go offline' : 'Go online'} kind={online ? 'secondary' : 'primary'} icon="power" onPress={() => dispatch({ type: 'online', online: !online })} />
          ) : (
            <Button label="Finish verification" icon="shield-check-outline" onPress={() => router.push('/documents')} />
          )}
        </View>
      </View>

      {mine.length > 0 && <Heading>Your current jobs</Heading>}
      {mine.map((r) => (
        <RequestItem key={r.id} request={r} role="provider" />
      ))}

      <Heading>Requests near you</Heading>
      {!online && <Empty icon="power-sleep" title="Not receiving requests" hint="Switch online when you are ready to work." />}
      {online && nearby.length === 0 && <Empty icon="radar" title="Looking for requests" hint="New ones appear here. Offer more services to see more." />}
      {online && nearby.map((r) => (
        <Appear key={r.id}>
          <Card onPress={() => openRequest('provider', r.id)}>
            <Row>
              <IconTile name={categoryById(r.categoryId).icon} />
              <View style={{ flex: 1 }}>
                <Strong>{categoryById(r.categoryId).name}</Strong>
                <Muted>{r.problem}</Muted>
              </View>
              <Price>{money(r.fare)}</Price>
            </Row>
            <Row style={{ gap: space.s }}>
              <Tag icon="map-marker-outline" label={r.area} />
              <Tag icon={r.payment === 'cash' ? 'cash' : 'credit-card-outline'} label={r.payment === 'cash' ? 'Cash' : 'Card'} />
              {r.offers.length > 0 && <Tag icon="check" label="Offer sent" tint={colors.goSoft} color={colors.go} />}
            </Row>
          </Card>
        </Appear>
      ))}

      <Heading>Services you offer</Heading>
      <Row style={{ flexWrap: 'wrap', gap: space.s }}>
        {CATEGORIES.map((c) => (
          <Chip key={c.id} label={c.name} selected={serving.includes(c.id)} onPress={() => dispatch({ type: 'serving', categoryId: c.id })} />
        ))}
      </Row>
    </Screen>
  );
}
