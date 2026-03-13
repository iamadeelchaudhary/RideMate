// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$VehicleModelImpl _$$VehicleModelImplFromJson(Map<String, dynamic> json) =>
    _$VehicleModelImpl(
      type: json['type'] as String,
      modelName: json['modelName'] as String,
      plateNumber: json['plateNumber'] as String,
    );

Map<String, dynamic> _$$VehicleModelImplToJson(_$VehicleModelImpl instance) =>
    <String, dynamic>{
      'type': instance.type,
      'modelName': instance.modelName,
      'plateNumber': instance.plateNumber,
    };

_$UserModelImpl _$$UserModelImplFromJson(Map<String, dynamic> json) =>
    _$UserModelImpl(
      uid: json['uid'] as String,
      phone: json['phone'] as String,
      name: json['name'] as String?,
      enrollmentNumber: json['enrollmentNumber'] as String?,
      idCardUrl: json['idCardUrl'] as String?,
      profilePhotoUrl: json['profilePhotoUrl'] as String?,
      role: json['role'] as String?,
      userType: json['userType'] as String?,
      fcmToken: json['fcmToken'] as String?,
      isVerified: json['isVerified'] as bool? ?? false,
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      totalRides: (json['totalRides'] as num?)?.toInt() ?? 0,
      vehicle: json['vehicle'] == null
          ? null
          : VehicleModel.fromJson(json['vehicle'] as Map<String, dynamic>),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$UserModelImplToJson(_$UserModelImpl instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'phone': instance.phone,
      'name': instance.name,
      'enrollmentNumber': instance.enrollmentNumber,
      'idCardUrl': instance.idCardUrl,
      'profilePhotoUrl': instance.profilePhotoUrl,
      'role': instance.role,
      'userType': instance.userType,
      'fcmToken': instance.fcmToken,
      'isVerified': instance.isVerified,
      'rating': instance.rating,
      'totalRides': instance.totalRides,
      'vehicle': instance.vehicle?.toJson(),
      'createdAt': instance.createdAt?.toIso8601String(),
    };
