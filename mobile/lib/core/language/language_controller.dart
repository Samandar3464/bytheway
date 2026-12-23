import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences/preference_store.dart';
import 'app_language.dart';

/// Ilova tili. Saqlangani o'qilguncha va hali tanlanmagan bo'lsa, telefon tili.
class LanguageController extends Notifier<AppLanguage> {
  bool _chosen = false;

  @override
  AppLanguage build() {
    unawaited(_restore());
    return _ofPhone();
  }

  Future<void> choose(AppLanguage language) async {
    _chosen = true;
    if (language == state) return;
    state = language;
    await ref
        .read(preferenceStoreProvider)
        .write(Preference.language, language.code);
  }

  Future<void> _restore() async {
    final code = await ref
        .read(preferenceStoreProvider)
        .read(Preference.language);
    final saved = AppLanguage.values.where((it) => it.code == code).firstOrNull;
    if (saved != null && ref.mounted && !_chosen) state = saved;
  }

  static AppLanguage _ofPhone() {
    final code = PlatformDispatcher.instance.locale.languageCode;
    return code == 'ru' ? AppLanguage.ru : AppLanguage.uz;
  }
}

final languageProvider = NotifierProvider<LanguageController, AppLanguage>(
  LanguageController.new,
);
