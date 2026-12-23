import '../../../core/map/navigator_link.dart';
import '../../../core/widgets/formats.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/booking.dart';

/// Yaqinlariga yuboriladigan matn. Telefon raqami qo'shilmaydi: u faqat
/// kelishgan ikki tomonga ko'rinadi.
String rideSummary(AppLocalizations l10n, Booking booking) {
  final vehicle = booking.vehicle;
  return [
    l10n.shareIntro,
    booking.iAmDriver
        ? l10n.sharePassenger(booking.counterpartName)
        : l10n.shareDriver(booking.counterpartName),
    l10n.shareVehicle('${vehicle.model}, ${vehicle.color}, ${vehicle.plate}'),
    l10n.sharePickupTime(formatTime(booking.pickupAt)),
    l10n.shareRoute('${yandexMapsRouteLink(booking.pickup, booking.dropoff)}'),
  ].join('\n');
}
