import { router, useLocalSearchParams } from 'expo-router';
import { useEffect, useState } from 'react';
import { Share, View } from 'react-native';

import { Appear, Pop, PressableScale, Pulse, success } from '@/components/motion';
import { DemoMap, RoadProgress } from '@/components/road';
import { STATUS_LABEL } from '@/components/shared';
import { colors, space } from '@/components/theme';
import { Avatar, Body, Button, Card, Chip, Empty, Heading, Hero, Icon, IconTile, Muted, Price, Row, Screen, Strong, Tag } from '@/components/ui';
import { categoryById, money } from '@/data/categories';
import { useApp } from '@/store/app';
import { acceptedOffer, EXPIRY_MS, isActive, Request } from '@/store/engine';

const REASONS = ['Found other help', 'Taking too long', 'Price too high', 'Made a mistake'];
const TAGS = ['On time', 'Fair price', 'Skilled', 'Polite', 'Clean work'];

export default function CustomerRequest() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { state, dispatch } = useApp();
  const request = state.requests.find((r) => r.id === id && r.owner === 'me');
  const [sort, setSort] = useState<'price' | 'eta' | 'rating'>('price');
  const [cancelling, setCancelling] = useState(false);
  const [now, setNow] = useState(() => Date.now());

  useEffect(() => {
    const timer = setInterval(() => setNow(Date.now()), 500);
    return () => clearInterval(timer);
  }, []);

  if (!request) return <Screen><Empty icon="file-question-outline" title="Request not found" hint="It may have been cleared. Go back and start a new one." /></Screen>;

  const category = categoryById(request.categoryId);
  const chosen = acceptedOffer(request);
  const offers = [...request.offers].sort((a, b) =>
    sort === 'price' ? a.price - b.price : sort === 'eta' ? a.etaMinutes - b.etaMinutes : b.rating - a.rating,
  );
  const left = Math.max(0, Math.ceil((request.createdAt + EXPIRY_MS - now) / 1000));
  const travel = request.status === 'on_the_way' ? (now - request.statusAt) / 25000 : request.status === 'accepted' ? 0 : 1;
  const canCancel = ['open', 'accepted', 'on_the_way'].includes(request.status);

  return (
    <Screen>
      <Row>
        <IconTile name={category.icon} />
        <View style={{ flex: 1 }}>
          <Heading>{category.name}</Heading>
          <Muted>{request.problem}</Muted>
        </View>
        <Tag label={STATUS_LABEL[request.status]} tint={request.status === 'paid' ? colors.goSoft : colors.amberSoft} />
      </Row>

      {request.status === 'open' && (
        <>
          <DemoMap height={150} searching />
          <Card>
            <Row style={{ justifyContent: 'space-between' }}>
              <View>
                <Muted>Your price</Muted>
                <Price>{money(request.fare)}</Price>
              </View>
              <Button label={`Raise by ${money(5)}`} icon="arrow-up" kind="dark" onPress={() => dispatch({ type: 'raiseFare', id, by: 5 })} />
            </Row>
            <View style={{ height: 6, borderRadius: 3, backgroundColor: colors.line, overflow: 'hidden' }}>
              <View style={{ height: 6, width: `${(left / (EXPIRY_MS / 1000)) * 100}%`, backgroundColor: colors.amber }} />
            </View>
            <Muted>Offers close in {Math.floor(left / 60)}:{String(left % 60).padStart(2, '0')}</Muted>
          </Card>
          {offers.length === 0 ? (
            <View style={{ alignItems: 'center', gap: space.s }}>
              <Pulse color={colors.amber}>
                <IconTile name="radar" size={64} />
              </Pulse>
              <Heading>Contacting nearby providers</Heading>
              <Muted>Offers usually arrive within a few seconds.</Muted>
            </View>
          ) : (
            <Row style={{ gap: space.s }}>
              <Chip label="Cheapest" selected={sort === 'price'} onPress={() => setSort('price')} />
              <Chip label="Fastest" selected={sort === 'eta'} onPress={() => setSort('eta')} />
              <Chip label="Top rated" selected={sort === 'rating'} onPress={() => setSort('rating')} />
            </Row>
          )}
          {offers.map((o) => (
            <Appear key={o.id}>
              <Card>
                <Row>
                  <Avatar name={o.providerName} />
                  <View style={{ flex: 1 }}>
                    <Strong>{o.providerName}</Strong>
                    <Row style={{ gap: 4 }}>
                      <Icon name="star" size={16} color={colors.amber} />
                      <Muted>{o.rating} from {o.jobs} jobs</Muted>
                    </Row>
                  </View>
                  <Price>{money(o.price)}</Price>
                </Row>
                <Row style={{ gap: space.s, flexWrap: 'wrap' }}>
                  <Tag icon="clock-outline" label={`${o.etaMinutes} min away`} />
                  {offers.length > 1 && o.etaMinutes === Math.min(...offers.map((x) => x.etaMinutes)) && <Tag icon="lightning-bolt" label="Fastest" tint={colors.skySoft} color={colors.sky} />}
                  {o.price <= request.fare && <Tag icon="check" label="Your price" tint={colors.goSoft} color={colors.go} />}
                </Row>
                <Button label={`Accept ${money(o.price)}`} onPress={() => { success(); dispatch({ type: 'accept', id, offerId: o.id }); }} />
              </Card>
            </Appear>
          ))}
        </>
      )}

      {(isActive(request) || request.status === 'completed') && <RoadProgress status={request.status} />}
      {isActive(request) && <DemoMap progress={travel} />}

      {request.proposedPrice !== undefined && (
        <Card style={{ backgroundColor: colors.amberSoft }}>
          <Heading>New price: {money(request.proposedPrice)}</Heading>
          <Body>After checking the problem, your provider asks to change the price from {money(request.price ?? 0)}.</Body>
          <Button label="Approve new price" onPress={() => dispatch({ type: 'answerPrice', id, approve: true })} />
          <Button label="Keep agreed price" kind="secondary" onPress={() => dispatch({ type: 'answerPrice', id, approve: false })} />
        </Card>
      )}

      {chosen && request.status !== 'cancelled' && (
        <Card>
          <Row style={{ justifyContent: 'space-between' }}>
            <Avatar name={chosen.providerName} />
            <View style={{ flex: 1 }}>
              <Strong>{chosen.providerName}</Strong>
              <Row style={{ gap: 4 }}>
                <Icon name="star" size={16} color={colors.amber} />
                <Muted>{chosen.rating} from {chosen.jobs} jobs</Muted>
              </Row>
            </View>
            <Price>{money(request.price ?? 0)}</Price>
          </Row>
          {isActive(request) && (
            <Row>
              <Button style={{ flex: 1 }} label="Chat" icon="chat-outline" kind="secondary" onPress={() => router.push({ pathname: '/chat/[id]', params: { id } })} />
              <Button style={{ flex: 1 }} label="Share" icon="share-variant-outline" kind="secondary" onPress={() => { Share.share({ message: shareText(request, chosen.providerName) }).catch(() => {}); }} />
              <Button style={{ flex: 1 }} label="Safety" icon="shield-alert-outline" kind="secondary" onPress={() => router.push('/support')} />
            </Row>
          )}
        </Card>
      )}

      {request.status === 'completed' && (
        <Button
          label={request.payment === 'cash' ? `I paid ${money(request.price ?? 0)} in cash` : `Pay ${money(request.price ?? 0)} by card (demo)`}
          onPress={() => dispatch({ type: 'pay', id })}
        />
      )}

      {request.status === 'paid' && !request.stars && (
        <View style={{ alignItems: 'center', gap: space.s }}>
          <Pop>
            <IconTile name="check-bold" size={84} tint={colors.go} color="#FFFFFF" />
          </Pop>
          <Hero>All done</Hero>
        </View>
      )}
      {request.status === 'paid' && <Receipt request={request} />}
      {request.status === 'paid' && !request.stars && <Rating onSubmit={(stars, tags) => dispatch({ type: 'rate', id, stars, tags })} />}

      {(request.status === 'cancelled' || request.status === 'expired') && (
        <>
          <Empty icon="close-circle-outline" title={STATUS_LABEL[request.status]} hint={request.cancelReason ?? 'Try again with a higher price.'} />
          <Button label="Request again" onPress={() => router.replace({ pathname: '/new-request', params: { category: request.categoryId } })} />
        </>
      )}

      {canCancel && !cancelling && <Button label="Cancel request" kind="danger" onPress={() => setCancelling(true)} />}
      {canCancel && cancelling && (
        <Card>
          <Heading>Why are you cancelling?</Heading>
          {REASONS.map((reason) => (
            <Button key={reason} label={reason} kind="secondary" onPress={() => dispatch({ type: 'cancel', id, reason })} />
          ))}
          <Button label="Keep my request" onPress={() => setCancelling(false)} />
        </Card>
      )}
    </Screen>
  );
}

// The exact address is left out on purpose: the message can be sent to anyone.
const shareText = (r: Request, provider: string) =>
  `I booked ${categoryById(r.categoryId).name.toLowerCase()} with ${provider} through Road Leads, near ${r.area}.`;

function Receipt({ request }: { request: Request }) {
  const rows = [
    ['Service', categoryById(request.categoryId).name],
    ['Problem', request.problem],
    ['Provider', acceptedOffer(request)?.providerName ?? ''],
    ['Paid by', request.payment === 'cash' ? 'Cash' : 'Card (demo)'],
    ['Date', new Date(request.statusAt).toLocaleString()],
    ['Total', money(request.price ?? 0)],
  ];
  return (
    <Card>
      <Heading>Receipt</Heading>
      {rows.map(([label, value]) => (
        <Row key={label} style={{ justifyContent: 'space-between' }}>
          <Muted>{label}</Muted>
          <Body>{value}</Body>
        </Row>
      ))}
      {request.stars ? <Muted>You rated {request.stars} ★ {request.tags?.join(', ')}</Muted> : null}
    </Card>
  );
}

function Rating({ onSubmit }: { onSubmit: (stars: number, tags: string[]) => void }) {
  const [stars, setStars] = useState(0);
  const [tags, setTags] = useState<string[]>([]);
  return (
    <Card>
      <Heading>How did it go?</Heading>
      <Row style={{ justifyContent: 'center', gap: space.s }}>
        {[1, 2, 3, 4, 5].map((n) => (
          <PressableScale key={n} accessibilityRole="button" accessibilityLabel={`${n} stars`} accessibilityState={{ selected: stars === n }} onPress={() => setStars(n)}>
            <Icon name={n <= stars ? 'star' : 'star-outline'} size={46} color={n <= stars ? colors.amber : colors.faint} />
          </PressableScale>
        ))}
      </Row>
      <Row style={{ flexWrap: 'wrap', gap: space.s }}>
        {TAGS.map((t) => (
          <Chip key={t} label={t} selected={tags.includes(t)} onPress={() => setTags(tags.includes(t) ? tags.filter((x) => x !== t) : [...tags, t])} />
        ))}
      </Row>
      <Button label="Send rating" disabled={!stars} onPress={() => onSubmit(stars, tags)} />
    </Card>
  );
}
