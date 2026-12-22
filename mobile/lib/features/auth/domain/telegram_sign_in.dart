/// Telegram ilovasi orqali ID token oladi.
abstract interface class TelegramSignIn {
  /// Foydalanuvchi bekor qilsa, `null` qaytadi.
  Future<String?> requestIdToken();
}
