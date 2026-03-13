// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ride_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RideModelImpl _$$RideModelImplFromJson(Map<String, dynamic> json) =>
    _$RideModelImpl(
      rideId: json['rideId'] as String,
      driverId: json['driverId'] as String,
      driverName: json['driverName'] as String,
      driverPhotoUrl: json['driverPhotoUrl'] as String?,
      pickupAddress: json['pickupAddress'] as String,
      destinationAddress: json['destinationAddress'] as String,
      pickupLat: (json['pickupLat'] as num?)?.toDouble(),
      pickupLng: (json['pickupLng'] as num?)?.toDouble(),
      destinationLat: (json['destinationLat'] as num?)?.toDouble(),
      destinationLng: (json['destinationLng'] as num?)?.toDouble(),
      encodedPolyline: json['encodedPolyline'] as String?,
      distanceText: json['distanceText'] as String?,
      durationText: json['durationText'] as String?,
      driverCurrentLat: (json['driverCurrentLat'] as num?)?.toDouble(),
      driverCurrentLng: (json['driverCurrentLng'] as num?)?.toDouble(),
      departureTime: DateTime.parse(json['departureTime'] as String),
      fare: (json['fare'] as num).toInt(),
      status: json['status'] as String,
      vehicleType: json['vehicleType'] as String,
      passengerId: json['passengerId'] as String?,
      passengerName: json['passengerName'] as String?,
      otp: json['otp'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$RideModelImplToJson(_$RideModelImpl instance) =>
    <String, dynamic>{
      'rideId': instance.rideId,
      'driverId': instance.driverId,
      'driverName': instance.driverName,
      'driverPhotoUrl': instance.driverPhotoUrl,
      'pickupAddress': instance.pickupAddress,
      'destinationAddress': instance.destinationAddress,
      'pickupLat': instance.pickupLat,
      'pickupLng': instance.pickupLng,
      'destinationLat': instance.destinationLat,
      'destinationLng': instance.destinationLng,
      'encodedPolyline': instance.encodedPolyline,
      'distanceText': instance.distanceText,
      'durationText': instance.durationText,
      'driverCurrentLat': instance.driverCurrentLat,
      'driverCurrentLng': instance.driverCurrentLng,
      'departureTime': instance.departureTime.toIso8601String(),
      'fare': instance.fare,
      'status': instance.status,
      'vehicleType': instance.vehicleType,
      'passengerId': instance.passengerId,
      'passengerName': instance.passengerName,
      'otp': instance.otp,
      'createdAt': instance.createdAt?.toIso8601String(),
    };
