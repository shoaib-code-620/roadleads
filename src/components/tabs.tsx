import { Tabs } from 'expo-router';
import { View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import type { IconName } from '@/data/categories';
import { useApp } from '@/store/app';
import type { Role } from '@/store/engine';

import { colors, font } from './theme';
import { Icon } from './ui';

export function RoleTabs({ role, tabs }: { role: Role; tabs: { name: string; title: string; icon: IconName; bare?: boolean }[] }) {
  const { bottom } = useSafeAreaInsets();
  const unread = useApp().state.notices.filter((n) => n.role === role && !n.read).length;
  return (
    <Tabs
      screenOptions={{
        headerStyle: { backgroundColor: colors.asphalt },
        headerTintColor: '#FFFFFF',
        headerTitleStyle: { fontFamily: font.display, fontSize: 24 },
        headerShadowVisible: false,
        tabBarActiveTintColor: colors.ink,
        tabBarInactiveTintColor: colors.muted,
        tabBarStyle: { backgroundColor: colors.surface, height: 64 + bottom, paddingTop: 6, paddingBottom: bottom + 6 },
        tabBarIconStyle: { width: 56, height: 30 },
        tabBarLabelStyle: { fontFamily: font.semi, fontSize: 12, lineHeight: 16 },
      }}>
      {tabs.map((t) => (
        <Tabs.Screen
          key={t.name}
          name={t.name}
          options={{
            title: t.title,
            headerShown: !t.bare,
            tabBarIcon: ({ focused }) => (
              <View style={{ width: 56, height: 28, alignItems: 'center', justifyContent: 'center', borderRadius: 999, backgroundColor: focused ? colors.amber : 'transparent' }}>
                <Icon name={t.icon} color={focused ? colors.ink : colors.muted} />
              </View>
            ),
            tabBarBadge: t.name === 'inbox' && unread ? unread : undefined,
          }}
        />
      ))}
    </Tabs>
  );
}
