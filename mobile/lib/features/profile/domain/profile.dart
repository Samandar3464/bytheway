import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/language/app_language.dart';

part 'profile.freezed.dart';
part 'profile.g.dart';

@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required String id,
    required String firstName,

    /// Ro'yxatdan o'tib bo'lmagan bo'lsa, kelmaydi.
    required String? lastName,
    required DateTime? birthDate,
    required String phone,
    required AppLanguage language,
    required String? photoId,
  }) = _Profile;

  const Profile._();

  factory Profile.fromJson(Map<String, dynamic> json) =>
      _$ProfileFromJson(json);

  bool get isRegistered => lastName != null && birthDate != null;

  String get fullName => [firstName, ?lastName].join(' ');

  PersonalDetails get details => PersonalDetails(
    firstName: firstName,
    lastName: lastName ?? '',
    birthDate: birthDate,
    language: language,
  );
}

/// Odam o'zi yozadigan ma'lumot.
class PersonalDetails {
  const PersonalDetails({
    required this.language,
    this.firstName = '',
    this.lastName = '',
    this.birthDate,
  });

  final String firstName;
  final String lastName;
  final DateTime? birthDate;
  final AppLanguage language;
}

int ageOn(DateTime day, DateTime birthDate) {
  final hadBirthday =
      day.month > birthDate.month ||
      (day.month == birthDate.month && day.day >= birthDate.day);
  return day.year - birthDate.year - (hadBirthday ? 0 : 1);
}
