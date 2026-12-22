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

  /// No description provided for @loginButton.
  ///
  /// In uz, this message translates to:
  /// **'Telegram orqali kirish'**
  String get loginButton;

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

  /// No description provided for @name.
  ///
  /// In uz, this message translates to:
  /// **'Ism'**
  String get name;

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
  /// **'Ariza rad etildi: {reason}'**
  String statusRejected(String reason);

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

  /// No description provided for @errorUnknown.
  ///
  /// In uz, this message translates to:
  /// **'Xatolik yuz berdi, qayta urinib ko\'ring'**
  String get errorUnknown;

  /// No description provided for @errorPhoneRequired.
  ///
  /// In uz, this message translates to:
  /// **'Telegram\'da telefon raqamini ulashishga rozilik bering'**
  String get errorPhoneRequired;

  /// No description provided for @errorBlocked.
  ///
  /// In uz, this message translates to:
  /// **'Hisobingiz bloklangan'**
  String get errorBlocked;

  /// No description provided for @errorTelegram.
  ///
  /// In uz, this message translates to:
  /// **'Telegram orqali kirib bo\'lmadi, qayta urinib ko\'ring'**
  String get errorTelegram;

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
