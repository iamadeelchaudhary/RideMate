// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'passenger_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PassengerRequestModelImpl _$$PassengerRequestModelImplFromJson(
        Map<String, dynamic> json) =>
    _$PassengerRequestModelImpl(
      requestId: json['requestId'] as String,
      passengerId: json['passengerId'] as String,
      passengerName: json['passengerName'] as String,
      passengerPhotoUrl: json['passengerPhotoUrl'] as String?,
      pickupAddress: json['pickupAddress'] as String,
      destinationAddress: json['destinationAddress'] as String,
      pickupLat: (json['pickupLat'] as num?)?.toDouble(),
      pickupLng: (json['pickupLng'] as num?)?.toDouble(),
      destinationLat: (json['destinationLat'] as num?)?.toDouble(),
      destinationLng: (json['destinationLng'] as num?)?.toDouble(),
      departureTime: DateTime.parse(json['departureTime'] as String),
      status: json['status'] as String,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$PassengerRequestModelImplToJson(
        _$PassengerRequestModelImpl instance) =>
    <String, dynamic>{
      'requestId': instance.requestId,
      'passengerId': instance.passengerId,
      'passengerName': instance.passengerName,
      'passengerPhotoUrl': instance.passengerPhotoUrl,
      'pickupAddress': instance.pickupAddress,
      'destinationAddress': instance.destinationAddress,
      'pickupLat': instance.pickupLat,
      'pickupLng': instance.pickupLng,
      'destinationLat': instance.destinationLat,
      'destinationLng': instance.destinationLng,
      'departureTime': instance.departureTime.toIso8601String(),
      'status': instance.status,
      'createdAt': instance.createdAt?.toIso8601String(),
    };
