interface TelegramResult {
  id_token?: string;
  error?: string;
}

interface TelegramLogin {
  auth(
    options: { client_id: number; scope: string[]; lang: string },
    callback: (result: TelegramResult) => void,
  ): void;
}

declare global {
  interface Window {
    Telegram?: { Login?: TelegramLogin };
  }
}

/**
 * Telegram oynasini ochadi. Bosish ichida, kutishsiz chaqirilishi shart, aks holda brauzer
 * oynani to'sadi.
 *
 * @returns ID token; oyna yopib qo'yilsa, null
 */
export function askTelegram(clientId: number): Promise<string | null> {
  return new Promise((resolve, reject) => {
    const login = window.Telegram?.Login;
    if (!login) {
      reject(new Error('Telegram skripti yuklanmadi. Sahifani yangilang.'));
      return;
    }
    login.auth({ client_id: clientId, scope: ['profile', 'phone'], lang: 'uz' }, (result) => {
      if (result.id_token) resolve(result.id_token);
      else if (result.error === 'popup_closed') resolve(null);
      else reject(new Error("Telegram orqali kirib bo'lmadi."));
    });
  });
}
