import { Badge } from '../../core/ui/Badge';
import { formatTime } from '../../core/ui/format';
import type { Column } from '../../core/ui/PagedTable';
import { PersonLabel } from '../../core/ui/PersonLabel';
import { type Complaint, REASONS, STATUSES } from './complaint';
import { ComplaintDetails } from './ComplaintDetails';

export const complaintTable = {
  emptyText: "Bunday shikoyat yo'q.",
  idOf: ({ id }: Complaint) => id,
  details: {
    titleOf: ({ reason }: Complaint) => REASONS[reason],
    render: (complaint: Complaint) => <ComplaintDetails complaint={complaint} />,
  },
  columns: [
    { title: 'Sababi', render: ({ reason }) => <strong>{REASONS[reason]}</strong> },
    { title: 'Kim ustidan', render: ({ accused }) => <PersonLabel person={accused} /> },
    { title: 'Kim yozgan', render: ({ author }) => <PersonLabel person={author} /> },
    { title: 'Vaqti', render: ({ createdAt }) => formatTime(createdAt) },
    { title: 'Holati', render: ({ status }) => <Badge {...STATUSES[status]} /> },
  ] satisfies Column<Complaint>[],
};
