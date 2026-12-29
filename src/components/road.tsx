// The app's signature: job progress drawn as a road, and an illustrated street map with the route on it.
import { useEffect, useState } from 'react';
import { LayoutChangeEvent, StyleSheet, View } from 'react-native';
import Animated, { Easing, useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import Svg, { Circle, Path, Rect } from 'react-native-svg';

import type { Status } from '@/store/engine';

import { Pulse } from './motion';
import { colors, font, radius, space } from './theme';
import { Icon, Muted } from './ui';

const STEPS: { status: Status; label: string }[] = [
  { status: 'accepted', label: 'Booked' },
  { status: 'on_the_way', label: 'On the way' },
  { status: 'arrived', label: 'Arrived' },
  { status: 'completed', label: 'Done' },
];

export function RoadProgress({ status }: { status: Status }) {
  const current = status === 'paid' ? 3 : STEPS.findIndex((s) => s.status === status);
  return (
    <View style={styles.road} accessibilityLabel={`Progress: ${STEPS[current]?.label ?? status}`}>
      <View style={styles.lane}>
        {Array.from({ length: 16 }, (_, i) => (
          <View key={i} style={[styles.dash, i <= current * 5 && { backgroundColor: colors.amber }]} />
        ))}
      </View>
      <View style={styles.labels}>
        {STEPS.map((s, i) => (
          <Muted key={s.status} style={{ color: i <= current ? '#FFFFFF' : colors.faint, fontFamily: i === current ? font.bold : font.regular }}>
            {s.label}
          </Muted>
        ))}
      </View>
    </View>
  );
}

// The route in map units (0 to 100 both ways), following the streets drawn below.
const ROUTE = [[12, 80], [34, 80], [34, 50], [66, 50], [66, 30], [78, 30]] as const;
// Worked out here, not inside the animation: the React Compiler moves inline callbacks out of a
// worklet, and calling those from the UI thread crashes the app on a real phone.
const LENGTHS = ROUTE.slice(1).map((p, i) => Math.abs(p[0] - ROUTE[i][0]) + Math.abs(p[1] - ROUTE[i][1]));
const TOTAL = LENGTHS.reduce((a, b) => a + b, 0);

/** Drawn stand-in for a live map. `progress` moves the provider from 0 (start) to 1 (you). */
export function DemoMap({ progress, height = 210, searching }: { progress?: number; height?: number; searching?: boolean }) {
  const [width, setWidth] = useState(0);
  const at = useSharedValue(progress ?? 0);
  useEffect(() => {
    at.set(withTiming(Math.min(1, Math.max(0, progress ?? 0)), { duration: 700, easing: Easing.linear }));
  }, [progress, at]);

  const x = (v: number) => (v / 100) * width;
  const y = (v: number) => (v / 100) * height;

  const truck = useAnimatedStyle(() => {
    let left = at.get() * TOTAL;
    let i = 0;
    while (i < LENGTHS.length - 1 && left > LENGTHS[i]) left -= LENGTHS[i++];
    const f = Math.min(1, left / LENGTHS[i]);
    const px = ROUTE[i][0] + (ROUTE[i + 1][0] - ROUTE[i][0]) * f;
    const py = ROUTE[i][1] + (ROUTE[i + 1][1] - ROUTE[i][1]) * f;
    return { left: (px / 100) * width - 19, top: (py / 100) * height - 19 };
  });

  const route = ROUTE.map(([a, b], i) => `${i ? 'L' : 'M'}${x(a)} ${y(b)}`).join(' ');

  return (
    <View style={[styles.map, { height }]} onLayout={(e: LayoutChangeEvent) => setWidth(e.nativeEvent.layout.width)}>
      {width > 0 && (
        <Svg width={width} height={height}>
          <Rect x={0} y={0} width={width} height={height} fill="#E4E9E2" />
          <Rect x={x(39)} y={y(57)} width={x(22)} height={y(30)} rx={10} fill="#C4DEC0" />
          <Path d={`M0 ${y(14)} C ${x(30)} ${y(2)}, ${x(50)} ${y(30)}, ${x(100)} ${y(8)}`} stroke="#BFD8EE" strokeWidth={14} fill="none" />
          {[[4, 26, 24, 18], [4, 55, 24, 18], [40, 28, 20, 15], [72, 56, 24, 30], [83, 36, 14, 14]].map(([a, b, w, h]) => (
            <Rect key={`${a}-${b}`} x={x(a)} y={y(b)} width={x(w)} height={y(h)} rx={6} fill="#D3D9D0" />
          ))}
          {[`M0 ${y(50)} H ${width}`, `M0 ${y(80)} H ${width}`, `M${x(34)} 0 V ${height}`, `M${x(66)} 0 V ${height}`, `M${x(66)} ${y(30)} H ${width}`].map((d) => (
            <Path key={d} d={d} stroke="#FFFFFF" strokeWidth={13} />
          ))}
          {progress !== undefined && <Path d={route} stroke={colors.asphalt} strokeWidth={5} strokeLinejoin="round" strokeLinecap="round" fill="none" />}
          {progress !== undefined && <Path d={route} stroke={colors.amber} strokeWidth={1.6} strokeDasharray="5 6" fill="none" />}
          <Circle cx={x(78)} cy={y(30)} r={7} fill={colors.asphalt} />
        </Svg>
      )}
      {width > 0 && searching && (
        <View pointerEvents="none" style={{ position: 'absolute', left: x(78) - 70, top: y(30) - 70 }}>
          <Pulse size={140} color={colors.asphalt} />
        </View>
      )}
      {width > 0 && (
        <View style={[styles.pin, { left: x(78) - 19, top: Math.max(2, y(30) - 42), backgroundColor: colors.asphalt }]}>
          <Icon name="map-marker" color={colors.amber} />
        </View>
      )}
      {width > 0 && progress !== undefined && (
        <Animated.View style={[styles.pin, { backgroundColor: colors.amber, borderWidth: 3, borderColor: '#FFFFFF' }, truck]}>
          <Icon name="truck-fast" size={20} />
        </Animated.View>
      )}
      <View style={styles.mapNote}>
        <Muted style={{ fontSize: 11, lineHeight: 14 }}>Demo map</Muted>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  road: { backgroundColor: colors.asphalt, borderRadius: radius.m, padding: space.l, gap: space.m },
  lane: { flexDirection: 'row', gap: 5 },
  dash: { flex: 1, height: 6, borderRadius: 3, backgroundColor: colors.asphaltSoft },
  labels: { flexDirection: 'row', justifyContent: 'space-between' },
  map: { borderRadius: radius.m, overflow: 'hidden', backgroundColor: '#E4E9E2' },
  pin: { position: 'absolute', width: 38, height: 38, borderRadius: 19, alignItems: 'center', justifyContent: 'center' },
  mapNote: { position: 'absolute', right: 6, bottom: 4, backgroundColor: '#FFFFFFCC', borderRadius: 6, paddingHorizontal: 6 },
});
