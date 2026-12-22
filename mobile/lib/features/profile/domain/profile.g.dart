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
  photoUrl: json['photoUrl'] as String?,
);

Map<String, dynamic> _$ProfileToJson(_Profile instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'phone': instance.phone,
  'language': _$ProfileLanguageEnumMap[instance.language]!,
  'photoUrl': instance.photoUrl,
};

const _$ProfileLanguageEnumMap = {
  ProfileLanguage.uz: 'UZ',
  ProfileLanguage.ru: 'RU',
};
