import 'dart:ui';

import 'package:json_annotation/json_annotation.dart';

enum AppLanguage {
  @JsonValue('UZ')
  uz('UZ', "O'zbekcha", Locale('uz')),
  @JsonValue('RU')
  ru('RU', 'Русский', Locale('ru'));

  const AppLanguage(this.code, this.title, this.locale);

  final String code;
  final String title;
  final Locale locale;
}
