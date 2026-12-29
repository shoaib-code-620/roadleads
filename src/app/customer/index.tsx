import { router } from 'expo-router';
import { View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { Appear, PressableScale } from '@/components/motion';
import { DemoMap } from '@/components/road';
import { RequestItem } from '@/components/shared';
import { colors, radius, shadow, space } from '@/components/theme';
import { Body, Heading, Hero, Icon, IconTile, Muted, Row, Screen, Strong } from '@/components/ui';
import { CATEGORIES, money } from '@/data/categories';
import { useApp } from '@/store/app';
import { isActive } from '@/store/engine';

const open = (category: string) => router.push({ pathname: '/new-request', params: { category } });

export default function CustomerHome() {
  const { state } = useApp();
  const { top } = useSafeAreaInsets();
  const current = state.requests.filter((r) => r.owner === 'me' && (r.status === 'open' || isActive(r) || r.status === 'completed'));

  return (
    <Screen
      header={
        <View style={{ backgroundColor: colors.asphalt, paddingTop: top + space.l, paddingHorizontal: space.l, paddingBottom: space.xl, borderBottomLeftRadius: radius.l, borderBottomRightRadius: radius.l }}>
          <View style={{ width: '100%', maxWidth: 488, alignSelf: 'center', gap: space.m }}>
            <Body style={{ color: colors.faint }}>Hello, {state.user?.name}</Body>
            <Hero style={{ color: '#FFFFFF' }}>What went wrong?</Hero>
            <PressableScale accessibilityRole="button" accessibilityLabel="Roadside emergency, request towing" onPress={() => open('towing')} style={{ flexDirection: 'row', alignItems: 'center', gap: space.m, backgroundColor: colors.amber, borderRadius: radius.m, padding: space.l }}>
              <IconTile name="car-emergency" tint={colors.asphalt} color={colors.amber} size={52} />
              <View style={{ flex: 1 }}>
                <Heading>My car has broken down</Heading>
                <Body>Get towing offers now</Body>
              </View>
              <Icon name="arrow-right" size={26} />
            </PressableScale>
          </View>
        </View>
      }>
      {current.map((r) => (
        <Appear key={r.id}>
          <RequestItem request={r} role="customer" />
        </Appear>
      ))}
      {(['Roadside', 'Home'] as const).map((group, g) => (
        <Appear key={group} delay={g * 90} style={{ gap: space.m, marginTop: space.s }}>
          <Heading>{group === 'Roadside' ? 'On the road' : 'At home'}</Heading>
          <Row style={{ flexWrap: 'wrap' }}>
            {CATEGORIES.filter((c) => c.group === group).map((c) => (
              <PressableScale key={c.id} accessibilityRole="button" onPress={() => open(c.id)} style={{ flexBasis: '46%', flexGrow: 1, backgroundColor: colors.surface, borderRadius: radius.m, padding: space.l, gap: space.s }}>
                <IconTile name={c.icon} tint={group === 'Home' ? colors.skySoft : colors.amberSoft} />
                <Strong>{c.name}</Strong>
                <Muted>From about {money(c.basePrice)}</Muted>
              </PressableScale>
            ))}
          </Row>
        </Appear>
      ))}
      <Heading style={{ marginTop: space.s }}>Around you</Heading>
      <View style={shadow}>
        <DemoMap height={170} />
      </View>
      <Muted>In danger or hurt? Call your local emergency number first.</Muted>
    </Screen>
  );
}
