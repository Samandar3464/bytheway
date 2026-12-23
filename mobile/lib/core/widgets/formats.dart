import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

final _uzbekPhone = RegExp(r'^(\+998)(\d{2})(\d{3})(\d{2})(\d{2})$');

String formatPrice(AppLocalizations l10n, int sum) =>
    l10n.priceSum(NumberFormat.decimalPattern('ru').format(sum));

String formatTime(DateTime time) =>
    DateFormat('dd.MM, HH:mm').format(time.toLocal());

String formatDate(DateTime date) => DateFormat('dd.MM.yyyy').format(date);

/// "+998 90 123 45 67". Boshqa davlat raqami o'zgarmaydi.
String formatPhone(String phone) {
  final match = _uzbekPhone.firstMatch(phone);
  return match == null ? phone : match.groups([1, 2, 3, 4, 5]).join(' ');
}
