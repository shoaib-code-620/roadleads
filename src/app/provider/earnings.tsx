import { View } from 'react-native';

import { RequestItem } from '@/components/shared';
import { colors, space } from '@/components/theme';
import { Body, Card, Empty, Heading, Hero, Muted, Row, Screen } from '@/components/ui';
import { money } from '@/data/categories';
import { useApp } from '@/store/app';
import { FEE_RATE, isMyJob, Request } from '@/store/engine';

const DAY = 24 * 60 * 60 * 1000;
const round = (n: number) => Math.round(n * 100) / 100;

// One bar per day, the last seven, today on the right.
function Week({ paid, today }: { paid: Request[]; today: number }) {
  const days = Array.from({ length: 7 }, (_, i) => {
    const start = new Date(today - (6 - i) * DAY);
    const sum = paid.filter((r) => new Date(r.statusAt).toDateString() === start.toDateString()).reduce((t, r) => t + (r.price ?? 0), 0);
    return { sum, label: start.toLocaleDateString(undefined, { weekday: 'narrow' }) };
  });
  const top = Math.max(1, ...days.map((d) => d.sum));
  return (
    <Row style={{ alignItems: 'flex-end', gap: space.s }}>
      {days.map((d, i) => (
        <View key={i} accessibilityLabel={`${d.label}: ${money(d.sum)}`} style={{ flex: 1, alignItems: 'center', gap: 4 }}>
          <Muted style={{ color: '#FFFFFF', fontSize: 11 }}>{d.sum ? money(d.sum) : ''}</Muted>
          <View style={{ width: '100%', height: 4 + (d.sum / top) * 76, borderRadius: 4, backgroundColor: d.sum ? colors.amber : colors.asphaltSoft }} />
          <Muted style={{ color: colors.faint, fontSize: 11 }}>{d.label}</Muted>
        </View>
      ))}
    </Row>
  );
}

export default function Earnings() {
  const { state } = useApp();
  const paid = state.requests.filter((r) => r.owner === 'demo' && r.status === 'paid' && isMyJob(r));
  const total = (since: number) => paid.filter((r) => r.statusAt >= since).reduce((sum, r) => sum + (r.price ?? 0), 0);
  const today = new Date().setHours(0, 0, 0, 0);
  const all = total(0);
  const fee = round(all * FEE_RATE);

  return (
    <Screen>
      <Card style={{ backgroundColor: colors.asphalt }}>
        <Muted style={{ color: '#C9D1DB' }}>Today</Muted>
        <Hero style={{ color: colors.amber }}>{money(total(today))}</Hero>
        <Muted style={{ color: '#C9D1DB' }}>Last 7 days: {money(total(today - 6 * DAY))}</Muted>
        <Week paid={paid} today={today} />
      </Card>
      <Card>
        <Heading>All time</Heading>
        {[['Jobs paid', String(paid.length)], ['Customers paid', money(all)], [`Road Leads fee (${FEE_RATE * 100}%)`, money(fee)], ['You keep', money(round(all - fee))]].map(([label, value]) => (
          <Row key={label} style={{ justifyContent: 'space-between' }}>
            <Muted>{label}</Muted>
            <Body>{value}</Body>
          </Row>
        ))}
        <Muted>Demo figures. Payouts need a payment provider.</Muted>
      </Card>
      <Heading>Paid jobs</Heading>
      {paid.length === 0 && <Empty icon="cash-clock" title="No earnings yet" hint="Win a job from the Jobs tab to see it here." />}
      {paid.map((r) => (
        <RequestItem key={r.id} request={r} role="provider" />
      ))}
    </Screen>
  );
}
