import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ru'),
    Locale('uz'),
  ];

  /// No description provided for @loginTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lingizga hamroh toping'**
  String get loginTitle;

  /// No description provided for @loginHint.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqamingiz Telegram orqali tasdiqlanadi'**
  String get loginHint;

  /// No description provided for @logout.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get logout;

  /// No description provided for @retry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get retry;

  /// No description provided for @save.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In uz, this message translates to:
  /// **'Saqlandi'**
  String get saved;

  /// No description provided for @profile.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @phone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon'**
  String get phone;

  /// No description provided for @language.
  ///
  /// In uz, this message translates to:
  /// **'Til'**
  String get language;

  /// No description provided for @becomeDriver.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi bo\'lish'**
  String get becomeDriver;

  /// No description provided for @driverApplication.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi arizasi'**
  String get driverApplication;

  /// No description provided for @vehicleModel.
  ///
  /// In uz, this message translates to:
  /// **'Mashina modeli'**
  String get vehicleModel;

  /// No description provided for @vehiclePlate.
  ///
  /// In uz, this message translates to:
  /// **'Davlat raqami'**
  String get vehiclePlate;

  /// No description provided for @vehicleColor.
  ///
  /// In uz, this message translates to:
  /// **'Rangi'**
  String get vehicleColor;

  /// No description provided for @vehicleSeats.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchi o\'rinlari'**
  String get vehicleSeats;

  /// No description provided for @driverLicense.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchilik guvohnomasi'**
  String get driverLicense;

  /// No description provided for @vehicleRegistration.
  ///
  /// In uz, this message translates to:
  /// **'Texnik pasport'**
  String get vehicleRegistration;

  /// No description provided for @photoSelected.
  ///
  /// In uz, this message translates to:
  /// **'Rasm tanlandi'**
  String get photoSelected;

  /// No description provided for @photoRequired.
  ///
  /// In uz, this message translates to:
  /// **'Rasm tanlang'**
  String get photoRequired;

  /// No description provided for @takePhoto.
  ///
  /// In uz, this message translates to:
  /// **'Suratga olish'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In uz, this message translates to:
  /// **'Galereyadan tanlash'**
  String get chooseFromGallery;

  /// No description provided for @submit.
  ///
  /// In uz, this message translates to:
  /// **'Yuborish'**
  String get submit;

  /// No description provided for @statusPending.
  ///
  /// In uz, this message translates to:
  /// **'Arizangiz tekshirilmoqda'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In uz, this message translates to:
  /// **'Siz haydovchi sifatida tasdiqlangansiz'**
  String get statusApproved;

  /// No description provided for @statusRejected.
  ///
  /// In uz, this message translates to:
  /// **'Ariza rad etildi'**
  String get statusRejected;

  /// No description provided for @fieldRequired.
  ///
  /// In uz, this message translates to:
  /// **'To\'ldirilishi kerak'**
  String get fieldRequired;

  /// No description provided for @plateInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Raqam noto\'g\'ri'**
  String get plateInvalid;

  /// No description provided for @errorNetwork.
  ///
  /// In uz, this message translates to:
  /// **'Internet aloqasi yo\'q'**
  String get errorNetwork;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In uz, this message translates to:
  /// **'Juda ko\'p urinish. Birozdan keyin qayta urinib ko\'ring'**
  String get errorTooManyRequests;

  /// No description provided for @errorUnknown.
  ///
  /// In uz, this message translates to:
  /// **'Xatolik yuz berdi, qayta urinib ko\'ring'**
  String get errorUnknown;

  /// No description provided for @errorBlocked.
  ///
  /// In uz, this message translates to:
  /// **'Hisobingiz bloklangan'**
  String get errorBlocked;

  /// No description provided for @errorDocumentFormat.
  ///
  /// In uz, this message translates to:
  /// **'Faqat JPEG yoki PNG rasm yuboring'**
  String get errorDocumentFormat;

  /// No description provided for @errorAlreadySubmitted.
  ///
  /// In uz, this message translates to:
  /// **'Ariza allaqachon yuborilgan'**
  String get errorAlreadySubmitted;

  /// No description provided for @passenger.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchi'**
  String get passenger;

  /// No description provided for @driver.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi'**
  String get driver;

  /// No description provided for @myRequests.
  ///
  /// In uz, this message translates to:
  /// **'E\'lonlarim'**
  String get myRequests;

  /// No description provided for @noRequests.
  ///
  /// In uz, this message translates to:
  /// **'Hali e\'lon yo\'q'**
  String get noRequests;

  /// No description provided for @noRequestsHint.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'nalishingizni kiriting, mos haydovchilarni ko\'rasiz'**
  String get noRequestsHint;

  /// No description provided for @findDriver.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi topish'**
  String get findDriver;

  /// No description provided for @search.
  ///
  /// In uz, this message translates to:
  /// **'Qidirish'**
  String get search;

  /// No description provided for @matchingDrivers.
  ///
  /// In uz, this message translates to:
  /// **'Mos haydovchilar'**
  String get matchingDrivers;

  /// No description provided for @noMatches.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha mos haydovchi yo\'q'**
  String get noMatches;

  /// No description provided for @pickupTime.
  ///
  /// In uz, this message translates to:
  /// **'Sizga taxminan {time} da yetib keladi'**
  String pickupTime(String time);

  /// No description provided for @walkDistance.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lidan uzoqligi: chiqishda {pickup} m, tushishda {dropoff} m'**
  String walkDistance(int pickup, int dropoff);

  /// No description provided for @myTrips.
  ///
  /// In uz, this message translates to:
  /// **'Safarlarim'**
  String get myTrips;

  /// No description provided for @noTrips.
  ///
  /// In uz, this message translates to:
  /// **'Hali safar e\'lon qilmagansiz'**
  String get noTrips;

  /// No description provided for @publishTrip.
  ///
  /// In uz, this message translates to:
  /// **'Safar e\'lon qilish'**
  String get publishTrip;

  /// No description provided for @publish.
  ///
  /// In uz, this message translates to:
  /// **'E\'lon qilish'**
  String get publish;

  /// No description provided for @driverApprovalNeeded.
  ///
  /// In uz, this message translates to:
  /// **'Safar e\'lon qilish uchun haydovchi arizangiz tasdiqlanishi kerak'**
  String get driverApprovalNeeded;

  /// No description provided for @startPoint.
  ///
  /// In uz, this message translates to:
  /// **'Boshlanish nuqtasi'**
  String get startPoint;

  /// No description provided for @endPoint.
  ///
  /// In uz, this message translates to:
  /// **'Tugash nuqtasi'**
  String get endPoint;

  /// No description provided for @pickupPoint.
  ///
  /// In uz, this message translates to:
  /// **'Qayerdan'**
  String get pickupPoint;

  /// No description provided for @dropoffPoint.
  ///
  /// In uz, this message translates to:
  /// **'Qayerga'**
  String get dropoffPoint;

  /// No description provided for @choosePoint.
  ///
  /// In uz, this message translates to:
  /// **'Shu joyni tanlash'**
  String get choosePoint;

  /// No description provided for @pointNotChosen.
  ///
  /// In uz, this message translates to:
  /// **'Xaritadan tanlang'**
  String get pointNotChosen;

  /// No description provided for @pointRequired.
  ///
  /// In uz, this message translates to:
  /// **'Nuqtani tanlang'**
  String get pointRequired;

  /// No description provided for @departAt.
  ///
  /// In uz, this message translates to:
  /// **'Jo\'nash vaqti'**
  String get departAt;

  /// No description provided for @freeSeats.
  ///
  /// In uz, this message translates to:
  /// **'Bo\'sh o\'rinlar'**
  String get freeSeats;

  /// No description provided for @people.
  ///
  /// In uz, this message translates to:
  /// **'Necha kishi'**
  String get people;

  /// No description provided for @pricePerPerson.
  ///
  /// In uz, this message translates to:
  /// **'Kishi boshiga narx, so\'m'**
  String get pricePerPerson;

  /// No description provided for @priceSum.
  ///
  /// In uz, this message translates to:
  /// **'{amount} so\'m'**
  String priceSum(String amount);

  /// No description provided for @seatsCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta o\'rin'**
  String seatsCount(int count);

  /// No description provided for @peopleCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} kishi'**
  String peopleCount(int count);

  /// No description provided for @radiusValue.
  ///
  /// In uz, this message translates to:
  /// **'Radius: {km} km'**
  String radiusValue(double km);

  /// No description provided for @radiusHint.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lingizdan shu masofagacha bo\'lgan yo\'lovchilar sizni ko\'radi'**
  String get radiusHint;

  /// No description provided for @saveTemplate.
  ///
  /// In uz, this message translates to:
  /// **'Shablon qilib saqlash'**
  String get saveTemplate;

  /// No description provided for @templateName.
  ///
  /// In uz, this message translates to:
  /// **'Shablon nomi'**
  String get templateName;

  /// No description provided for @back.
  ///
  /// In uz, this message translates to:
  /// **'Orqaga'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get cancel;

  /// No description provided for @cancelled.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilingan'**
  String get cancelled;

  /// No description provided for @tripPlanned.
  ///
  /// In uz, this message translates to:
  /// **'Rejalangan'**
  String get tripPlanned;

  /// No description provided for @tripActive.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lda'**
  String get tripActive;

  /// No description provided for @tripCompleted.
  ///
  /// In uz, this message translates to:
  /// **'Yakunlangan'**
  String get tripCompleted;

  /// No description provided for @requestOpen.
  ///
  /// In uz, this message translates to:
  /// **'Faol'**
  String get requestOpen;

  /// No description provided for @requestMatched.
  ///
  /// In uz, this message translates to:
  /// **'Kelishilgan'**
  String get requestMatched;

  /// No description provided for @requestExpired.
  ///
  /// In uz, this message translates to:
  /// **'Muddati tugagan'**
  String get requestExpired;

  /// No description provided for @mapTerms.
  ///
  /// In uz, this message translates to:
  /// **'Yandex Xaritalar shartlari'**
  String get mapTerms;

  /// No description provided for @errorDepartureInPast.
  ///
  /// In uz, this message translates to:
  /// **'Jo\'nash vaqti o\'tib ketgan'**
  String get errorDepartureInPast;

  /// No description provided for @errorRouteNotFound.
  ///
  /// In uz, this message translates to:
  /// **'Bu ikki nuqta orasida mashina yo\'li topilmadi'**
  String get errorRouteNotFound;

  /// No description provided for @errorRoutingUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Marshrut hisobi vaqtincha ishlamayapti, birozdan keyin urinib ko\'ring'**
  String get errorRoutingUnavailable;

  /// No description provided for @errorSamePoints.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish va tushish nuqtasi bir xil bo\'lmasligi kerak'**
  String get errorSamePoints;

  /// No description provided for @errorListingClosed.
  ///
  /// In uz, this message translates to:
  /// **'E\'lon allaqachon yopilgan'**
  String get errorListingClosed;

  /// No description provided for @negotiations.
  ///
  /// In uz, this message translates to:
  /// **'Kelishuv'**
  String get negotiations;

  /// No description provided for @offers.
  ///
  /// In uz, this message translates to:
  /// **'Takliflar'**
  String get offers;

  /// No description provided for @bookings.
  ///
  /// In uz, this message translates to:
  /// **'Kelishilgan'**
  String get bookings;

  /// No description provided for @noOffers.
  ///
  /// In uz, this message translates to:
  /// **'Hali taklif yo\'q'**
  String get noOffers;

  /// No description provided for @noBookings.
  ///
  /// In uz, this message translates to:
  /// **'Hali kelishilgan safar yo\'q'**
  String get noBookings;

  /// No description provided for @offerPrice.
  ///
  /// In uz, this message translates to:
  /// **'Narx taklif qilish'**
  String get offerPrice;

  /// No description provided for @offerSent.
  ///
  /// In uz, this message translates to:
  /// **'Taklif yuborildi'**
  String get offerSent;

  /// No description provided for @offerAwaitsYou.
  ///
  /// In uz, this message translates to:
  /// **'Javobingiz kutilmoqda, {time} gacha'**
  String offerAwaitsYou(String time);

  /// No description provided for @offerAwaitsThem.
  ///
  /// In uz, this message translates to:
  /// **'Javob kutilmoqda, {time} gacha'**
  String offerAwaitsThem(String time);

  /// No description provided for @offerAccepted.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilingan'**
  String get offerAccepted;

  /// No description provided for @offerRejected.
  ///
  /// In uz, this message translates to:
  /// **'Rad etilgan'**
  String get offerRejected;

  /// No description provided for @offerCountered.
  ///
  /// In uz, this message translates to:
  /// **'O\'rniga yangi narx yozilgan'**
  String get offerCountered;

  /// No description provided for @accept.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilish'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In uz, this message translates to:
  /// **'Rad etish'**
  String get reject;

  /// No description provided for @ownPrice.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa narx'**
  String get ownPrice;

  /// No description provided for @bookingNoShow.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchi kelmadi'**
  String get bookingNoShow;

  /// No description provided for @cancelBookingQuestion.
  ///
  /// In uz, this message translates to:
  /// **'Kelishuv bekor qilinsinmi?'**
  String get cancelBookingQuestion;

  /// No description provided for @cancelBookingHint.
  ///
  /// In uz, this message translates to:
  /// **'Uni qaytarib bo\'lmaydi'**
  String get cancelBookingHint;

  /// No description provided for @cancelTripQuestion.
  ///
  /// In uz, this message translates to:
  /// **'Safar bekor qilinsinmi?'**
  String get cancelTripQuestion;

  /// No description provided for @cancelTripHint.
  ///
  /// In uz, this message translates to:
  /// **'Kelishilgan yo\'lovchilar bo\'lsa, ularning kelishuvi ham bekor bo\'ladi. Uni qaytarib bo\'lmaydi'**
  String get cancelTripHint;

  /// No description provided for @cancelRequestQuestion.
  ///
  /// In uz, this message translates to:
  /// **'E\'lon bekor qilinsinmi?'**
  String get cancelRequestQuestion;

  /// No description provided for @cancelRequestHint.
  ///
  /// In uz, this message translates to:
  /// **'Unga kelgan takliflar ham yopiladi. Uni qaytarib bo\'lmaydi'**
  String get cancelRequestHint;

  /// No description provided for @confirmCancel.
  ///
  /// In uz, this message translates to:
  /// **'Ha, bekor qilish'**
  String get confirmCancel;

  /// No description provided for @matchingPassengers.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lingizdagi yo\'lovchilar'**
  String get matchingPassengers;

  /// No description provided for @noPassengers.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha mos yo\'lovchi yo\'q'**
  String get noPassengers;

  /// No description provided for @extraDistance.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shimcha yo\'l: {km} km'**
  String extraDistance(double km);

  /// No description provided for @extraDistanceUnknown.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shimcha yo\'l hozircha noma\'lum'**
  String get extraDistanceUnknown;

  /// No description provided for @errorOfferExpired.
  ///
  /// In uz, this message translates to:
  /// **'Taklif muddati tugagan'**
  String get errorOfferExpired;

  /// No description provided for @errorOfferClosed.
  ///
  /// In uz, this message translates to:
  /// **'Taklif allaqachon yopilgan'**
  String get errorOfferClosed;

  /// No description provided for @errorOfferAlreadyPending.
  ///
  /// In uz, this message translates to:
  /// **'Javob kutayotgan taklif bor, uni Kelishuv bo\'limida ko\'ring'**
  String get errorOfferAlreadyPending;

  /// No description provided for @errorRouteMismatch.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'nalish yoki vaqt endi mos emas'**
  String get errorRouteMismatch;

  /// No description provided for @errorNoFreeSeats.
  ///
  /// In uz, this message translates to:
  /// **'Bo\'sh o\'rin qolmagan'**
  String get errorNoFreeSeats;

  /// No description provided for @errorBookingClosed.
  ///
  /// In uz, this message translates to:
  /// **'Bu kelishuvni endi bekor qilib bo\'lmaydi'**
  String get errorBookingClosed;

  /// No description provided for @view.
  ///
  /// In uz, this message translates to:
  /// **'Ko\'rish'**
  String get view;

  /// No description provided for @liveOfferReceived.
  ///
  /// In uz, this message translates to:
  /// **'Yangi narx taklifi keldi'**
  String get liveOfferReceived;

  /// No description provided for @liveOfferAccepted.
  ///
  /// In uz, this message translates to:
  /// **'Taklifingiz qabul qilindi'**
  String get liveOfferAccepted;

  /// No description provided for @liveBookingCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Kelishilgan safar bekor qilindi'**
  String get liveBookingCancelled;

  /// No description provided for @liveMatchFound.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lingizga mos haydovchi chiqdi'**
  String get liveMatchFound;

  /// No description provided for @liveDriverRevoked.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchilik ruxsatingiz to\'xtatildi'**
  String get liveDriverRevoked;

  /// No description provided for @liveTripCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Safaringizni administrator bekor qildi'**
  String get liveTripCancelled;

  /// No description provided for @liveRideRequestCancelled.
  ///
  /// In uz, this message translates to:
  /// **'E\'loningizni administrator yopdi'**
  String get liveRideRequestCancelled;

  /// No description provided for @trip.
  ///
  /// In uz, this message translates to:
  /// **'Safar'**
  String get trip;

  /// No description provided for @startTrip.
  ///
  /// In uz, this message translates to:
  /// **'Safarni boshlash'**
  String get startTrip;

  /// No description provided for @completeTrip.
  ///
  /// In uz, this message translates to:
  /// **'Safarni yakunlash'**
  String get completeTrip;

  /// No description provided for @openRoute.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lni ochish'**
  String get openRoute;

  /// No description provided for @markPickedUp.
  ///
  /// In uz, this message translates to:
  /// **'Chiqdi'**
  String get markPickedUp;

  /// No description provided for @markDroppedOff.
  ///
  /// In uz, this message translates to:
  /// **'Tushdi'**
  String get markDroppedOff;

  /// No description provided for @markNoShow.
  ///
  /// In uz, this message translates to:
  /// **'Kelmadi'**
  String get markNoShow;

  /// No description provided for @locationRequired.
  ///
  /// In uz, this message translates to:
  /// **'Safarni boshlash uchun GPS\'ni yoqing va joylashuvga ruxsat bering'**
  String get locationRequired;

  /// No description provided for @trackingTitle.
  ///
  /// In uz, this message translates to:
  /// **'Safar davom etmoqda'**
  String get trackingTitle;

  /// No description provided for @trackingText.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchilar qachon yetib borishingizni ko\'rib turadi'**
  String get trackingText;

  /// No description provided for @driverNotStarted.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi hali yo\'lga chiqmagan'**
  String get driverNotStarted;

  /// No description provided for @driverPlaceLoading.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi joyi aniqlanmoqda…'**
  String get driverPlaceLoading;

  /// No description provided for @driverPlaceUnknown.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi joyini hozir bilib bo\'lmadi'**
  String get driverPlaceUnknown;

  /// No description provided for @driverApproaching.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi {km} km uzoqda, taxminan {minutes} daqiqa'**
  String driverApproaching(double km, int minutes);

  /// No description provided for @driverArrived.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi yetib keldi'**
  String get driverArrived;

  /// No description provided for @driverSignalLost.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi bilan aloqa uzilgan, oxirgi xabar {time}'**
  String driverSignalLost(String time);

  /// No description provided for @liveDriverDeparted.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchingiz yo\'lga chiqdi'**
  String get liveDriverDeparted;

  /// No description provided for @livePassengerFound.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lingizda yangi yo\'lovchi bor'**
  String get livePassengerFound;

  /// No description provided for @errorTripNotStarted.
  ///
  /// In uz, this message translates to:
  /// **'Avval safarni boshlang'**
  String get errorTripNotStarted;

  /// No description provided for @errorStatusChanged.
  ///
  /// In uz, this message translates to:
  /// **'Holat o\'zgargan, ro\'yxatni yangilang'**
  String get errorStatusChanged;

  /// No description provided for @errorAnotherTripActive.
  ///
  /// In uz, this message translates to:
  /// **'Avval yo\'ldagi safaringizni yakunlang'**
  String get errorAnotherTripActive;

  /// No description provided for @errorPassengersLeft.
  ///
  /// In uz, this message translates to:
  /// **'Hamma yo\'lovchi tushgani yoki kelmaganini belgilang'**
  String get errorPassengersLeft;

  /// No description provided for @errorPassengerOnBoard.
  ///
  /// In uz, this message translates to:
  /// **'Mashinada yo\'lovchi bor, safarni bekor qilib bo\'lmaydi'**
  String get errorPassengerOnBoard;

  /// No description provided for @errorNoShowTooEarly.
  ///
  /// In uz, this message translates to:
  /// **'Kelishilgan vaqtdan keyin yana biroz kuting'**
  String get errorNoShowTooEarly;

  /// No description provided for @rating.
  ///
  /// In uz, this message translates to:
  /// **'Reyting'**
  String get rating;

  /// No description provided for @noRating.
  ///
  /// In uz, this message translates to:
  /// **'Hali baholanmagan'**
  String get noRating;

  /// No description provided for @rate.
  ///
  /// In uz, this message translates to:
  /// **'Baholash'**
  String get rate;

  /// No description provided for @rateRide.
  ///
  /// In uz, this message translates to:
  /// **'Safar qanday o\'tdi?'**
  String get rateRide;

  /// No description provided for @commentOptional.
  ///
  /// In uz, this message translates to:
  /// **'Izoh (ixtiyoriy)'**
  String get commentOptional;

  /// No description provided for @yourRating.
  ///
  /// In uz, this message translates to:
  /// **'Siz qo\'ygan baho: {score}'**
  String yourRating(int score);

  /// No description provided for @errorAlreadyRated.
  ///
  /// In uz, this message translates to:
  /// **'Bu safarni allaqachon baholagansiz'**
  String get errorAlreadyRated;

  /// No description provided for @complain.
  ///
  /// In uz, this message translates to:
  /// **'Shikoyat qilish'**
  String get complain;

  /// No description provided for @complaintReason.
  ///
  /// In uz, this message translates to:
  /// **'Sababi'**
  String get complaintReason;

  /// No description provided for @whatHappened.
  ///
  /// In uz, this message translates to:
  /// **'Nima bo\'ldi?'**
  String get whatHappened;

  /// No description provided for @complaintSent.
  ///
  /// In uz, this message translates to:
  /// **'Shikoyatingiz yuborildi, administrator ko\'rib chiqadi'**
  String get complaintSent;

  /// No description provided for @reasonNoShow.
  ///
  /// In uz, this message translates to:
  /// **'Kelmadi'**
  String get reasonNoShow;

  /// No description provided for @reasonUnsafeDriving.
  ///
  /// In uz, this message translates to:
  /// **'Xavfli haydadi'**
  String get reasonUnsafeDriving;

  /// No description provided for @reasonRudeBehavior.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'pol muomala qildi'**
  String get reasonRudeBehavior;

  /// No description provided for @reasonPriceChanged.
  ///
  /// In uz, this message translates to:
  /// **'Kelishilgan narxni o\'zgartirdi'**
  String get reasonPriceChanged;

  /// No description provided for @reasonOther.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa sabab'**
  String get reasonOther;

  /// No description provided for @errorAlreadyComplained.
  ///
  /// In uz, this message translates to:
  /// **'Bu safar bo\'yicha shikoyatingiz qabul qilingan'**
  String get errorAlreadyComplained;

  /// No description provided for @shareRide.
  ///
  /// In uz, this message translates to:
  /// **'Ulashish'**
  String get shareRide;

  /// No description provided for @shareIntro.
  ///
  /// In uz, this message translates to:
  /// **'ByTheWay orqali yo\'ldaman.'**
  String get shareIntro;

  /// No description provided for @shareDriver.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi: {name}'**
  String shareDriver(String name);

  /// No description provided for @sharePassenger.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchi: {name}'**
  String sharePassenger(String name);

  /// No description provided for @shareVehicle.
  ///
  /// In uz, this message translates to:
  /// **'Mashina: {vehicle}'**
  String shareVehicle(String vehicle);

  /// No description provided for @sharePickupTime.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish vaqti: {time}'**
  String sharePickupTime(String time);

  /// No description provided for @shareRoute.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'nalish: {link}'**
  String shareRoute(String link);

  /// No description provided for @loginPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqamingiz'**
  String get loginPhone;

  /// No description provided for @loginPhoneInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Raqamni to\'liq yozing'**
  String get loginPhoneInvalid;

  /// No description provided for @loginGetCode.
  ///
  /// In uz, this message translates to:
  /// **'Kod olish'**
  String get loginGetCode;

  /// No description provided for @loginBotSteps.
  ///
  /// In uz, this message translates to:
  /// **'Telegram botimizni oching, Start va \"Raqamni yuborish\" tugmalarini bosing. Bot yuborgan 6 xonali kodni shu yerga yozing.'**
  String get loginBotSteps;

  /// No description provided for @loginCodeSent.
  ///
  /// In uz, this message translates to:
  /// **'Telegram botimiz sizga 6 xonali kod yubordi.'**
  String get loginCodeSent;

  /// No description provided for @loginOpenBot.
  ///
  /// In uz, this message translates to:
  /// **'Telegram botni ochish'**
  String get loginOpenBot;

  /// No description provided for @loginNoCode.
  ///
  /// In uz, this message translates to:
  /// **'Kod kelmadi, botni ochish'**
  String get loginNoCode;

  /// No description provided for @loginCode.
  ///
  /// In uz, this message translates to:
  /// **'Kod'**
  String get loginCode;

  /// No description provided for @loginCodeLength.
  ///
  /// In uz, this message translates to:
  /// **'6 ta raqam yozing'**
  String get loginCodeLength;

  /// No description provided for @loginEnter.
  ///
  /// In uz, this message translates to:
  /// **'Kirish'**
  String get loginEnter;

  /// No description provided for @loginChangePhone.
  ///
  /// In uz, this message translates to:
  /// **'Raqamni o\'zgartirish'**
  String get loginChangePhone;

  /// No description provided for @errorLoginCode.
  ///
  /// In uz, this message translates to:
  /// **'Kod noto\'g\'ri'**
  String get errorLoginCode;

  /// No description provided for @errorLoginExpired.
  ///
  /// In uz, this message translates to:
  /// **'Kod eskirgan, qaytadan kod oling'**
  String get errorLoginExpired;

  /// No description provided for @errorBotUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Telegram bot hozir ishlamayapti, keyinroq urinib ko\'ring'**
  String get errorBotUnavailable;

  /// No description provided for @errorTelegramNotOpened.
  ///
  /// In uz, this message translates to:
  /// **'Telegram ochilmadi'**
  String get errorTelegramNotOpened;

  /// No description provided for @myLocation.
  ///
  /// In uz, this message translates to:
  /// **'Turgan joyim'**
  String get myLocation;

  /// No description provided for @myLocationNotAllowed.
  ///
  /// In uz, this message translates to:
  /// **'GPS\'ni yoqing va joylashuvga ruxsat bering'**
  String get myLocationNotAllowed;

  /// No description provided for @myLocationNotFound.
  ///
  /// In uz, this message translates to:
  /// **'Turgan joyingiz aniqlanmadi, qayta urinib ko\'ring'**
  String get myLocationNotFound;

  /// No description provided for @openInMaps.
  ///
  /// In uz, this message translates to:
  /// **'Xaritalarda ochish'**
  String get openInMaps;

  /// No description provided for @pullToRefresh.
  ///
  /// In uz, this message translates to:
  /// **'Yangilash uchun pastga torting'**
  String get pullToRefresh;

  /// No description provided for @rejectionReason.
  ///
  /// In uz, this message translates to:
  /// **'Sababi: {reason}'**
  String rejectionReason(String reason);

  /// No description provided for @vehicleModelHint.
  ///
  /// In uz, this message translates to:
  /// **'Masalan: Chevrolet Cobalt'**
  String get vehicleModelHint;

  /// No description provided for @errorNetworkHint.
  ///
  /// In uz, this message translates to:
  /// **'Tarmoqqa ulanishni tekshirib, qayta urinib ko\'ring'**
  String get errorNetworkHint;

  /// No description provided for @radius.
  ///
  /// In uz, this message translates to:
  /// **'Radius'**
  String get radius;

  /// No description provided for @kilometers.
  ///
  /// In uz, this message translates to:
  /// **'{km} km'**
  String kilometers(double km);

  /// No description provided for @openTrip.
  ///
  /// In uz, this message translates to:
  /// **'Safarni ochish'**
  String get openTrip;

  /// No description provided for @nextPassenger.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi yo\'lovchi'**
  String get nextPassenger;

  /// No description provided for @call.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'ng\'iroq'**
  String get call;

  /// No description provided for @detailsHint.
  ///
  /// In uz, this message translates to:
  /// **'Batafsil yozing'**
  String get detailsHint;

  /// No description provided for @commentHint.
  ///
  /// In uz, this message translates to:
  /// **'Fikringizni yozing'**
  String get commentHint;

  /// No description provided for @showOnMap.
  ///
  /// In uz, this message translates to:
  /// **'Xaritada ko\'rish'**
  String get showOnMap;

  /// No description provided for @passengerPickup.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchi shu yerdan chiqadi'**
  String get passengerPickup;

  /// No description provided for @passengerDropoff.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchi shu yerda tushadi'**
  String get passengerDropoff;

  /// No description provided for @addPhoto.
  ///
  /// In uz, this message translates to:
  /// **'Rasm qo\'shish'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In uz, this message translates to:
  /// **'Almashtirish'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In uz, this message translates to:
  /// **'O\'chirish'**
  String get removePhoto;

  /// No description provided for @errorPhotoTooLarge.
  ///
  /// In uz, this message translates to:
  /// **'Rasm o\'lchami juda katta, boshqasini tanlang'**
  String get errorPhotoTooLarge;

  /// No description provided for @firstName.
  ///
  /// In uz, this message translates to:
  /// **'Ism'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In uz, this message translates to:
  /// **'Familiya'**
  String get lastName;

  /// No description provided for @birthDate.
  ///
  /// In uz, this message translates to:
  /// **'Tug\'ilgan sana'**
  String get birthDate;

  /// No description provided for @chooseDate.
  ///
  /// In uz, this message translates to:
  /// **'Sanani tanlang'**
  String get chooseDate;

  /// No description provided for @ageYears.
  ///
  /// In uz, this message translates to:
  /// **'{age} yosh'**
  String ageYears(int age);

  /// No description provided for @registrationTitle.
  ///
  /// In uz, this message translates to:
  /// **'O\'zingiz haqingizda'**
  String get registrationTitle;

  /// No description provided for @registrationHint.
  ///
  /// In uz, this message translates to:
  /// **'Ism va familiyangiz safar kelishayotgan odamga ko\'rinadi. Tug\'ilgan sana ko\'rinmaydi.'**
  String get registrationHint;

  /// No description provided for @continueText.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish'**
  String get continueText;

  /// No description provided for @edit.
  ///
  /// In uz, this message translates to:
  /// **'O\'zgartirish'**
  String get edit;

  /// No description provided for @personalDetails.
  ///
  /// In uz, this message translates to:
  /// **'Shaxsiy ma\'lumotlar'**
  String get personalDetails;

  /// No description provided for @roleQuestion.
  ///
  /// In uz, this message translates to:
  /// **'Ilovadan kim sifatida foydalanasiz?'**
  String get roleQuestion;

  /// No description provided for @myRequest.
  ///
  /// In uz, this message translates to:
  /// **'E\'lonim'**
  String get myRequest;

  /// No description provided for @openBooking.
  ///
  /// In uz, this message translates to:
  /// **'Kelishilgan safarni ochish'**
  String get openBooking;

  /// No description provided for @showDriverOnMap.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchini xaritada ko\'rish'**
  String get showDriverOnMap;

  /// No description provided for @yourPickup.
  ///
  /// In uz, this message translates to:
  /// **'Siz chiqadigan joy'**
  String get yourPickup;

  /// No description provided for @agreedPassengers.
  ///
  /// In uz, this message translates to:
  /// **'Kelishilgan yo\'lovchilar'**
  String get agreedPassengers;

  /// No description provided for @noTripOffers.
  ///
  /// In uz, this message translates to:
  /// **'Hali taklif va yo\'lovchi yo\'q'**
  String get noTripOffers;

  /// No description provided for @templates.
  ///
  /// In uz, this message translates to:
  /// **'Shablonlar'**
  String get templates;

  /// No description provided for @noTemplates.
  ///
  /// In uz, this message translates to:
  /// **'Hali shablon yo\'q'**
  String get noTemplates;

  /// No description provided for @noTemplatesHint.
  ///
  /// In uz, this message translates to:
  /// **'Tez-tez boradigan manzilingizni e\'lon sahifasida to\'ldirib, \"Shablon qilib saqlash\" tugmasini bosing. Keyingi safar faqat vaqtni tanlaysiz.'**
  String get noTemplatesHint;

  /// No description provided for @publishAgain.
  ///
  /// In uz, this message translates to:
  /// **'E\'lon berish'**
  String get publishAgain;

  /// No description provided for @delete.
  ///
  /// In uz, this message translates to:
  /// **'O\'chirish'**
  String get delete;

  /// No description provided for @deleteTemplate.
  ///
  /// In uz, this message translates to:
  /// **'Shablon o\'chirilsinmi?'**
  String get deleteTemplate;

  /// No description provided for @placeNameLoading.
  ///
  /// In uz, this message translates to:
  /// **'Joy nomi aniqlanmoqda…'**
  String get placeNameLoading;

  /// No description provided for @placeWithoutName.
  ///
  /// In uz, this message translates to:
  /// **'Xaritada belgilangan joy'**
  String get placeWithoutName;

  /// No description provided for @addressSource.
  ///
  /// In uz, this message translates to:
  /// **'Manzillar: © OpenStreetMap'**
  String get addressSource;

  /// No description provided for @sendRequest.
  ///
  /// In uz, this message translates to:
  /// **'So\'rov yuborish'**
  String get sendRequest;

  /// No description provided for @driverIsHere.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi hozir shu yerda, xabar vaqti {time}'**
  String driverIsHere(String time);

  /// No description provided for @driverStartsHere.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi {time} da shu yerdan yo\'lga chiqadi'**
  String driverStartsHere(String time);

  /// No description provided for @errorTripNotMatching.
  ///
  /// In uz, this message translates to:
  /// **'Bu safar endi e\'loningizga mos emas'**
  String get errorTripNotMatching;

  /// No description provided for @followCar.
  ///
  /// In uz, this message translates to:
  /// **'Mashinaga qaytish'**
  String get followCar;

  /// No description provided for @changePlace.
  ///
  /// In uz, this message translates to:
  /// **'Joyni o\'zgartirish'**
  String get changePlace;

  /// No description provided for @changePlaceClosesOffers.
  ///
  /// In uz, this message translates to:
  /// **'Joy o\'zgarsa, javob kutayotgan takliflar yopiladi: ulardagi narx eski joyga aytilgan.'**
  String get changePlaceClosesOffers;

  /// No description provided for @extend.
  ///
  /// In uz, this message translates to:
  /// **'Uzaytirish'**
  String get extend;

  /// No description provided for @extendRequestQuestion.
  ///
  /// In uz, this message translates to:
  /// **'Yana qancha kutasiz?'**
  String get extendRequestQuestion;

  /// No description provided for @requestVisibleUntil.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchilarga {time} gacha ko\'rinadi'**
  String requestVisibleUntil(String time);

  /// No description provided for @requestHidden.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchilarga ko\'rinmayapti. Uzaytirmasangiz, yarim soatda bekor bo\'ladi'**
  String get requestHidden;

  /// No description provided for @liveRideRequestExpiring.
  ///
  /// In uz, this message translates to:
  /// **'E\'loningiz vaqti tugayapti, hali kutyapsizmi?'**
  String get liveRideRequestExpiring;

  /// No description provided for @minutesCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} daqiqa'**
  String minutesCount(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
