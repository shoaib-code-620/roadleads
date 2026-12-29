import { Barlow_500Medium, Barlow_600SemiBold, Barlow_700Bold } from '@expo-google-fonts/barlow';
import { BarlowCondensed_700Bold, BarlowCondensed_800ExtraBold } from '@expo-google-fonts/barlow-condensed';
import { useFonts } from 'expo-font';
import { Stack } from 'expo-router';
import { StatusBar } from 'expo-status-bar';

import { colors, font } from '@/components/theme';
import { Toast } from '@/components/toast';
import { AppProvider, useApp } from '@/store/app';

function Navigator() {
  const signedIn = Boolean(useApp().state.user);
  return (
    <Stack screenOptions={{ headerStyle: { backgroundColor: colors.asphalt }, headerTintColor: '#FFFFFF', headerTitleStyle: { fontFamily: font.display, fontSize: 22 }, headerShadowVisible: false }}>
      <Stack.Protected guard={!signedIn}>
        <Stack.Screen name="welcome" options={{ headerShown: false }} />
      </Stack.Protected>
      <Stack.Protected guard={signedIn}>
        <Stack.Screen name="index" options={{ headerShown: false }} />
        <Stack.Screen name="customer" options={{ headerShown: false, title: 'Home' }} />
        <Stack.Screen name="provider" options={{ headerShown: false, title: 'Home' }} />
        <Stack.Screen name="new-request" options={{ title: 'Request help' }} />
        <Stack.Screen name="request/[id]" options={{ title: 'Your request' }} />
        <Stack.Screen name="job/[id]" options={{ title: 'Job' }} />
        <Stack.Screen name="chat/[id]" options={{ title: 'Chat' }} />
        <Stack.Screen name="places" options={{ title: 'Saved places' }} />
        <Stack.Screen name="documents" options={{ title: 'Verification' }} />
        <Stack.Screen name="support" options={{ title: 'Help and safety' }} />
      </Stack.Protected>
    </Stack>
  );
}

export default function RootLayout() {
  const [loaded, error] = useFonts({ Barlow_500Medium, Barlow_600SemiBold, Barlow_700Bold, BarlowCondensed_700Bold, BarlowCondensed_800ExtraBold });
  // If a font cannot load, carry on with the system font instead of showing nothing.
  if (!loaded && !error) return null;

  return (
    <AppProvider>
      <StatusBar style="light" />
      <Navigator />
      <Toast />
    </AppProvider>
  );
}
