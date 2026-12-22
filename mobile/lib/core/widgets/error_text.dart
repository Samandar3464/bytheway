import '../../l10n/app_localizations.dart';
import '../network/api_exception.dart';

String errorText(AppLocalizations l10n, Object error) {
  final code = error is ApiException ? error.code : ApiException.unknown;
  return switch (code) {
    ApiException.network => l10n.errorNetwork,
    'PHONE_REQUIRED' => l10n.errorPhoneRequired,
    'USER_BLOCKED' => l10n.errorBlocked,
    'TELEGRAM_FAILED' ||
    'TELEGRAM_TOKEN_INVALID' ||
    'TELEGRAM_TOKEN_USED' => l10n.errorTelegram,
    'DOCUMENT_FORMAT_UNSUPPORTED' => l10n.errorDocumentFormat,
    'VERIFICATION_ALREADY_SUBMITTED' => l10n.errorAlreadySubmitted,
    _ => l10n.errorUnknown,
  };
}
