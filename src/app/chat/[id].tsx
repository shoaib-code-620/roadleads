import { useLocalSearchParams } from 'expo-router';
import { useState } from 'react';
import { View } from 'react-native';

import { Appear } from '@/components/motion';
import { colors, radius, space } from '@/components/theme';
import { Body, Button, Chip, Empty, Field, Muted, Row, Screen } from '@/components/ui';
import { useApp } from '@/store/app';
import { isActive } from '@/store/engine';

export default function Chat() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { state, dispatch } = useApp();
  const [text, setText] = useState('');
  const request = state.requests.find((r) => r.id === id);

  if (!request) return <Screen><Empty icon="chat-remove-outline" title="Chat not found" hint="Go back and open it from your job." /></Screen>;

  const me = request.owner === 'me' ? 'customer' : 'provider';
  const quick = me === 'customer' ? ['Where are you?', 'I am waiting outside'] : ['I am on my way', 'I am outside'];
  const send = (message: string) => {
    dispatch({ type: 'message', id, from: me, text: message });
    setText('');
  };

  return (
      <Screen
        footer={
          isActive(request) ? (
            <>
              <Row style={{ flexWrap: 'wrap', gap: space.s }}>
                {quick.map((q) => (
                  <Chip key={q} label={q} selected={false} onPress={() => send(q)} />
                ))}
              </Row>
              <Field label="Message" value={text} onChangeText={setText} onSubmitEditing={() => send(text)} returnKeyType="send" />
              <Button label="Send" disabled={!text.trim()} onPress={() => send(text)} />
            </>
          ) : (
            <Muted>This job is over, so the chat is closed.</Muted>
          )
        }>
        {request.messages.length === 0 && <Empty icon="chat-outline" title="No messages yet" hint="Say where to meet or what you see." />}
        {request.messages.map((m) => (
          <Appear key={m.id} style={{ alignSelf: m.from === me ? 'flex-end' : 'flex-start', maxWidth: '80%' }}>
            <View style={{ backgroundColor: m.from === me ? colors.asphalt : colors.surface, borderRadius: radius.m, borderBottomRightRadius: m.from === me ? 4 : radius.m, borderBottomLeftRadius: m.from === me ? radius.m : 4, padding: space.m }}>
              <Body style={m.from === me && { color: '#FFFFFF' }}>{m.text}</Body>
              <Muted style={{ fontSize: 11, color: colors.faint }}>{new Date(m.at).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}</Muted>
            </View>
          </Appear>
        ))}
      </Screen>
  );
}
