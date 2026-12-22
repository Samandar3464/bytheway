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
  String get loginButton => 'Telegram orqali kirish';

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
  String get name => 'Ism';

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
  String statusRejected(String reason) {
    return 'Ariza rad etildi: $reason';
  }

  @override
  String get fieldRequired => 'To\'ldirilishi kerak';

  @override
  String get plateInvalid => 'Raqam noto\'g\'ri';

  @override
  String get errorNetwork => 'Internet aloqasi yo\'q';

  @override
  String get errorUnknown => 'Xatolik yuz berdi, qayta urinib ko\'ring';

  @override
  String get errorPhoneRequired =>
      'Telegram\'da telefon raqamini ulashishga rozilik bering';

  @override
  String get errorBlocked => 'Hisobingiz bloklangan';

  @override
  String get errorTelegram =>
      'Telegram orqali kirib bo\'lmadi, qayta urinib ko\'ring';

  @override
  String get errorDocumentFormat => 'Faqat JPEG yoki PNG rasm yuboring';

  @override
  String get errorAlreadySubmitted => 'Ariza allaqachon yuborilgan';
}
