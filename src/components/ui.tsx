import { MaterialCommunityIcons } from '@expo/vector-icons';
import { ReactNode } from 'react';
import { KeyboardAvoidingView, ScrollView, StyleProp, StyleSheet, Text, TextInput, TextInputProps, TextStyle, View, ViewStyle } from 'react-native';

import { useSafeAreaInsets } from 'react-native-safe-area-context';

import type { IconName } from '@/data/categories';

import { PressableScale } from './motion';
import { colors, font, radius, shadow, space } from './theme';

export function Screen({ children, footer, header }: { children: ReactNode; footer?: ReactNode; header?: ReactNode }) {
  const { top } = useSafeAreaInsets();
  return (
    // Android no longer resizes the window for the keyboard, so make room for it here.
    // The offset is the height of the header above the screen.
    <KeyboardAvoidingView style={styles.screen} behavior="padding" keyboardVerticalOffset={header ? 0 : top + 56}>
      <ScrollView keyboardShouldPersistTaps="handled" showsVerticalScrollIndicator={false}>
        {header}
        <View style={styles.content}>{children}</View>
      </ScrollView>
      {footer && <View style={styles.footer}>{footer}</View>}
    </KeyboardAvoidingView>
  );
}

type TextProps = { children: ReactNode; style?: StyleProp<TextStyle> };
export const Hero = ({ children, style }: TextProps) => <Text style={[styles.hero, style]}>{children}</Text>;
export const Price = ({ children, style }: TextProps) => <Text style={[styles.price, style]}>{children}</Text>;
export const Heading = ({ children, style }: TextProps) => <Text style={[styles.heading, style]}>{children}</Text>;
export const Body = ({ children, style }: TextProps) => <Text style={[styles.body, style]}>{children}</Text>;
export const Strong = ({ children, style }: TextProps) => <Text style={[styles.body, { fontFamily: font.bold, fontSize: 16 }, style]}>{children}</Text>;
export const Muted = ({ children, style }: TextProps) => <Text style={[styles.muted, style]}>{children}</Text>;

export function Icon({ name, size = 22, color = colors.ink }: { name: IconName; size?: number; color?: string }) {
  return <MaterialCommunityIcons name={name} size={size} color={color} />;
}

export function IconTile({ name, size = 48, tint = colors.amberSoft, color = colors.ink }: { name: IconName; size?: number; tint?: string; color?: string }) {
  return (
    <View style={{ width: size, height: size, borderRadius: size * 0.32, backgroundColor: tint, alignItems: 'center', justifyContent: 'center' }}>
      <Icon name={name} size={size * 0.55} color={color} />
    </View>
  );
}

const AVATARS = ['#1F5FBF', '#11734B', '#8E44AD', '#B5530F'];
export function Avatar({ name, size = 48 }: { name: string; size?: number }) {
  const initials = name.split(/\s+/).slice(0, 2).map((w) => w[0]).join('').toUpperCase();
  return (
    <View style={{ width: size, height: size, borderRadius: size / 2, backgroundColor: AVATARS[name.length % AVATARS.length], alignItems: 'center', justifyContent: 'center' }}>
      <Text style={{ color: '#FFFFFF', fontFamily: font.display, fontSize: size * 0.4 }}>{initials}</Text>
    </View>
  );
}

export function Tag({ label, icon, tint = colors.ground, color = colors.ink }: { label: string; icon?: IconName; tint?: string; color?: string }) {
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: 4, backgroundColor: tint, borderRadius: radius.pill, paddingHorizontal: 10, paddingVertical: 4, alignSelf: 'flex-start' }}>
      {icon && <Icon name={icon} size={14} color={color} />}
      <Text style={{ fontFamily: font.semi, fontSize: 13, color }}>{label}</Text>
    </View>
  );
}

export function Card({ children, onPress, style, label }: { children: ReactNode; onPress?: () => void; style?: StyleProp<ViewStyle>; label?: string }) {
  if (!onPress) return <View style={[styles.card, style]}>{children}</View>;
  return (
    <PressableScale accessibilityRole="button" accessibilityLabel={label} onPress={onPress} style={[styles.card, style]}>
      {children}
    </PressableScale>
  );
}

export function Row({ children, style }: { children: ReactNode; style?: StyleProp<ViewStyle> }) {
  return <View style={[styles.row, style]}>{children}</View>;
}

export function ListItem({ icon, title, subtitle, onPress, right }: { icon: IconName; title: string; subtitle?: string; onPress?: () => void; right?: ReactNode }) {
  return (
    <Card onPress={onPress}>
      <Row>
        <IconTile name={icon} size={44} />
        <View style={{ flex: 1 }}>
          <Strong>{title}</Strong>
          {subtitle ? <Muted>{subtitle}</Muted> : null}
        </View>
        {right ?? (onPress ? <Icon name="chevron-right" color={colors.faint} /> : null)}
      </Row>
    </Card>
  );
}

type ButtonKind = 'primary' | 'secondary' | 'danger' | 'dark';

export function Button({ label, onPress, kind = 'primary', disabled, icon, style }: { label: string; onPress: () => void; kind?: ButtonKind; disabled?: boolean; icon?: IconName; style?: StyleProp<ViewStyle> }) {
  const color = kind === 'danger' ? colors.stop : kind === 'dark' ? '#FFFFFF' : colors.ink;
  return (
    <PressableScale accessibilityRole="button" accessibilityState={{ disabled }} disabled={disabled} onPress={onPress} style={[styles.button, styles[kind], disabled && styles.disabled, style]}>
      {icon && <Icon name={icon} size={20} color={disabled ? colors.muted : color} />}
      <Text style={[styles.buttonText, { color: disabled ? colors.muted : color }]}>{label}</Text>
    </PressableScale>
  );
}

export function Chip({ label, selected, onPress, icon }: { label: string; selected: boolean; onPress: () => void; icon?: IconName }) {
  return (
    <PressableScale accessibilityRole="button" accessibilityState={{ selected }} onPress={onPress} style={[styles.chip, selected && styles.chipOn]}>
      {icon && <Icon name={icon} size={16} color={selected ? colors.amber : colors.ink} />}
      <Text style={[styles.chipText, selected && { color: '#FFFFFF' }]}>{label}</Text>
    </PressableScale>
  );
}

export function Field({ label, style, ...props }: TextInputProps & { label: string }) {
  return (
    <View style={{ gap: 6 }}>
      <Muted style={{ fontFamily: font.semi }}>{label}</Muted>
      <TextInput accessibilityLabel={label} placeholderTextColor={colors.faint} style={[styles.input, props.multiline && { minHeight: 88, textAlignVertical: 'top' }, style]} {...props} />
    </View>
  );
}

export function Empty({ icon, title, hint }: { icon: IconName; title: string; hint: string }) {
  return (
    <View style={styles.empty}>
      <IconTile name={icon} size={72} tint={colors.surface} color={colors.faint} />
      <Heading>{title}</Heading>
      <Muted style={{ textAlign: 'center', maxWidth: 260 }}>{hint}</Muted>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.ground },
  content: { padding: space.l, gap: space.m, width: '100%', maxWidth: 520, alignSelf: 'center', paddingBottom: space.xxl },
  footer: { padding: space.l, gap: space.s, backgroundColor: colors.surface, borderTopLeftRadius: radius.l, borderTopRightRadius: radius.l, width: '100%', maxWidth: 520, alignSelf: 'center', ...shadow },
  hero: { fontFamily: font.poster, fontSize: 36, lineHeight: 38, color: colors.ink },
  price: { fontFamily: font.poster, fontSize: 34, lineHeight: 38, color: colors.ink, fontVariant: ['tabular-nums'] },
  heading: { fontFamily: font.display, fontSize: 22, lineHeight: 26, color: colors.ink },
  body: { fontFamily: font.regular, fontSize: 15, lineHeight: 21, color: colors.ink },
  muted: { fontFamily: font.regular, fontSize: 13.5, lineHeight: 18, color: colors.muted },
  card: { backgroundColor: colors.surface, borderRadius: radius.m, padding: space.l, gap: space.m },
  row: { flexDirection: 'row', alignItems: 'center', gap: space.m },
  button: { flexDirection: 'row', gap: space.s, minHeight: 54, borderRadius: radius.m, paddingHorizontal: space.l, alignItems: 'center', justifyContent: 'center' },
  primary: { backgroundColor: colors.amber },
  secondary: { backgroundColor: colors.surface, borderWidth: 1.5, borderColor: colors.line },
  danger: { backgroundColor: colors.stopSoft },
  dark: { backgroundColor: colors.asphalt },
  buttonText: { fontFamily: font.bold, fontSize: 16 },
  disabled: { backgroundColor: colors.line, borderColor: colors.line },
  chip: { flexDirection: 'row', gap: 6, alignItems: 'center', borderRadius: radius.pill, borderWidth: 1.5, borderColor: colors.line, backgroundColor: colors.surface, paddingHorizontal: 15, paddingVertical: 9 },
  chipOn: { backgroundColor: colors.asphalt, borderColor: colors.asphalt },
  chipText: { fontFamily: font.semi, fontSize: 14, color: colors.ink },
  input: { fontFamily: font.regular, backgroundColor: colors.surface, borderColor: colors.line, borderWidth: 1.5, borderRadius: radius.m, padding: 15, fontSize: 16, color: colors.ink },
  empty: { alignItems: 'center', gap: space.s, paddingVertical: space.xl },
});
