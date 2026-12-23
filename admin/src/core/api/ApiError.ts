const MESSAGES: Record<string, string> = {
  LOGIN_CODE_INVALID: "Kod noto'g'ri.",
  LOGIN_REQUEST_EXPIRED: 'Kod eskirgan, qaytadan kod oling.',
  TOO_MANY_REQUESTS: "Juda ko'p urinish, birozdan keyin qayta urinib ko'ring.",
  TELEGRAM_BOT_UNAVAILABLE: "Telegram bot hozir ishlamayapti, keyinroq urinib ko'ring.",
  VALIDATION_FAILED: "Yozilgan ma'lumot noto'g'ri.",
  USER_BLOCKED: 'Bu hisob bloklangan.',
  ACCESS_DENIED: 'Bu hisob administrator emas.',
  ADMIN_CANNOT_BE_BLOCKED: "Administratorni bloklab bo'lmaydi.",
  USER_ALREADY_BLOCKED: 'Foydalanuvchi allaqachon bloklangan.',
  COMPLAINT_RESOLVED: 'Shikoyat allaqachon yopilgan.',
  CONCURRENT_CHANGE: "Ma'lumot o'zgargan, qayta urinib ko'ring.",
};

export interface Problem {
  code?: string;
  detail?: string;
}

export class ApiError extends Error {
  readonly status: number;

  constructor(status: number, problem: Problem) {
    super(
      MESSAGES[problem.code ?? ''] ?? problem.detail ?? "Amal bajarilmadi, qayta urinib ko'ring.",
    );
    this.status = status;
  }
}
