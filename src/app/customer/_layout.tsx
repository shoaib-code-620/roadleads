import { RoleTabs } from '@/components/tabs';

export default function CustomerLayout() {
  return (
    <RoleTabs
      role="customer"
      tabs={[
        { name: 'index', title: 'Home', icon: 'home-outline', bare: true },
        { name: 'activity', title: 'Activity', icon: 'history' },
        { name: 'inbox', title: 'Inbox', icon: 'bell-outline' },
        { name: 'account', title: 'Account', icon: 'account-outline' },
      ]}
    />
  );
}
