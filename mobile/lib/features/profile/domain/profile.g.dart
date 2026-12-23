// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Profile _$ProfileFromJson(Map<String, dynamic> json) => _Profile(
  id: json['id'] as String,
  name: json['name'] as String,
  phone: json['phone'] as String,
  language: $enumDecode(_$ProfileLanguageEnumMap, json['language']),
  photoId: json['photoId'] as String?,
);

Map<String, dynamic> _$ProfileToJson(_Profile instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'phone': instance.phone,
  'language': _$ProfileLanguageEnumMap[instance.language]!,
  'photoId': instance.photoId,
};

const _$ProfileLanguageEnumMap = {
  ProfileLanguage.uz: 'UZ',
  ProfileLanguage.ru: 'RU',
};
