import * as Location from 'expo-location';
import { router, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';

import { tap } from '@/components/motion';
import { DemoMap } from '@/components/road';
import { colors, space } from '@/components/theme';
import { Button, Card, Chip, Field, Heading, Hero, IconTile, Muted, Price, Row, Screen } from '@/components/ui';
import { categoryById, money } from '@/data/categories';
import { useApp } from '@/store/app';

export default function NewRequest() {
  const { category } = useLocalSearchParams<{ category: string }>();
  const { state, dispatch } = useApp();
  const selected = categoryById(category);
  const [problem, setProblem] = useState(selected.problems[0]);
  const [details, setDetails] = useState('');
  const [area, setArea] = useState('');
  const [address, setAddress] = useState('');
  const [fare, setFare] = useState(selected.basePrice);
  const [payment, setPayment] = useState(state.payment);
  const [locating, setLocating] = useState(false);
  const [locationError, setLocationError] = useState('');

  const locate = async () => {
    setLocating(true);
    setLocationError('');
    try {
      const { granted } = await Location.requestForegroundPermissionsAsync();
      if (!granted) throw new Error('denied');
      const { coords } = await Location.getCurrentPositionAsync({});
      setAddress(`${coords.latitude.toFixed(5)}, ${coords.longitude.toFixed(5)}`);
      setArea((a) => a || 'My location');
    } catch {
      setLocationError('Could not read your location. Allow location access, or type the address.');
    }
    setLocating(false);
  };

  const submit = () => {
    const id = `c${Date.now().toString(36)}`;
    dispatch({ type: 'create', id, input: { categoryId: selected.id, problem, details, area: area.trim(), address: address.trim(), fare, payment } });
    router.replace({ pathname: '/request/[id]', params: { id } });
  };

  return (
    <Screen footer={<Button label={`Ask for offers at ${money(fare)}`} disabled={!area.trim() || !address.trim()} onPress={submit} />}>
      <Row>
        <IconTile name={selected.icon} size={56} />
        <Hero>{selected.name}</Hero>
      </Row>
      <Row style={{ flexWrap: 'wrap', gap: space.s }}>
        {selected.problems.map((p) => (
          <Chip key={p} label={p} selected={problem === p} onPress={() => setProblem(p)} />
        ))}
      </Row>
      <Field label="Anything else to know?" value={details} onChangeText={setDetails} placeholder="Car model, floor number, what you see" multiline />

      <Heading>Where are you?</Heading>
      <DemoMap height={110} />
      {state.places.length > 0 && (
        <Row style={{ flexWrap: 'wrap', gap: space.s }}>
          {state.places.map((p) => (
            <Chip key={p.label} label={p.label} selected={address === p.address} onPress={() => { setArea(p.area); setAddress(p.address); }} />
          ))}
        </Row>
      )}
      <Button label={locating ? 'Finding you…' : 'Use my current location'} kind="secondary" icon="crosshairs-gps" disabled={locating} onPress={locate} />
      {locationError ? <Muted style={{ color: colors.stop }}>{locationError}</Muted> : null}
      <Field label="Area" value={area} onChangeText={setArea} placeholder="Neighbourhood or town" />
      <Field label="Exact address (only the provider you accept sees it)" value={address} onChangeText={setAddress} placeholder="Street and number" />

      <Card>
        <Heading>Your price</Heading>
        <Row style={{ justifyContent: 'space-between' }}>
          <Button label="−5" kind="secondary" style={{ width: 72 }} disabled={fare <= 5} onPress={() => { tap(); setFare(fare - 5); }} />
          <Price style={{ fontSize: 56, lineHeight: 60 }}>{money(fare)}</Price>
          <Button label="+5" kind="secondary" style={{ width: 72 }} onPress={() => { tap(); setFare(fare + 5); }} />
        </Row>
        <Muted>Usual starting price is {money(selected.basePrice)}. A higher price gets faster offers.</Muted>
      </Card>
      <Row>
        <Chip icon="cash" label="Cash" selected={payment === 'cash'} onPress={() => setPayment('cash')} />
        <Chip icon="credit-card-outline" label="Card (demo)" selected={payment === 'card'} onPress={() => setPayment('card')} />
      </Row>
    </Screen>
  );
}
