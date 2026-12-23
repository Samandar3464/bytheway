import { isSignedIn, signIn, signOut, telegramClientId, whenSessionEnds } from './api.js';
import { element } from './ui.js';
import { views } from './views.js';

const byId = (id) => document.getElementById(id);

function showLogin(message = '') {
  byId('panel').hidden = true;
  byId('login').hidden = false;
  byId('login-error').textContent = message;
}

function openView(view) {
  for (const tab of byId('tabs').children) {
    tab.toggleAttribute('aria-current', tab.textContent === view.title);
  }
  byId('content').replaceChildren(...view.open());
}

function showPanel() {
  byId('login').hidden = true;
  byId('panel').hidden = false;
  byId('tabs').replaceChildren(
    ...views.map((view) => element('button', { text: view.title, onClick: () => openView(view) })),
  );
  openView(views[0]);
}

/** Client ID oldindan olinadi: bosishdan keyin kutilsa, brauzer oynani to'sib qo'yadi. */
async function prepareLogin() {
  const button = byId('login-button');
  button.disabled = true;
  let clientId;
  try {
    clientId = await telegramClientId();
  } catch (error) {
    showLogin(error.message);
    return;
  }
  button.disabled = false;
  button.addEventListener('click', () => {
    if (!window.Telegram?.Login) {
      showLogin('Telegram skripti yuklanmadi. Sahifani yangilang.');
      return;
    }
    window.Telegram.Login.auth(
      { client_id: clientId, scope: ['profile', 'phone'], lang: 'uz' },
      finishLogin,
    );
  });
}

async function finishLogin(result) {
  if (result.error) {
    showLogin(result.error === 'popup_closed' ? '' : 'Telegram orqali kirib bo\'lmadi.');
    return;
  }
  try {
    await signIn(result.id_token);
    showPanel();
  } catch (error) {
    showLogin(error.message);
  }
}

whenSessionEnds(() => showLogin('Qaytadan kiring.'));
byId('logout').addEventListener('click', () => {
  signOut().catch((error) => showLogin(error.message));
  showLogin();
});

prepareLogin();
if (isSignedIn()) {
  showPanel();
} else {
  showLogin();
}
