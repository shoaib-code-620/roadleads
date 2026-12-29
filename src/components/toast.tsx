// A short banner for a new notification, so nothing happens silently.
import { usePathname } from 'expo-router';
import { useEffect, useRef, useState } from 'react';
import { View } from 'react-native';
import Animated, { FadeInUp, FadeOutUp } from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { useApp } from '@/store/app';

import { PressableScale, success } from './motion';
import { openRequest } from './shared';
import { colors, radius, shadow, space } from './theme';
import { Body, Icon } from './ui';

export function Toast() {
  const { state } = useApp();
  const { top } = useSafeAreaInsets();
  const pathname = usePathname();
  const newest = state.notices.find((n) => n.role === state.role && !n.read);
  const seen = useRef(newest?.id);
  const [shown, setShown] = useState<typeof newest>();

  useEffect(() => {
    if (!newest || newest.id === seen.current) return;
    seen.current = newest.id;
    setShown(newest);
    success();
    const timer = setTimeout(() => setShown(undefined), 3500);
    return () => clearTimeout(timer);
  }, [newest]);

  if (!shown) return null;
  // No banner for something the current screen is already showing.
  const id = shown.requestId;
  const isMessage = shown.text.startsWith('New message');
  if (pathname === `/chat/${id}` || (!isMessage && (pathname === `/request/${id}` || pathname === `/job/${id}`))) return null;
  return (
    <View pointerEvents="box-none" style={{ position: 'absolute', top: top + 60, left: space.m, right: space.m, alignItems: 'center' }}>
      <Animated.View key={shown.id} entering={FadeInUp} exiting={FadeOutUp} style={{ width: '100%', maxWidth: 480 }}>
        <PressableScale
          accessibilityRole="alert"
          onPress={() => {
            setShown(undefined);
            openRequest(shown.role, shown.requestId);
          }}
          style={{ flexDirection: 'row', alignItems: 'center', gap: space.m, backgroundColor: colors.asphalt, borderRadius: radius.m, padding: space.l, ...shadow }}>
          <Icon name="bell-ring" color={colors.amber} />
          <Body style={{ color: '#FFFFFF', flex: 1 }}>{shown.text}</Body>
        </PressableScale>
      </Animated.View>
    </View>
  );
}
