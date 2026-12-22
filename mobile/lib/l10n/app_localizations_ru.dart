// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get loginTitle => 'Найдите попутчика по дороге';

  @override
  String get loginHint => 'Номер телефона подтверждается через Telegram';

  @override
  String get loginButton => 'Войти через Telegram';

  @override
  String get logout => 'Выйти';

  @override
  String get retry => 'Повторить';

  @override
  String get save => 'Сохранить';

  @override
  String get saved => 'Сохранено';

  @override
  String get profile => 'Профиль';

  @override
  String get name => 'Имя';

  @override
  String get phone => 'Телефон';

  @override
  String get language => 'Язык';

  @override
  String get becomeDriver => 'Стать водителем';

  @override
  String get driverApplication => 'Заявка водителя';

  @override
  String get vehicleModel => 'Модель машины';

  @override
  String get vehiclePlate => 'Госномер';

  @override
  String get vehicleColor => 'Цвет';

  @override
  String get vehicleSeats => 'Места для пассажиров';

  @override
  String get driverLicense => 'Водительское удостоверение';

  @override
  String get vehicleRegistration => 'Техпаспорт';

  @override
  String get photoSelected => 'Фото выбрано';

  @override
  String get photoRequired => 'Выберите фото';

  @override
  String get takePhoto => 'Сделать фото';

  @override
  String get chooseFromGallery => 'Выбрать из галереи';

  @override
  String get submit => 'Отправить';

  @override
  String get statusPending => 'Ваша заявка проверяется';

  @override
  String get statusApproved => 'Вы подтверждены как водитель';

  @override
  String statusRejected(String reason) {
    return 'Заявка отклонена: $reason';
  }

  @override
  String get fieldRequired => 'Обязательное поле';

  @override
  String get plateInvalid => 'Неверный номер';

  @override
  String get errorNetwork => 'Нет подключения к интернету';

  @override
  String get errorUnknown => 'Произошла ошибка, попробуйте ещё раз';

  @override
  String get errorPhoneRequired => 'Разрешите Telegram передать номер телефона';

  @override
  String get errorBlocked => 'Ваш аккаунт заблокирован';

  @override
  String get errorTelegram =>
      'Не удалось войти через Telegram, попробуйте ещё раз';

  @override
  String get errorDocumentFormat => 'Отправьте фото в формате JPEG или PNG';

  @override
  String get errorAlreadySubmitted => 'Заявка уже отправлена';
}
