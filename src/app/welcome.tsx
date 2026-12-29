import { ComponentRef, useRef, useState } from 'react';
import { Pressable, Text, TextInput, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import Svg, { Path, Polygon, Rect } from 'react-native-svg';

import { Appear } from '@/components/motion';
import { colors, font, radius, space } from '@/components/theme';
import { Body, Button, Field, Heading, Hero, Icon, IconTile, Muted, Row, Screen, Strong } from '@/components/ui';
import type { IconName } from '@/data/categories';
import { useApp } from '@/store/app';
import type { Role } from '@/store/engine';

// Stand-in until a text message provider is connected.
const DEMO_CODE = '123456';

/** An empty road at night running toward the horizon. */
function RoadArt() {
  return (
    <Svg width="100%" height={150} viewBox="0 0 360 150" preserveAspectRatio="xMidYMax slice">
      <Path d="M0 62 L60 38 L120 60 L190 30 L260 62 L310 44 L360 62 L360 150 L0 150 Z" fill={colors.asphaltSoft} />
      <Rect x={0} y={60} width={360} height={90} fill="#1E252F" />
      <Polygon points="163,60 197,60 330,150 30,150" fill="#2F3846" />
      <Polygon points="179,66 181,66 182,76 178,76" fill={colors.amber} />
      <Polygon points="177,86 183,86 184,104 176,104" fill={colors.amber} />
      <Polygon points="174,118 186,118 189,150 171,150" fill={colors.amber} />
    </Svg>
  );
}

function CodeBoxes({ value, onChange }: { value: string; onChange: (v: string) => void }) {
  const input = useRef<ComponentRef<typeof TextInput>>(null);
  return (
    <Pressable onPress={() => input.current?.focus()}>
      <Row style={{ gap: space.s }}>
        {Array.from({ length: 6 }, (_, i) => (
          <View key={i} style={{ flex: 1, height: 58, borderRadius: radius.s, borderWidth: 2, borderColor: i === value.length ? colors.asphalt : colors.line, backgroundColor: colors.surface, alignItems: 'center', justifyContent: 'center' }}>
            <Text style={{ fontFamily: font.display, fontSize: 26, color: colors.ink }}>{value[i] ?? ''}</Text>
          </View>
        ))}
      </Row>
      <TextInput ref={input} accessibilityLabel="6-digit code" autoFocus value={value} onChangeText={(v) => onChange(v.replace(/\D/g, ''))} maxLength={6} keyboardType="number-pad" autoComplete="sms-otp" style={{ position: 'absolute', opacity: 0, width: '100%', height: '100%' }} />
    </Pressable>
  );
}

function RoleCard({ icon, title, hint, onPress, disabled }: { icon: IconName; title: string; hint: string; onPress: () => void; disabled: boolean }) {
  return (
    <Pressable accessibilityRole="button" disabled={disabled} onPress={onPress} style={({ pressed }) => ({ flexDirection: 'row', alignItems: 'center', gap: space.m, backgroundColor: colors.surface, borderRadius: radius.m, padding: space.l, opacity: disabled ? 0.45 : pressed ? 0.7 : 1 })}>
      <IconTile name={icon} />
      <View style={{ flex: 1 }}>
        <Strong>{title}</Strong>
        <Muted>{hint}</Muted>
      </View>
      <Icon name="arrow-right" />
    </Pressable>
  );
}

export default function Welcome() {
  const { dispatch } = useApp();
  const { top } = useSafeAreaInsets();
  const [step, setStep] = useState<'phone' | 'code' | 'name'>('phone');
  const [phone, setPhone] = useState('');
  const [code, setCode] = useState('');
  const [name, setName] = useState('');

  const finish = (role: Role) => {
    dispatch({ type: 'role', role });
    dispatch({ type: 'signIn', name, phone });
  };

  return (
    <Screen
      header={
        <View style={{ backgroundColor: colors.asphalt, paddingTop: top + space.xl, borderBottomLeftRadius: radius.l, borderBottomRightRadius: radius.l, overflow: 'hidden' }}>
          <View style={{ paddingHorizontal: space.xl, gap: space.s }}>
            <Row style={{ gap: space.s }}>
              <Icon name="map-marker" color={colors.amber} />
              <Heading style={{ color: '#FFFFFF' }}>Road Leads</Heading>
            </Row>
            <Hero style={{ color: '#FFFFFF', fontSize: 46, lineHeight: 46 }}>Stuck? Name your price.</Hero>
            <Body style={{ color: colors.faint }}>Road and home emergencies, fixed by people near you.</Body>
          </View>
          <RoadArt />
        </View>
      }>
      {step === 'phone' && (
        <Appear key="phone" style={{ gap: space.m }}>
          <Field label="Mobile number" value={phone} onChangeText={setPhone} keyboardType="phone-pad" autoComplete="tel" placeholder="Your number" />
          <Button label="Send code" disabled={phone.replace(/\D/g, '').length < 7} onPress={() => setStep('code')} />
        </Appear>
      )}
      {step === 'code' && (
        <Appear key="code" style={{ gap: space.m }}>
          <Heading>Enter the code</Heading>
          <CodeBoxes value={code} onChange={setCode} />
          <Muted>Demo: no text is sent. Enter {DEMO_CODE}.</Muted>
          <Button label="Verify" disabled={code !== DEMO_CODE} onPress={() => setStep('name')} />
          <Button label="Change number" kind="secondary" onPress={() => setStep('phone')} />
        </Appear>
      )}
      {step === 'name' && (
        <Appear key="name" style={{ gap: space.m }}>
          <Field label="Your name" value={name} onChangeText={setName} autoComplete="name" placeholder="Name" />
          <RoleCard icon="car-emergency" title="I need help" hint="Post a request and compare offers" disabled={!name.trim()} onPress={() => finish('customer')} />
          <RoleCard icon="hammer-wrench" title="I want to earn as a provider" hint="Get requests near you" disabled={!name.trim()} onPress={() => finish('provider')} />
        </Appear>
      )}
    </Screen>
  );
}
