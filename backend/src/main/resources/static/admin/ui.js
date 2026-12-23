/** Matn doim textContent orqali qo'yiladi: ism va izohni foydalanuvchi yozadi. */
export function element(tag, { text, className, onClick } = {}, ...children) {
  const node = document.createElement(tag);
  if (text !== undefined) node.textContent = text;
  if (className) node.className = className;
  if (onClick) node.addEventListener('click', onClick);
  node.append(...children);
  return node;
}

export const card = (title, lines, ...actions) => element(
  'article',
  { className: 'card' },
  element('h2', { text: title }),
  ...lines.filter(Boolean).map((text) => element('p', { text })),
  element('div', { className: 'actions' }, ...actions),
);

/**
 * Amal tugaguncha tugma o'chiq turadi. Xato yoki amal qaytargan xabar shu
 * kartaning o'zida ko'rinadi.
 */
export function actionButton(text, action, className) {
  const button = element('button', { text, className });
  button.addEventListener('click', async () => {
    const box = button.closest('.card');
    box?.querySelector('.outcome')?.remove();
    button.disabled = true;
    try {
      const message = await action();
      if (message) box?.append(element('p', { text: message, className: 'outcome' }));
    } catch (error) {
      box?.append(element('p', { text: error.message, className: 'outcome error' }));
    } finally {
      button.disabled = false;
    }
  });
  return button;
}

export const formatTime = (instant) => new Date(instant).toLocaleString('ru-RU', {
  dateStyle: 'short',
  timeStyle: 'short',
});

/** @returns {Promise<string|null>} bekor qilinsa, null */
export function askReason({ title, label, submit }) {
  const dialog = document.getElementById('reason-dialog');
  const field = document.getElementById('reason-text');
  document.getElementById('reason-title').textContent = title;
  document.getElementById('reason-label').textContent = label;
  document.getElementById('reason-submit').textContent = submit;
  field.value = '';
  dialog.returnValue = '';
  dialog.showModal();
  return new Promise((resolve) => {
    dialog.addEventListener('close', () => {
      const text = field.value.trim();
      resolve(dialog.returnValue === 'ok' && text ? text : null);
    }, { once: true });
  });
}

export function showPhoto(blob) {
  const dialog = document.getElementById('photo-dialog');
  const photo = document.getElementById('photo');
  const url = URL.createObjectURL(blob);
  photo.src = url;
  dialog.addEventListener('close', () => {
    photo.removeAttribute('src');
    URL.revokeObjectURL(url);
  }, { once: true });
  dialog.showModal();
}

/**
 * Sahifalangan ro'yxat: yuklanmoqda, bo'sh, xato va ma'lumot holatlari bilan.
 * `path` sahifa parametrlarisiz, unda kamida bitta parametr bo'ladi.
 */
export function pagedList({ load, path, emptyText, render }) {
  const box = element('section', { className: 'list' });

  async function show(page) {
    box.replaceChildren(element('p', { text: 'Yuklanmoqda…', className: 'muted' }));
    let found;
    try {
      found = await load(`${path()}&page=${page}`);
    } catch (error) {
      box.replaceChildren(
        element('p', { text: error.message, className: 'error' }),
        element('button', { text: 'Qayta urinish', onClick: () => show(page) }),
      );
      return;
    }
    if (found.items.length === 0 && page > 0) {
      await show(page - 1);
      return;
    }
    if (found.items.length === 0) {
      box.replaceChildren(element('p', { text: emptyText, className: 'muted' }));
      return;
    }
    box.replaceChildren(
      ...found.items.map((item) => render(item, () => show(page))),
      pager(found, show),
    );
  }

  show(0);
  return { box, reload: () => show(0) };
}

function pager({ page, size, total }, show) {
  const pages = Math.ceil(total / size);
  const previous = element('button', { text: 'Oldingi', onClick: () => show(page - 1) });
  const next = element('button', { text: 'Keyingi', onClick: () => show(page + 1) });
  previous.disabled = page === 0;
  next.disabled = page + 1 >= pages;
  const position = element('span', { text: `${page + 1} / ${pages}, jami ${total}`, className: 'muted' });
  const row = element('div', { className: 'toolbar' }, previous, position, next);
  row.hidden = pages <= 1;
  return row;
}
