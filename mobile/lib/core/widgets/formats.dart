import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

String formatPrice(AppLocalizations l10n, int sum) =>
    l10n.priceSum(NumberFormat.decimalPattern('ru').format(sum));

String formatTime(DateTime time) =>
    DateFormat('dd.MM, HH:mm').format(time.toLocal());
