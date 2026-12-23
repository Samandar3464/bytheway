import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile.freezed.dart';
part 'profile.g.dart';

enum ProfileLanguage {
  @JsonValue('UZ')
  uz('UZ', "O'zbekcha"),
  @JsonValue('RU')
  ru('RU', 'Русский');

  const ProfileLanguage(this.code, this.title);

  final String code;
  final String title;
}

@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required String id,
    required String name,
    required String phone,
    required ProfileLanguage language,
    required String? photoId,
  }) = _Profile;

  factory Profile.fromJson(Map<String, dynamic> json) =>
      _$ProfileFromJson(json);
}
