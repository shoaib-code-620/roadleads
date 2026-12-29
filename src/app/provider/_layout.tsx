import { RoleTabs } from '@/components/tabs';

export default function ProviderLayout() {
  return (
    <RoleTabs
      role="provider"
      tabs={[
        { name: 'index', title: 'Jobs', icon: 'briefcase-outline' },
        { name: 'earnings', title: 'Earnings', icon: 'cash-multiple' },
        { name: 'inbox', title: 'Inbox', icon: 'bell-outline' },
        { name: 'account', title: 'Account', icon: 'account-outline' },
      ]}
    />
  );
}
