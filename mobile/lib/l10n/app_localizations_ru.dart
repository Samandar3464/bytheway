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

  @override
  String get passenger => 'Пассажир';

  @override
  String get driver => 'Водитель';

  @override
  String get myRequests => 'Мои заявки';

  @override
  String get noRequests =>
      'Заявок пока нет. Укажите маршрут, и вы увидите подходящих водителей';

  @override
  String get findDriver => 'Найти водителя';

  @override
  String get search => 'Найти';

  @override
  String get matchingDrivers => 'Подходящие водители';

  @override
  String get noMatches =>
      'Подходящих водителей пока нет. Потяните вниз, чтобы обновить';

  @override
  String pickupTime(String time) {
    return 'Будет у вас примерно $time';
  }

  @override
  String walkDistance(int pickup, int dropoff) {
    return 'От маршрута: посадка $pickup м, высадка $dropoff м';
  }

  @override
  String get myTrips => 'Мои поездки';

  @override
  String get noTrips => 'Вы ещё не публиковали поездок';

  @override
  String get publishTrip => 'Опубликовать поездку';

  @override
  String get publish => 'Опубликовать';

  @override
  String get driverApprovalNeeded =>
      'Чтобы публиковать поездки, нужна одобренная заявка водителя';

  @override
  String get startPoint => 'Начало маршрута';

  @override
  String get endPoint => 'Конец маршрута';

  @override
  String get pickupPoint => 'Откуда';

  @override
  String get dropoffPoint => 'Куда';

  @override
  String get choosePoint => 'Выбрать это место';

  @override
  String get pointNotChosen => 'Выберите на карте';

  @override
  String get pointRequired => 'Выберите точку';

  @override
  String get departAt => 'Время выезда';

  @override
  String get freeSeats => 'Свободные места';

  @override
  String get people => 'Сколько человек';

  @override
  String get pricePerPerson => 'Цена за человека, сум';

  @override
  String priceSum(String amount) {
    return '$amount сум';
  }

  @override
  String seatsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count места',
      many: '$count мест',
      few: '$count места',
      one: '$count место',
    );
    return '$_temp0';
  }

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count человека',
      many: '$count человек',
      few: '$count человека',
      one: '$count человек',
    );
    return '$_temp0';
  }

  @override
  String radiusValue(double km) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return 'Радиус: $kmString км';
  }

  @override
  String get radiusHint =>
      'Вас увидят пассажиры в пределах этого расстояния от маршрута';

  @override
  String get saveRoute => 'Сохранить как постоянный маршрут';

  @override
  String get routeName => 'Название маршрута';

  @override
  String get back => 'Назад';

  @override
  String get cancel => 'Отменить';

  @override
  String get cancelled => 'Отменено';

  @override
  String get tripPlanned => 'Запланирована';

  @override
  String get tripActive => 'В пути';

  @override
  String get tripCompleted => 'Завершена';

  @override
  String get requestOpen => 'Активна';

  @override
  String get requestMatched => 'Договорились';

  @override
  String get requestExpired => 'Истекла';

  @override
  String get mapTerms => 'Условия Яндекс Карт';

  @override
  String get errorDepartureInPast => 'Время выезда уже прошло';

  @override
  String get errorRouteNotFound =>
      'Между этими точками нет автомобильной дороги';

  @override
  String get errorRoutingUnavailable =>
      'Расчёт маршрута временно недоступен, попробуйте позже';

  @override
  String get errorSamePoints => 'Точки посадки и высадки должны отличаться';

  @override
  String get errorListingClosed => 'Объявление уже закрыто';
}
