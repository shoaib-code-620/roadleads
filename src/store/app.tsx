// Connects the rules in engine.ts to React and saves state on the device.
import AsyncStorage from '@react-native-async-storage/async-storage';
import { createContext, ReactNode, useCallback, useContext, useEffect, useState } from 'react';

import { Action, initialState, reduce, State } from './engine';

const KEY = 'roadleads.state.v1';
type Store = { state: State; dispatch: (action: Action) => void };
const Context = createContext<Store | null>(null);

export function AppProvider({ children }: { children: ReactNode }) {
  const [state, setState] = useState<State | null>(null);

  useEffect(() => {
    AsyncStorage.getItem(KEY)
      .then((saved) => setState(saved ? { ...initialState, ...JSON.parse(saved) } : initialState))
      .catch(() => setState(initialState));
    const timer = setInterval(() => {
      const now = Date.now();
      setState((s) => s && reduce(s, { type: 'tick' }, now));
    }, 1000);
    return () => clearInterval(timer);
  }, []);

  useEffect(() => {
    if (state) AsyncStorage.setItem(KEY, JSON.stringify(state)).catch(() => {});
  }, [state]);

  // Stable identity, so screens can safely depend on it in effects.
  const dispatch = useCallback((action: Action) => {
    const now = Date.now();
    setState((s) => s && reduce(s, action, now));
  }, []);

  if (!state) return null;

  return <Context.Provider value={{ state, dispatch }}>{children}</Context.Provider>;
}

export function useApp() {
  const store = useContext(Context);
  if (!store) throw new Error('useApp must be used inside AppProvider');
  return store;
}
