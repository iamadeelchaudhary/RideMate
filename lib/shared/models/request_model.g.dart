// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RequestModelImpl _$$RequestModelImplFromJson(Map<String, dynamic> json) =>
    _$RequestModelImpl(
      requestId: json['requestId'] as String,
      rideId: json['rideId'] as String,
      passengerId: json['passengerId'] as String,
      passengerName: json['passengerName'] as String,
      passengerPhotoUrl: json['passengerPhotoUrl'] as String?,
      passengerRating: (json['passengerRating'] as num?)?.toDouble() ?? 5.0,
      status: json['status'] as String,
      requestedAt: DateTime.parse(json['requestedAt'] as String),
    );

Map<String, dynamic> _$$RequestModelImplToJson(_$RequestModelImpl instance) =>
    <String, dynamic>{
      'requestId': instance.requestId,
      'rideId': instance.rideId,
      'passengerId': instance.passengerId,
      'passengerName': instance.passengerName,
      'passengerPhotoUrl': instance.passengerPhotoUrl,
      'passengerRating': instance.passengerRating,
      'status': instance.status,
      'requestedAt': instance.requestedAt.toIso8601String(),
    };
