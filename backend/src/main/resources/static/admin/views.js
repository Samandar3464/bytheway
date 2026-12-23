import { getBlob, getJson, post } from './api.js';
import {
  actionButton, askReason, card, element, formatTime, pagedList, showPhoto,
} from './ui.js';

const ADMIN = '/api/v1/admin';

const REASONS = {
  NO_SHOW: 'Kelmadi',
  UNSAFE_DRIVING: 'Xavfli haydadi',
  RUDE_BEHAVIOR: "Qo'pol muomala",
  PRICE_CHANGED: "Kelishilgan narxni o'zgartirdi",
  OTHER: 'Boshqa sabab',
};

const person = ({ name, phone }) => `${name}, ${phone}`;

export const views = [
  { title: 'Haydovchi arizalari', open: driverApplications },
  { title: 'Shikoyatlar', open: complaints },
  { title: 'Foydalanuvchilar', open: users },
];

function filter(options, onChange) {
  const select = element('select');
  select.setAttribute('aria-label', 'Holat');
  select.append(...Object.entries(options).map(([value, text]) => {
    const option = element('option', { text });
    option.value = value;
    return option;
  }));
  select.addEventListener('change', onChange);
  return select;
}

function driverApplications() {
  const status = filter(
    { PENDING: 'Kutilmoqda', APPROVED: 'Tasdiqlangan', REJECTED: 'Rad etilgan' },
    () => list.reload(),
  );
  const list = pagedList({
    load: getJson,
    path: () => `${ADMIN}/driver-verifications?status=${status.value}`,
    emptyText: "Bunday ariza yo'q.",
    render: applicationCard,
  });
  return [element('div', { className: 'toolbar' }, status), list.box];
}

function applicationCard({ verification, driver }, reload) {
  const { id, vehicle } = verification;
  const path = `${ADMIN}/driver-verifications/${id}`;
  const document = (text, type) => actionButton(
    text,
    async () => showPhoto(await getBlob(`${path}/documents/${type}`)),
  );
  const decisions = verification.status === 'PENDING'
    ? [
      actionButton('Rad etish', async () => {
        const reason = await askReason({
          title: `${driver.name}: arizani rad etish`,
          label: "Sababi, haydovchi uni ko'radi",
          submit: 'Rad etish',
        });
        if (!reason) return;
        await post(`${path}/reject`, { reason });
        await reload();
      }, 'danger'),
      actionButton('Tasdiqlash', async () => {
        await post(`${path}/approve`);
        await reload();
      }, 'primary'),
    ]
    : [];
  return card(
    person(driver),
    [
      `${vehicle.model}, ${vehicle.color}, ${vehicle.plate}, ${vehicle.seats} o'rin`,
      `Yuborilgan: ${formatTime(verification.submittedAt)}`,
      verification.rejectionReason && `Rad etish sababi: ${verification.rejectionReason}`,
    ],
    document('Guvohnoma', 'DRIVER_LICENSE'),
    document('Texpasport', 'VEHICLE_REGISTRATION'),
    ...decisions,
  );
}

function complaints() {
  const status = filter({ OPEN: 'Ochiq', RESOLVED: 'Yopilgan' }, () => list.reload());
  const list = pagedList({
    load: getJson,
    path: () => `${ADMIN}/complaints?status=${status.value}`,
    emptyText: "Bunday shikoyat yo'q.",
    render: complaintCard,
  });
  return [element('div', { className: 'toolbar' }, status), list.box];
}

function complaintCard(complaint, reload) {
  const actions = complaint.status === 'OPEN'
    ? [
      actionButton('Bloklash', async () => (
        await block(complaint.accused) ? `${complaint.accused.name} bloklandi.` : ''
      ), 'danger'),
      actionButton('Yopish', async () => {
        const resolution = await askReason({
          title: 'Shikoyatni yopish',
          label: 'Qanday qaror qilindi?',
          submit: 'Yopish',
        });
        if (!resolution) return;
        await post(`${ADMIN}/complaints/${complaint.id}/resolve`, { resolution });
        await reload();
      }, 'primary'),
    ]
    : [];
  return card(
    REASONS[complaint.reason],
    [
      complaint.comment,
      `Kim ustidan: ${person(complaint.accused)}`,
      `Kim yozgan: ${person(complaint.author)}`,
      `Vaqti: ${formatTime(complaint.createdAt)}`,
      complaint.resolution && `Qaror: ${complaint.resolution}`,
    ],
    ...actions,
  );
}

function users() {
  const query = element('input');
  query.type = 'search';
  query.maxLength = 100;
  query.placeholder = 'Ism yoki telefon';
  query.setAttribute('aria-label', 'Ism yoki telefon');
  query.addEventListener('change', () => list.reload());
  const list = pagedList({
    load: getJson,
    path: () => `${ADMIN}/users?query=${encodeURIComponent(query.value)}`,
    emptyText: 'Foydalanuvchi topilmadi.',
    render: userCard,
  });
  return [
    element(
      'div',
      { className: 'toolbar' },
      query,
      element('button', { text: 'Qidirish', onClick: () => list.reload() }),
    ),
    list.box,
  ];
}

function userCard(user, reload) {
  const blocked = user.status === 'BLOCKED';
  const actions = [];
  if (blocked) {
    actions.push(actionButton('Blokdan chiqarish', async () => {
      await post(`${ADMIN}/users/${user.id}/unblock`);
      await reload();
    }));
  } else if (user.role !== 'ADMIN') {
    actions.push(actionButton('Bloklash', async () => {
      if (await block(user)) await reload();
    }, 'danger'));
  }
  return card(
    person(user),
    [
      user.role === 'ADMIN' && 'Administrator',
      `Ro'yxatdan o'tgan: ${formatTime(user.createdAt)}`,
      blocked && `Bloklangan (${formatTime(user.blockedAt)}): ${user.blockReason}`,
    ],
    ...actions,
  );
}

/** @returns {Promise<boolean>} administrator fikridan qaytsa, false */
async function block(user) {
  const reason = await askReason({
    title: `${user.name}: bloklash`,
    label: "Sababi. Ochiq safarlari va kelishuvlari ham bekor bo'ladi",
    submit: 'Bloklash',
  });
  if (!reason) return false;
  await post(`${ADMIN}/users/${user.id}/block`, { reason });
  return true;
}
