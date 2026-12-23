import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/rating_summary.dart';

/// "★ 4,7 (12)".
String ratingText(AppLocalizations l10n, RatingSummary? rating) =>
    rating == null
    ? l10n.noRating
    : '★ ${NumberFormat('0.0', 'ru').format(rating.average)} (${rating.count})';
