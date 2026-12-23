// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Profile _$ProfileFromJson(Map<String, dynamic> json) => _Profile(
  id: json['id'] as String,
  firstName: json['firstName'] as String,
  lastName: json['lastName'] as String?,
  birthDate: json['birthDate'] == null
      ? null
      : DateTime.parse(json['birthDate'] as String),
  phone: json['phone'] as String,
  language: $enumDecode(_$AppLanguageEnumMap, json['language']),
  photoId: json['photoId'] as String?,
);

Map<String, dynamic> _$ProfileToJson(_Profile instance) => <String, dynamic>{
  'id': instance.id,
  'firstName': instance.firstName,
  'lastName': instance.lastName,
  'birthDate': instance.birthDate?.toIso8601String(),
  'phone': instance.phone,
  'language': _$AppLanguageEnumMap[instance.language]!,
  'photoId': instance.photoId,
};

const _$AppLanguageEnumMap = {AppLanguage.uz: 'UZ', AppLanguage.ru: 'RU'};
