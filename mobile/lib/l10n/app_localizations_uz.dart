// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get loginTitle => 'Yo\'lingizga hamroh toping';

  @override
  String get loginHint => 'Telefon raqamingiz Telegram orqali tasdiqlanadi';

  @override
  String get logout => 'Chiqish';

  @override
  String get retry => 'Qayta urinish';

  @override
  String get save => 'Saqlash';

  @override
  String get saved => 'Saqlandi';

  @override
  String get profile => 'Profil';

  @override
  String get phone => 'Telefon';

  @override
  String get language => 'Til';

  @override
  String get becomeDriver => 'Haydovchi bo\'lish';

  @override
  String get driverApplication => 'Haydovchi arizasi';

  @override
  String get vehicleModel => 'Mashina modeli';

  @override
  String get vehiclePlate => 'Davlat raqami';

  @override
  String get vehicleColor => 'Rangi';

  @override
  String get vehicleSeats => 'Yo\'lovchi o\'rinlari';

  @override
  String get driverLicense => 'Haydovchilik guvohnomasi';

  @override
  String get vehicleRegistration => 'Texnik pasport';

  @override
  String get photoSelected => 'Rasm tanlandi';

  @override
  String get photoRequired => 'Rasm tanlang';

  @override
  String get takePhoto => 'Suratga olish';

  @override
  String get chooseFromGallery => 'Galereyadan tanlash';

  @override
  String get submit => 'Yuborish';

  @override
  String get statusPending => 'Arizangiz tekshirilmoqda';

  @override
  String get statusApproved => 'Siz haydovchi sifatida tasdiqlangansiz';

  @override
  String get statusRejected => 'Ariza rad etildi';

  @override
  String get fieldRequired => 'To\'ldirilishi kerak';

  @override
  String get plateInvalid => 'Raqam noto\'g\'ri';

  @override
  String get errorNetwork => 'Internet aloqasi yo\'q';

  @override
  String get errorTooManyRequests =>
      'Juda ko\'p urinish. Birozdan keyin qayta urinib ko\'ring';

  @override
  String get errorUnknown => 'Xatolik yuz berdi, qayta urinib ko\'ring';

  @override
  String get errorBlocked => 'Hisobingiz bloklangan';

  @override
  String get errorDocumentFormat => 'Faqat JPEG yoki PNG rasm yuboring';

  @override
  String get errorAlreadySubmitted => 'Ariza allaqachon yuborilgan';

  @override
  String get passenger => 'Yo\'lovchi';

  @override
  String get driver => 'Haydovchi';

  @override
  String get myRequests => 'E\'lonlarim';

  @override
  String get noRequests => 'Hali e\'lon yo\'q';

  @override
  String get noRequestsHint =>
      'Yo\'nalishingizni kiriting, mos haydovchilarni ko\'rasiz';

  @override
  String get findDriver => 'Haydovchi topish';

  @override
  String get search => 'Qidirish';

  @override
  String get matchingDrivers => 'Mos haydovchilar';

  @override
  String get noMatches => 'Hozircha mos haydovchi yo\'q';

  @override
  String pickupTime(String time) {
    return 'Sizga taxminan $time da yetib keladi';
  }

  @override
  String walkDistance(int pickup, int dropoff) {
    return 'Yo\'lidan uzoqligi: chiqishda $pickup m, tushishda $dropoff m';
  }

  @override
  String get myTrips => 'Safarlarim';

  @override
  String get noTrips => 'Hali safar e\'lon qilmagansiz';

  @override
  String get publishTrip => 'Safar e\'lon qilish';

  @override
  String get publish => 'E\'lon qilish';

  @override
  String get driverApprovalNeeded =>
      'Safar e\'lon qilish uchun haydovchi arizangiz tasdiqlanishi kerak';

  @override
  String get startPoint => 'Boshlanish nuqtasi';

  @override
  String get endPoint => 'Tugash nuqtasi';

  @override
  String get pickupPoint => 'Qayerdan';

  @override
  String get dropoffPoint => 'Qayerga';

  @override
  String get choosePoint => 'Shu joyni tanlash';

  @override
  String get pointNotChosen => 'Xaritadan tanlang';

  @override
  String get pointRequired => 'Nuqtani tanlang';

  @override
  String get departAt => 'Jo\'nash vaqti';

  @override
  String get freeSeats => 'Bo\'sh o\'rinlar';

  @override
  String get people => 'Necha kishi';

  @override
  String get pricePerPerson => 'Kishi boshiga narx, so\'m';

  @override
  String priceSum(String amount) {
    return '$amount so\'m';
  }

  @override
  String seatsCount(int count) {
    return '$count ta o\'rin';
  }

  @override
  String peopleCount(int count) {
    return '$count kishi';
  }

  @override
  String radiusValue(double km) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return 'Radius: $kmString km';
  }

  @override
  String get radiusHint =>
      'Yo\'lingizdan shu masofagacha bo\'lgan yo\'lovchilar sizni ko\'radi';

  @override
  String get saveTemplate => 'Shablon qilib saqlash';

  @override
  String get templateName => 'Shablon nomi';

  @override
  String get back => 'Orqaga';

  @override
  String get cancel => 'Bekor qilish';

  @override
  String get cancelled => 'Bekor qilingan';

  @override
  String get tripPlanned => 'Rejalangan';

  @override
  String get tripActive => 'Yo\'lda';

  @override
  String get tripCompleted => 'Yakunlangan';

  @override
  String get requestOpen => 'Faol';

  @override
  String get requestMatched => 'Kelishilgan';

  @override
  String get requestExpired => 'Muddati tugagan';

  @override
  String get mapTerms => 'Yandex Xaritalar shartlari';

  @override
  String get errorDepartureInPast => 'Jo\'nash vaqti o\'tib ketgan';

  @override
  String get errorRouteNotFound =>
      'Bu ikki nuqta orasida mashina yo\'li topilmadi';

  @override
  String get errorRoutingUnavailable =>
      'Marshrut hisobi vaqtincha ishlamayapti, birozdan keyin urinib ko\'ring';

  @override
  String get errorSamePoints =>
      'Chiqish va tushish nuqtasi bir xil bo\'lmasligi kerak';

  @override
  String get errorListingClosed => 'E\'lon allaqachon yopilgan';

  @override
  String get negotiations => 'Kelishuv';

  @override
  String get offers => 'Takliflar';

  @override
  String get bookings => 'Kelishilgan';

  @override
  String get noOffers => 'Hali taklif yo\'q';

  @override
  String get noBookings => 'Hali kelishilgan safar yo\'q';

  @override
  String get offerPrice => 'Narx taklif qilish';

  @override
  String get offerSent => 'Taklif yuborildi';

  @override
  String offerAwaitsYou(String time) {
    return 'Javobingiz kutilmoqda, $time gacha';
  }

  @override
  String offerAwaitsThem(String time) {
    return 'Javob kutilmoqda, $time gacha';
  }

  @override
  String get offerAccepted => 'Qabul qilingan';

  @override
  String get offerRejected => 'Rad etilgan';

  @override
  String get offerCountered => 'O\'rniga yangi narx yozilgan';

  @override
  String get accept => 'Qabul qilish';

  @override
  String get reject => 'Rad etish';

  @override
  String get ownPrice => 'Boshqa narx';

  @override
  String get bookingNoShow => 'Yo\'lovchi kelmadi';

  @override
  String get cancelBookingQuestion => 'Kelishuv bekor qilinsinmi?';

  @override
  String get cancelBookingHint => 'Uni qaytarib bo\'lmaydi';

  @override
  String get cancelTripQuestion => 'Safar bekor qilinsinmi?';

  @override
  String get cancelTripHint =>
      'Kelishilgan yo\'lovchilar bo\'lsa, ularning kelishuvi ham bekor bo\'ladi. Uni qaytarib bo\'lmaydi';

  @override
  String get cancelRequestQuestion => 'E\'lon bekor qilinsinmi?';

  @override
  String get cancelRequestHint =>
      'Unga kelgan takliflar ham yopiladi. Uni qaytarib bo\'lmaydi';

  @override
  String get confirmCancel => 'Ha, bekor qilish';

  @override
  String get matchingPassengers => 'Yo\'lingizdagi yo\'lovchilar';

  @override
  String get noPassengers => 'Hozircha mos yo\'lovchi yo\'q';

  @override
  String extraDistance(double km) {
    final intl.NumberFormat kmNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String kmString = kmNumberFormat.format(km);

    return 'Qo\'shimcha yo\'l: $kmString km';
  }

  @override
  String get extraDistanceUnknown => 'Qo\'shimcha yo\'l hozircha noma\'lum';

  @override
  String get errorOfferExpired => 'Taklif muddati tugagan';

  @override
  String get errorOfferClosed => 'Taklif allaqachon yopilgan';

  @override
  String get errorOfferAlreadyPending =>
      'Javob kutayotgan taklif bor, uni Kelishuv bo\'limida ko\'ring';

  @override
  String get errorRouteMismatch => 'Yo\'nalish yoki vaqt endi mos emas';

  @override
  String get errorNoFreeSeats => 'Bo\'sh o\'rin qolmagan';

  @override
  String get errorBookingClosed => 'Bu kelishuvni endi bekor qilib bo\'lmaydi';

  @override
  String get view => 'Ko\'rish';

  @override
  String get liveOfferReceived => 'Yangi narx taklifi keldi';

  @override
  String get liveOfferAccepted => 'Taklifingiz qabul qilindi';

  @override
  String get liveBookingCancelled => 'Kelishilgan safar bekor qilindi';

  @override
  String get liveMatchFound => 'Yo\'lingizga mos haydovchi chiqdi';

  @override
  String get liveDriverRevoked => 'Haydovchilik ruxsatingiz to\'xtatildi';

  @override
  String get liveTripCancelled => 'Safaringizni administrator bekor qildi';

  @override
  String get liveRideRequestCancelled => 'E\'loningizni administrator yopdi';

  @override
  String get trip => 'Safar';

  @override
  String get startTrip => 'Safarni boshlash';

  @override
  String get completeTrip => 'Safarni yakunlash';

  @override
  String get openRoute => 'Yo\'lni ochish';

  @override
  String get markPickedUp => 'Chiqdi';

  @override
  String get markDroppedOff => 'Tushdi';

  @override
  String get markNoShow => 'Kelmadi';

  @override
  String get locationRequired =>
      'Safarni boshlash uchun GPS\'ni yoqing va joylashuvga ruxsat bering';

  @override
  String get trackingTitle => 'Safar davom etmoqda';

  @override
  String get trackingText =>
      'Yo\'lovchilar qachon yetib borishingizni ko\'rib turadi';

  @override
  String get driverNotStarted => 'Haydovchi hali yo\'lga chiqmagan';

  @override
  String get driverPlaceLoading => 'Haydovchi joyi aniqlanmoqda…';

  @override
  String get driverPlaceUnknown => 'Haydovchi joyini hozir bilib bo\'lmadi';

  @override
  String driverApproaching(double km, int minutes) {
    final intl.NumberFormat kmNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String kmString = kmNumberFormat.format(km);

    return 'Haydovchi $kmString km uzoqda, taxminan $minutes daqiqa';
  }

  @override
  String get driverArrived => 'Haydovchi yetib keldi';

  @override
  String driverSignalLost(String time) {
    return 'Haydovchi bilan aloqa uzilgan, oxirgi xabar $time';
  }

  @override
  String get liveDriverDeparted => 'Haydovchingiz yo\'lga chiqdi';

  @override
  String get livePassengerFound => 'Yo\'lingizda yangi yo\'lovchi bor';

  @override
  String get errorTripNotStarted => 'Avval safarni boshlang';

  @override
  String get errorStatusChanged => 'Holat o\'zgargan, ro\'yxatni yangilang';

  @override
  String get errorAnotherTripActive => 'Avval yo\'ldagi safaringizni yakunlang';

  @override
  String get errorPassengersLeft =>
      'Hamma yo\'lovchi tushgani yoki kelmaganini belgilang';

  @override
  String get errorPassengerOnBoard =>
      'Mashinada yo\'lovchi bor, safarni bekor qilib bo\'lmaydi';

  @override
  String get errorNoShowTooEarly =>
      'Kelishilgan vaqtdan keyin yana biroz kuting';

  @override
  String get rating => 'Reyting';

  @override
  String get noRating => 'Hali baholanmagan';

  @override
  String get rate => 'Baholash';

  @override
  String get rateRide => 'Safar qanday o\'tdi?';

  @override
  String get commentOptional => 'Izoh (ixtiyoriy)';

  @override
  String yourRating(int score) {
    return 'Siz qo\'ygan baho: $score';
  }

  @override
  String get errorAlreadyRated => 'Bu safarni allaqachon baholagansiz';

  @override
  String get complain => 'Shikoyat qilish';

  @override
  String get complaintReason => 'Sababi';

  @override
  String get whatHappened => 'Nima bo\'ldi?';

  @override
  String get complaintSent =>
      'Shikoyatingiz yuborildi, administrator ko\'rib chiqadi';

  @override
  String get reasonNoShow => 'Kelmadi';

  @override
  String get reasonUnsafeDriving => 'Xavfli haydadi';

  @override
  String get reasonRudeBehavior => 'Qo\'pol muomala qildi';

  @override
  String get reasonPriceChanged => 'Kelishilgan narxni o\'zgartirdi';

  @override
  String get reasonOther => 'Boshqa sabab';

  @override
  String get errorAlreadyComplained =>
      'Bu safar bo\'yicha shikoyatingiz qabul qilingan';

  @override
  String get shareRide => 'Ulashish';

  @override
  String get shareIntro => 'ByTheWay orqali yo\'ldaman.';

  @override
  String shareDriver(String name) {
    return 'Haydovchi: $name';
  }

  @override
  String sharePassenger(String name) {
    return 'Yo\'lovchi: $name';
  }

  @override
  String shareVehicle(String vehicle) {
    return 'Mashina: $vehicle';
  }

  @override
  String sharePickupTime(String time) {
    return 'Chiqish vaqti: $time';
  }

  @override
  String shareRoute(String link) {
    return 'Yo\'nalish: $link';
  }

  @override
  String get loginPhone => 'Telefon raqamingiz';

  @override
  String get loginPhoneInvalid => 'Raqamni to\'liq yozing';

  @override
  String get loginGetCode => 'Kod olish';

  @override
  String get loginBotSteps =>
      'Telegram botimizni oching, Start va \"Raqamni yuborish\" tugmalarini bosing. Bot yuborgan 6 xonali kodni shu yerga yozing.';

  @override
  String get loginCodeSent => 'Telegram botimiz sizga 6 xonali kod yubordi.';

  @override
  String get loginOpenBot => 'Telegram botni ochish';

  @override
  String get loginNoCode => 'Kod kelmadi, botni ochish';

  @override
  String get loginCode => 'Kod';

  @override
  String get loginCodeLength => '6 ta raqam yozing';

  @override
  String get loginEnter => 'Kirish';

  @override
  String get loginChangePhone => 'Raqamni o\'zgartirish';

  @override
  String get errorLoginCode => 'Kod noto\'g\'ri';

  @override
  String get errorLoginExpired => 'Kod eskirgan, qaytadan kod oling';

  @override
  String get errorBotUnavailable =>
      'Telegram bot hozir ishlamayapti, keyinroq urinib ko\'ring';

  @override
  String get errorTelegramNotOpened => 'Telegram ochilmadi';

  @override
  String get myLocation => 'Turgan joyim';

  @override
  String get myLocationNotAllowed =>
      'GPS\'ni yoqing va joylashuvga ruxsat bering';

  @override
  String get myLocationNotFound =>
      'Turgan joyingiz aniqlanmadi, qayta urinib ko\'ring';

  @override
  String get openInMaps => 'Xaritalarda ochish';

  @override
  String get pullToRefresh => 'Yangilash uchun pastga torting';

  @override
  String rejectionReason(String reason) {
    return 'Sababi: $reason';
  }

  @override
  String get vehicleModelHint => 'Masalan: Chevrolet Cobalt';

  @override
  String get errorNetworkHint =>
      'Tarmoqqa ulanishni tekshirib, qayta urinib ko\'ring';

  @override
  String get radius => 'Radius';

  @override
  String kilometers(double km) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return '$kmString km';
  }

  @override
  String get openTrip => 'Safarni ochish';

  @override
  String get nextPassenger => 'Keyingi yo\'lovchi';

  @override
  String get call => 'Qo\'ng\'iroq';

  @override
  String get detailsHint => 'Batafsil yozing';

  @override
  String get commentHint => 'Fikringizni yozing';

  @override
  String get showOnMap => 'Xaritada ko\'rish';

  @override
  String get passengerPickup => 'Yo\'lovchi shu yerdan chiqadi';

  @override
  String get passengerDropoff => 'Yo\'lovchi shu yerda tushadi';

  @override
  String get addPhoto => 'Rasm qo\'shish';

  @override
  String get changePhoto => 'Almashtirish';

  @override
  String get removePhoto => 'O\'chirish';

  @override
  String get errorPhotoTooLarge =>
      'Rasm o\'lchami juda katta, boshqasini tanlang';

  @override
  String get firstName => 'Ism';

  @override
  String get lastName => 'Familiya';

  @override
  String get birthDate => 'Tug\'ilgan sana';

  @override
  String get chooseDate => 'Sanani tanlang';

  @override
  String ageYears(int age) {
    return '$age yosh';
  }

  @override
  String get registrationTitle => 'O\'zingiz haqingizda';

  @override
  String get registrationHint =>
      'Ism va familiyangiz safar kelishayotgan odamga ko\'rinadi. Tug\'ilgan sana ko\'rinmaydi.';

  @override
  String get continueText => 'Davom etish';

  @override
  String get edit => 'O\'zgartirish';

  @override
  String get personalDetails => 'Shaxsiy ma\'lumotlar';

  @override
  String get roleQuestion => 'Ilovadan kim sifatida foydalanasiz?';

  @override
  String get myRequest => 'E\'lonim';

  @override
  String get openBooking => 'Kelishilgan safarni ochish';

  @override
  String get showDriverOnMap => 'Haydovchini xaritada ko\'rish';

  @override
  String get yourPickup => 'Siz chiqadigan joy';

  @override
  String get agreedPassengers => 'Kelishilgan yo\'lovchilar';

  @override
  String get noTripOffers => 'Hali taklif va yo\'lovchi yo\'q';

  @override
  String get templates => 'Shablonlar';

  @override
  String get noTemplates => 'Hali shablon yo\'q';

  @override
  String get noTemplatesHint =>
      'Tez-tez boradigan manzilingizni e\'lon sahifasida to\'ldirib, \"Shablon qilib saqlash\" tugmasini bosing. Keyingi safar faqat vaqtni tanlaysiz.';

  @override
  String get publishAgain => 'E\'lon berish';

  @override
  String get delete => 'O\'chirish';

  @override
  String get deleteTemplate => 'Shablon o\'chirilsinmi?';

  @override
  String get placeNameLoading => 'Joy nomi aniqlanmoqda…';

  @override
  String get placeWithoutName => 'Xaritada belgilangan joy';

  @override
  String get addressSource => 'Manzillar: © OpenStreetMap';

  @override
  String get sendRequest => 'So\'rov yuborish';

  @override
  String driverIsHere(String time) {
    return 'Haydovchi hozir shu yerda, xabar vaqti $time';
  }

  @override
  String driverStartsHere(String time) {
    return 'Haydovchi $time da shu yerdan yo\'lga chiqadi';
  }

  @override
  String get errorTripNotMatching => 'Bu safar endi e\'loningizga mos emas';

  @override
  String get followCar => 'Mashinaga qaytish';

  @override
  String get changePlace => 'Joyni o\'zgartirish';

  @override
  String get changePlaceClosesOffers =>
      'Joy o\'zgarsa, javob kutayotgan takliflar yopiladi: ulardagi narx eski joyga aytilgan.';

  @override
  String get extend => 'Uzaytirish';

  @override
  String get extendRequestQuestion => 'Yana qancha kutasiz?';

  @override
  String requestVisibleUntil(String time) {
    return 'Haydovchilarga $time gacha ko\'rinadi';
  }

  @override
  String get requestHidden =>
      'Haydovchilarga ko\'rinmayapti. Uzaytirmasangiz, yarim soatda bekor bo\'ladi';

  @override
  String get liveRideRequestExpiring =>
      'E\'loningiz vaqti tugayapti, hali kutyapsizmi?';

  @override
  String minutesCount(int count) {
    return '$count daqiqa';
  }
}
