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
  String get statusRejected => 'Заявка отклонена';

  @override
  String get fieldRequired => 'Обязательное поле';

  @override
  String get plateInvalid => 'Неверный номер';

  @override
  String get errorNetwork => 'Нет подключения к интернету';

  @override
  String get errorTooManyRequests =>
      'Слишком много попыток. Попробуйте немного позже';

  @override
  String get errorUnknown => 'Произошла ошибка, попробуйте ещё раз';

  @override
  String get errorBlocked => 'Ваш аккаунт заблокирован';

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
  String get noRequests => 'Заявок пока нет';

  @override
  String get noRequestsHint =>
      'Укажите маршрут, и вы увидите подходящих водителей';

  @override
  String get findDriver => 'Найти водителя';

  @override
  String get search => 'Найти';

  @override
  String get matchingDrivers => 'Подходящие водители';

  @override
  String get noMatches => 'Подходящих водителей пока нет';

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
  String get saveTemplate => 'Сохранить как шаблон';

  @override
  String get templateName => 'Название шаблона';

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

  @override
  String get negotiations => 'Сделки';

  @override
  String get offers => 'Предложения';

  @override
  String get bookings => 'Договорённости';

  @override
  String get noOffers => 'Предложений пока нет';

  @override
  String get noBookings => 'Договорённостей пока нет';

  @override
  String get offerPrice => 'Предложить цену';

  @override
  String get offerSent => 'Предложение отправлено';

  @override
  String offerAwaitsYou(String time) {
    return 'Ждёт вашего ответа до $time';
  }

  @override
  String offerAwaitsThem(String time) {
    return 'Ждём ответа до $time';
  }

  @override
  String get offerAccepted => 'Принято';

  @override
  String get offerRejected => 'Отклонено';

  @override
  String get offerCountered => 'Предложена другая цена';

  @override
  String get accept => 'Принять';

  @override
  String get reject => 'Отклонить';

  @override
  String get ownPrice => 'Другая цена';

  @override
  String get bookingNoShow => 'Пассажир не пришёл';

  @override
  String get cancelBookingQuestion => 'Отменить договорённость?';

  @override
  String get cancelBookingHint => 'Вернуть её нельзя';

  @override
  String get cancelTripQuestion => 'Отменить поездку?';

  @override
  String get cancelTripHint =>
      'Договорённости с пассажирами тоже отменятся. Вернуть поездку нельзя';

  @override
  String get cancelRequestQuestion => 'Отменить объявление?';

  @override
  String get cancelRequestHint =>
      'Предложения по нему тоже закроются. Вернуть его нельзя';

  @override
  String get confirmCancel => 'Да, отменить';

  @override
  String get matchingPassengers => 'Пассажиры по пути';

  @override
  String get noPassengers => 'Подходящих пассажиров пока нет';

  @override
  String extraDistance(double km) {
    final intl.NumberFormat kmNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String kmString = kmNumberFormat.format(km);

    return 'Дополнительный путь: $kmString км';
  }

  @override
  String get extraDistanceUnknown => 'Дополнительный путь пока неизвестен';

  @override
  String get errorOfferExpired => 'Срок предложения истёк';

  @override
  String get errorOfferClosed => 'Предложение уже закрыто';

  @override
  String get errorOfferAlreadyPending =>
      'Уже есть предложение без ответа, оно в разделе «Сделки»';

  @override
  String get errorRouteMismatch => 'Маршрут или время больше не совпадают';

  @override
  String get errorNoFreeSeats => 'Свободных мест не осталось';

  @override
  String get errorBookingClosed => 'Эту договорённость уже нельзя отменить';

  @override
  String get view => 'Открыть';

  @override
  String get liveOfferReceived => 'Новое предложение цены';

  @override
  String get liveOfferAccepted => 'Ваше предложение приняли';

  @override
  String get liveBookingCancelled => 'Договорённость отменена';

  @override
  String get liveMatchFound => 'Появился водитель по пути';

  @override
  String get liveDriverRevoked => 'Ваше разрешение водителя приостановлено';

  @override
  String get liveTripCancelled => 'Администратор отменил вашу поездку';

  @override
  String get liveRideRequestCancelled => 'Администратор закрыл ваше объявление';

  @override
  String get trip => 'Поездка';

  @override
  String get startTrip => 'Начать поездку';

  @override
  String get completeTrip => 'Завершить поездку';

  @override
  String get openRoute => 'Открыть маршрут';

  @override
  String get markPickedUp => 'Сел';

  @override
  String get markDroppedOff => 'Вышел';

  @override
  String get markNoShow => 'Не пришёл';

  @override
  String get locationRequired =>
      'Чтобы начать поездку, включите GPS и разрешите доступ к геолокации';

  @override
  String get trackingTitle => 'Поездка продолжается';

  @override
  String get trackingText => 'Пассажиры видят, когда вы приедете';

  @override
  String get driverNotStarted => 'Водитель ещё не выехал';

  @override
  String get driverPlaceLoading => 'Определяем, где водитель…';

  @override
  String get driverPlaceUnknown => 'Сейчас не удалось узнать, где водитель';

  @override
  String driverApproaching(double km, int minutes) {
    final intl.NumberFormat kmNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String kmString = kmNumberFormat.format(km);

    return 'Водитель в $kmString км от вас, примерно $minutes мин';
  }

  @override
  String get driverArrived => 'Водитель на месте';

  @override
  String driverSignalLost(String time) {
    return 'Нет связи с водителем, последнее сообщение $time';
  }

  @override
  String get liveDriverDeparted => 'Ваш водитель выехал';

  @override
  String get livePassengerFound => 'По пути есть новый пассажир';

  @override
  String get errorTripNotStarted => 'Сначала начните поездку';

  @override
  String get errorStatusChanged => 'Статус изменился, обновите список';

  @override
  String get errorAnotherTripActive => 'Сначала завершите текущую поездку';

  @override
  String get errorPassengersLeft =>
      'Отметьте, что все пассажиры вышли или не пришли';

  @override
  String get errorPassengerOnBoard =>
      'В машине пассажир, отменить поездку нельзя';

  @override
  String get errorNoShowTooEarly =>
      'Подождите ещё немного после назначенного времени';

  @override
  String get rating => 'Рейтинг';

  @override
  String get noRating => 'Пока без оценок';

  @override
  String get rate => 'Оценить';

  @override
  String get rateRide => 'Как прошла поездка?';

  @override
  String get commentOptional => 'Комментарий (необязательно)';

  @override
  String yourRating(int score) {
    return 'Ваша оценка: $score';
  }

  @override
  String get errorAlreadyRated => 'Вы уже оценили эту поездку';

  @override
  String get complain => 'Пожаловаться';

  @override
  String get complaintReason => 'Причина';

  @override
  String get whatHappened => 'Что случилось?';

  @override
  String get complaintSent => 'Жалоба отправлена, её рассмотрит администратор';

  @override
  String get reasonNoShow => 'Не пришёл';

  @override
  String get reasonUnsafeDriving => 'Опасно водил';

  @override
  String get reasonRudeBehavior => 'Грубо себя вёл';

  @override
  String get reasonPriceChanged => 'Изменил согласованную цену';

  @override
  String get reasonOther => 'Другая причина';

  @override
  String get errorAlreadyComplained => 'Ваша жалоба на эту поездку уже принята';

  @override
  String get shareRide => 'Поделиться';

  @override
  String get shareIntro => 'Я в поездке через ByTheWay.';

  @override
  String shareDriver(String name) {
    return 'Водитель: $name';
  }

  @override
  String sharePassenger(String name) {
    return 'Пассажир: $name';
  }

  @override
  String shareVehicle(String vehicle) {
    return 'Машина: $vehicle';
  }

  @override
  String sharePickupTime(String time) {
    return 'Время посадки: $time';
  }

  @override
  String shareRoute(String link) {
    return 'Маршрут: $link';
  }

  @override
  String get loginPhone => 'Ваш номер телефона';

  @override
  String get loginPhoneInvalid => 'Введите номер полностью';

  @override
  String get loginGetCode => 'Получить код';

  @override
  String get loginBotSteps =>
      'Откройте нашего Telegram-бота, нажмите «Старт» и «Отправить номер». Введите здесь код из 6 цифр, который пришлёт бот.';

  @override
  String get loginCodeSent => 'Наш Telegram-бот отправил вам код из 6 цифр.';

  @override
  String get loginOpenBot => 'Открыть Telegram-бота';

  @override
  String get loginNoCode => 'Код не пришёл, открыть бота';

  @override
  String get loginCode => 'Код';

  @override
  String get loginCodeLength => 'Введите 6 цифр';

  @override
  String get loginEnter => 'Войти';

  @override
  String get loginChangePhone => 'Изменить номер';

  @override
  String get errorLoginCode => 'Неверный код';

  @override
  String get errorLoginExpired => 'Код устарел, получите новый';

  @override
  String get errorBotUnavailable =>
      'Telegram-бот сейчас не работает, попробуйте позже';

  @override
  String get errorTelegramNotOpened => 'Не удалось открыть Telegram';

  @override
  String get myLocation => 'Моё местоположение';

  @override
  String get myLocationNotAllowed =>
      'Включите GPS и разрешите доступ к местоположению';

  @override
  String get myLocationNotFound =>
      'Не удалось определить местоположение, попробуйте ещё раз';

  @override
  String get openInMaps => 'Открыть в Картах';

  @override
  String get pullToRefresh => 'Потяните вниз, чтобы обновить';

  @override
  String rejectionReason(String reason) {
    return 'Причина: $reason';
  }

  @override
  String get vehicleModelHint => 'Например: Chevrolet Cobalt';

  @override
  String get errorNetworkHint => 'Проверьте подключение и попробуйте ещё раз';

  @override
  String get radius => 'Радиус';

  @override
  String kilometers(double km) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return '$kmString км';
  }

  @override
  String get openTrip => 'Открыть поездку';

  @override
  String get nextPassenger => 'Следующий пассажир';

  @override
  String get call => 'Позвонить';

  @override
  String get detailsHint => 'Опишите подробнее';

  @override
  String get commentHint => 'Напишите отзыв';

  @override
  String get showOnMap => 'Показать на карте';

  @override
  String get passengerPickup => 'Здесь пассажир садится';

  @override
  String get passengerDropoff => 'Здесь пассажир выходит';

  @override
  String get addPhoto => 'Добавить фото';

  @override
  String get changePhoto => 'Заменить';

  @override
  String get removePhoto => 'Удалить';

  @override
  String get errorPhotoTooLarge => 'Фото слишком большое, выберите другое';

  @override
  String get firstName => 'Имя';

  @override
  String get lastName => 'Фамилия';

  @override
  String get birthDate => 'Дата рождения';

  @override
  String get chooseDate => 'Выберите дату';

  @override
  String ageYears(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age лет',
      few: '$age года',
      one: '$age год',
    );
    return '$_temp0';
  }

  @override
  String get registrationTitle => 'О себе';

  @override
  String get registrationHint =>
      'Имя и фамилию увидит тот, с кем вы договариваетесь о поездке. Дату рождения не увидит никто.';

  @override
  String get continueText => 'Продолжить';

  @override
  String get edit => 'Изменить';

  @override
  String get personalDetails => 'Личные данные';

  @override
  String get roleQuestion => 'Кто вы в приложении сейчас?';

  @override
  String get myRequest => 'Моя заявка';

  @override
  String get openBooking => 'Открыть поездку';

  @override
  String get showDriverOnMap => 'Водитель на карте';

  @override
  String get yourPickup => 'Место вашей посадки';

  @override
  String get agreedPassengers => 'Согласованные пассажиры';

  @override
  String get noTripOffers => 'Пока нет предложений и пассажиров';

  @override
  String get templates => 'Шаблоны';

  @override
  String get noTemplates => 'Шаблонов пока нет';

  @override
  String get noTemplatesHint =>
      'Заполните частый маршрут на странице объявления и нажмите «Сохранить как шаблон». В следующий раз останется выбрать время.';

  @override
  String get publishAgain => 'Разместить';

  @override
  String get delete => 'Удалить';

  @override
  String get deleteTemplate => 'Удалить шаблон?';

  @override
  String get placeNameLoading => 'Определяем место…';

  @override
  String get placeWithoutName => 'Место на карте';

  @override
  String get addressSource => 'Адреса: © OpenStreetMap';

  @override
  String get sendRequest => 'Отправить запрос';

  @override
  String driverIsHere(String time) {
    return 'Водитель сейчас здесь, данные на $time';
  }

  @override
  String driverStartsHere(String time) {
    return 'Водитель выезжает отсюда в $time';
  }

  @override
  String get errorTripNotMatching =>
      'Эта поездка больше не подходит вашему объявлению';

  @override
  String get followCar => 'Вернуться к машине';

  @override
  String get changePlace => 'Изменить место';

  @override
  String get changePlaceClosesOffers =>
      'Если место изменится, предложения без ответа закроются: цена в них названа для старого места.';

  @override
  String get extend => 'Продлить';

  @override
  String get extendRequestQuestion => 'Сколько ещё подождёте?';

  @override
  String requestVisibleUntil(String time) {
    return 'Водители видят до $time';
  }

  @override
  String get requestHidden =>
      'Водители не видят. Без продления отменится через полчаса';

  @override
  String get liveRideRequestExpiring =>
      'Время объявления заканчивается, вы ещё ждёте?';

  @override
  String minutesCount(int count) {
    return '$count мин';
  }
}
