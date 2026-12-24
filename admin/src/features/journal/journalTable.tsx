import { Badge } from '../../core/ui/Badge';
import { formatTime } from '../../core/ui/format';
import type { Column } from '../../core/ui/PagedTable';
import { PersonLabel } from '../../core/ui/PersonLabel';
import { ActionDetails } from './ActionDetails';
import { ACTIONS, type AdminAction } from './adminAction';

const ACTION: Column<AdminAction> = {
  title: 'Amal',
  render: ({ action }) => <Badge {...ACTIONS[action]} />,
};
const CIRCUMSTANCES: Column<AdminAction>[] = [
  { title: 'Sababi', render: ({ reason }) => reason },
  { title: 'Administrator', render: ({ admin }) => admin.name },
  { title: 'Vaqti', render: ({ createdAt }) => formatTime(createdAt) },
];

export const JOURNAL_COLUMNS: Column<AdminAction>[] = [
  ACTION,
  {
    title: 'Kimga nisbatan',
    render: ({ person }) => (person ? <PersonLabel person={person} /> : 'Ikki tomonga'),
  },
  ...CIRCUMSTANCES,
];

/** Odamning o'z sahifasida uning ismi takrorlanmaydi. */
export const OWN_JOURNAL_COLUMNS: Column<AdminAction>[] = [ACTION, ...CIRCUMSTANCES];

export const journalTable = {
  path: '/api/v1/admin/actions',
  emptyText: "Bunday amal yo'q.",
  idOf: ({ id }: AdminAction) => id,
  details: {
    titleOf: ({ createdAt }: AdminAction) => `Amal, ${formatTime(createdAt)}`,
    render: (action: AdminAction) => <ActionDetails action={action} />,
  },
};
