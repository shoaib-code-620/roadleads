// Motion that answers something the person did or is waiting for. Reanimated follows the system "reduce motion" setting.
import * as Haptics from 'expo-haptics';
import { ReactNode, useEffect } from 'react';
import { Pressable, PressableProps, StyleProp, View, ViewStyle } from 'react-native';
import Animated, { FadeInDown, LinearTransition, useAnimatedStyle, useSharedValue, withDelay, withRepeat, withSpring, withTiming, ZoomIn } from 'react-native-reanimated';

export const tap = () => {
  Haptics.selectionAsync().catch(() => {});
};
export const success = () => {
  Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success).catch(() => {});
};

const AnimatedPressable = Animated.createAnimatedComponent(Pressable);

/** A button that gives way slightly under the finger. */
export function PressableScale({ style, children, onPress, ...props }: Omit<PressableProps, 'style' | 'children'> & { style?: StyleProp<ViewStyle>; children: ReactNode }) {
  const scale = useSharedValue(1);
  const animated = useAnimatedStyle(() => ({ transform: [{ scale: scale.get() }] }));
  return (
    <AnimatedPressable
      {...props}
      onPressIn={() => scale.set(withTiming(0.96, { duration: 90 }))}
      onPressOut={() => scale.set(withSpring(1))}
      onPress={(e) => {
        tap();
        onPress?.(e);
      }}
      style={[style, animated]}>
      {children}
    </AnimatedPressable>
  );
}

/** New things slide in; the rest of the list moves to make room. */
export function Appear({ children, delay = 0, style }: { children: ReactNode; delay?: number; style?: StyleProp<ViewStyle> }) {
  return (
    <Animated.View entering={FadeInDown.delay(delay).duration(280)} layout={LinearTransition.duration(220)} style={style}>
      {children}
    </Animated.View>
  );
}

export function Pop({ children }: { children: ReactNode }) {
  return <Animated.View entering={ZoomIn.springify().damping(12)}>{children}</Animated.View>;
}

function Ring({ size, color, delay }: { size: number; color: string; delay: number }) {
  const t = useSharedValue(0);
  useEffect(() => {
    t.set(withDelay(delay, withRepeat(withTiming(1, { duration: 2100 }), -1)));
  }, [delay, t]);
  const animated = useAnimatedStyle(() => ({ opacity: t.get() === 0 ? 0 : 0.55 * (1 - t.get()), transform: [{ scale: 0.3 + 0.7 * t.get() }] }));
  return <Animated.View style={[{ position: 'absolute', width: size, height: size, borderRadius: size / 2, borderWidth: 2, borderColor: color, opacity: 0 }, animated]} />;
}

/** Radar rings shown while we search. */
export function Pulse({ size = 180, color, children }: { size?: number; color: string; children?: ReactNode }) {
  return (
    <View style={{ width: size, height: size, alignItems: 'center', justifyContent: 'center', alignSelf: 'center' }}>
      {[0, 700, 1400].map((delay) => (
        <Ring key={delay} size={size} color={color} delay={delay} />
      ))}
      {children}
    </View>
  );
}
