// Screens that customers and providers both use.
import { router, useFocusEffect } from 'expo-router';
import { useCallback, useState } from 'react';

import { categoryById, money } from '@/data/categories';
import { useApp } from '@/store/app';
import { acceptedOffer, isActive, Request, Role, Status } from '@/store/engine';

import { colors, space } from './theme';
import { Body, Button, Card, Chip, Empty, Heading, ListItem, Muted, Row, Screen } from './ui';

export const STATUS_LABEL: Record<Status, string> = {
  open: 'Waiting for offers',
  accepted: 'Booked',
  on_the_way: 'On the way',
  arrived: 'Arrived',
  completed: 'Waiting for payment',
  paid: 'Paid',
  cancelled: 'Cancelled',
  expired: 'Expired, no offer accepted',
};

export const openRequest = (role: Role, id: string) =>
  router.push({ pathname: role === 'customer' ? '/request/[id]' : '/job/[id]', params: { id } });

export function RequestItem({ request, role }: { request: Request; role: Role }) {
  const category = categoryById(request.categoryId);
  return (
    <ListItem
      icon={category.icon}
      title={`${category.name}, ${request.area}`}
      subtitle={`${STATUS_LABEL[request.status]}, ${money(request.price ?? request.fare)}, ${new Date(request.createdAt).toLocaleDateString()}`}
      onPress={() => openRequest(role, request.id)}
    />
  );
}

export function History({ role }: { role: Role }) {
  const { state } = useApp();
  const [filter, setFilter] = useState<'all' | 'active' | 'paid' | 'cancelled'>('all');
  const mine = state.requests.filter((r) =>
    role === 'customer' ? r.owner === 'me' : r.owner === 'demo' && acceptedOffer(r)?.providerId === 'me',
  );
  const shown = mine.filter((r) =>
    filter === 'all' ? true : filter === 'active' ? r.status === 'open' || isActive(r) || r.status === 'completed' : r.status === filter,
  );
  return (
    <Screen>
      <Row style={{ flexWrap: 'wrap', gap: space.s }}>
        {(['all', 'active', 'paid', 'cancelled'] as const).map((f) => (
          <Chip key={f} label={f[0].toUpperCase() + f.slice(1)} selected={filter === f} onPress={() => setFilter(f)} />
        ))}
      </Row>
      {shown.length === 0 && (
        <Empty icon="history" title="Nothing here yet" hint={role === 'customer' ? 'Your requests will appear here.' : 'Jobs you win will appear here.'} />
      )}
      {shown.map((r) => (
        <RequestItem key={r.id} request={r} role={role} />
      ))}
    </Screen>
  );
}

export function Inbox({ role }: { role: Role }) {
  const { state, dispatch } = useApp();
  const notices = state.notices.filter((n) => n.role === role);
  const unread = notices.some((n) => !n.read);
  // Leaving the inbox marks everything in it as read.
  useFocusEffect(useCallback(() => () => dispatch({ type: 'readNotices', role }), [dispatch, role]));
  return (
    <Screen>
      {unread && <Button label="Mark all as read" kind="secondary" onPress={() => dispatch({ type: 'readNotices', role })} />}
      {notices.length === 0 && <Empty icon="bell-outline" title="No notifications" hint="Offers, messages and job updates appear here." />}
      {notices.map((n) => (
        <Card key={n.id} onPress={() => openRequest(role, n.requestId)} style={!n.read && { borderLeftWidth: 4, borderColor: colors.amber }}>
          <Body>{n.text}</Body>
          <Muted>{new Date(n.at).toLocaleTimeString()}</Muted>
        </Card>
      ))}
    </Screen>
  );
}

export function Account({ role }: { role: Role }) {
  const { state, dispatch } = useApp();
  const other: Role = role === 'customer' ? 'provider' : 'customer';
  return (
    <Screen>
      <Card>
        <Heading>{state.user?.name}</Heading>
        <Muted>{state.user?.phone}</Muted>
      </Card>
      {role === 'customer' ? (
        <>
          <ListItem icon="map-marker-outline" title="Saved places" subtitle={`${state.places.length} saved`} onPress={() => router.push('/places')} />
          <Card>
            <Heading>Pay with</Heading>
            <Row>
              <Chip label="Cash" selected={state.payment === 'cash'} onPress={() => dispatch({ type: 'payment', payment: 'cash' })} />
              <Chip label="Card (demo)" selected={state.payment === 'card'} onPress={() => dispatch({ type: 'payment', payment: 'card' })} />
            </Row>
          </Card>
        </>
      ) : (
        <ListItem icon="shield-check-outline" title="Verification" subtitle={`${state.provider.documents.length} of 4 checks done`} onPress={() => router.push('/documents')} />
      )}
      <ListItem icon="lifebuoy" title="Help and safety" onPress={() => router.push('/support')} />
      <ListItem
        icon="swap-horizontal"
        title={other === 'provider' ? 'Switch to provider' : 'Switch to customer'}
        onPress={() => {
          dispatch({ type: 'role', role: other });
          router.replace(other === 'provider' ? '/provider' : '/customer');
        }}
      />
      <Button label="Sign out and clear demo data" kind="danger" icon="logout" onPress={() => dispatch({ type: 'signOut' })} />
    </Screen>
  );
}
