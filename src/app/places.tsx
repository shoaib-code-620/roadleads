import { useState } from 'react';

import { Button, Empty, Field, Heading, Icon, ListItem, Screen } from '@/components/ui';
import { useApp } from '@/store/app';
import { Pressable } from 'react-native';

export default function Places() {
  const { state, dispatch } = useApp();
  const [label, setLabel] = useState('');
  const [area, setArea] = useState('');
  const [address, setAddress] = useState('');

  return (
    <Screen>
      {state.places.length === 0 && <Empty icon="map-marker-plus-outline" title="No saved places" hint="Save home or work to book faster." />}
      {state.places.map((p) => (
        <ListItem
          key={p.label}
          icon="map-marker-outline"
          title={p.label}
          subtitle={`${p.address}, ${p.area}`}
          right={
            <Pressable accessibilityRole="button" accessibilityLabel={`Remove ${p.label}`} hitSlop={12} onPress={() => dispatch({ type: 'removePlace', label: p.label })}>
              <Icon name="trash-can-outline" />
            </Pressable>
          }
        />
      ))}
      <Heading>Add a place</Heading>
      <Field label="Name" value={label} onChangeText={setLabel} placeholder="Home, Work" />
      <Field label="Area" value={area} onChangeText={setArea} />
      <Field label="Address" value={address} onChangeText={setAddress} />
      <Button
        label="Save place"
        disabled={!label.trim() || !area.trim() || !address.trim()}
        onPress={() => {
          dispatch({ type: 'savePlace', place: { label: label.trim(), area: area.trim(), address: address.trim() } });
          setLabel('');
          setArea('');
          setAddress('');
        }}
      />
    </Screen>
  );
}
