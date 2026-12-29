import { router } from 'expo-router';

import { colors } from '@/components/theme';
import { Button, Icon, ListItem, Muted, Screen } from '@/components/ui';
import { useApp } from '@/store/app';
import { DOCUMENTS, verified } from '@/store/engine';

export default function Documents() {
  const { state, dispatch } = useApp();
  return (
    <Screen footer={<Button label="Done" disabled={!verified(state)} onPress={() => router.back()} />}>
      <Muted>Demo: tap each check to mark it approved. No file is uploaded. A real version needs document upload and review by your team.</Muted>
      {DOCUMENTS.map((name) => {
        const done = state.provider.documents.includes(name);
        return (
          <ListItem
            key={name}
            icon="file-document-outline"
            title={name}
            subtitle={done ? 'Approved (demo)' : 'Not submitted'}
            onPress={() => dispatch({ type: 'document', name })}
            right={<Icon name={done ? 'check-circle' : 'circle-outline'} color={done ? colors.go : colors.muted} />}
          />
        );
      })}
    </Screen>
  );
}
