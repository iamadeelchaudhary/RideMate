// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ride_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

RideModel _$RideModelFromJson(Map<String, dynamic> json) {
  return _RideModel.fromJson(json);
}

/// @nodoc
mixin _$RideModel {
  String get rideId => throw _privateConstructorUsedError;
  String get driverId => throw _privateConstructorUsedError;
  String get driverName => throw _privateConstructorUsedError;
  String? get driverPhotoUrl => throw _privateConstructorUsedError;
  String get pickupAddress => throw _privateConstructorUsedError;
  String get destinationAddress => throw _privateConstructorUsedError;
  double? get pickupLat => throw _privateConstructorUsedError;
  double? get pickupLng => throw _privateConstructorUsedError;
  double? get destinationLat => throw _privateConstructorUsedError;
  double? get destinationLng =>
      throw _privateConstructorUsedError; // NEW: Routing Data
  String? get encodedPolyline => throw _privateConstructorUsedError;
  String? get distanceText => throw _privateConstructorUsedError;
  String? get durationText => throw _privateConstructorUsedError;
  double? get driverCurrentLat => throw _privateConstructorUsedError;
  double? get driverCurrentLng => throw _privateConstructorUsedError;
  DateTime get departureTime => throw _privateConstructorUsedError;
  int get fare => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  String get vehicleType => throw _privateConstructorUsedError;
  String? get passengerId => throw _privateConstructorUsedError;
  String? get passengerName => throw _privateConstructorUsedError;
  String? get otp => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $RideModelCopyWith<RideModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RideModelCopyWith<$Res> {
  factory $RideModelCopyWith(RideModel value, $Res Function(RideModel) then) =
      _$RideModelCopyWithImpl<$Res, RideModel>;
  @useResult
  $Res call(
      {String rideId,
      String driverId,
      String driverName,
      String? driverPhotoUrl,
      String pickupAddress,
      String destinationAddress,
      double? pickupLat,
      double? pickupLng,
      double? destinationLat,
      double? destinationLng,
      String? encodedPolyline,
      String? distanceText,
      String? durationText,
      double? driverCurrentLat,
      double? driverCurrentLng,
      DateTime departureTime,
      int fare,
      String status,
      String vehicleType,
      String? passengerId,
      String? passengerName,
      String? otp,
      DateTime? createdAt});
}

/// @nodoc
class _$RideModelCopyWithImpl<$Res, $Val extends RideModel>
    implements $RideModelCopyWith<$Res> {
  _$RideModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? rideId = null,
    Object? driverId = null,
    Object? driverName = null,
    Object? driverPhotoUrl = freezed,
    Object? pickupAddress = null,
    Object? destinationAddress = null,
    Object? pickupLat = freezed,
    Object? pickupLng = freezed,
    Object? destinationLat = freezed,
    Object? destinationLng = freezed,
    Object? encodedPolyline = freezed,
    Object? distanceText = freezed,
    Object? durationText = freezed,
    Object? driverCurrentLat = freezed,
    Object? driverCurrentLng = freezed,
    Object? departureTime = null,
    Object? fare = null,
    Object? status = null,
    Object? vehicleType = null,
    Object? passengerId = freezed,
    Object? passengerName = freezed,
    Object? otp = freezed,
    Object? createdAt = freezed,
  }) {
    return _then(_value.copyWith(
      rideId: null == rideId
          ? _value.rideId
          : rideId // ignore: cast_nullable_to_non_nullable
              as String,
      driverId: null == driverId
          ? _value.driverId
          : driverId // ignore: cast_nullable_to_non_nullable
              as String,
      driverName: null == driverName
          ? _value.driverName
          : driverName // ignore: cast_nullable_to_non_nullable
              as String,
      driverPhotoUrl: freezed == driverPhotoUrl
          ? _value.driverPhotoUrl
          : driverPhotoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      pickupAddress: null == pickupAddress
          ? _value.pickupAddress
          : pickupAddress // ignore: cast_nullable_to_non_nullable
              as String,
      destinationAddress: null == destinationAddress
          ? _value.destinationAddress
          : destinationAddress // ignore: cast_nullable_to_non_nullable
              as String,
      pickupLat: freezed == pickupLat
          ? _value.pickupLat
          : pickupLat // ignore: cast_nullable_to_non_nullable
              as double?,
      pickupLng: freezed == pickupLng
          ? _value.pickupLng
          : pickupLng // ignore: cast_nullable_to_non_nullable
              as double?,
      destinationLat: freezed == destinationLat
          ? _value.destinationLat
          : destinationLat // ignore: cast_nullable_to_non_nullable
              as double?,
      destinationLng: freezed == destinationLng
          ? _value.destinationLng
          : destinationLng // ignore: cast_nullable_to_non_nullable
              as double?,
      encodedPolyline: freezed == encodedPolyline
          ? _value.encodedPolyline
          : encodedPolyline // ignore: cast_nullable_to_non_nullable
              as String?,
      distanceText: freezed == distanceText
          ? _value.distanceText
          : distanceText // ignore: cast_nullable_to_non_nullable
              as String?,
      durationText: freezed == durationText
          ? _value.durationText
          : durationText // ignore: cast_nullable_to_non_nullable
              as String?,
      driverCurrentLat: freezed == driverCurrentLat
          ? _value.driverCurrentLat
          : driverCurrentLat // ignore: cast_nullable_to_non_nullable
              as double?,
      driverCurrentLng: freezed == driverCurrentLng
          ? _value.driverCurrentLng
          : driverCurrentLng // ignore: cast_nullable_to_non_nullable
              as double?,
      departureTime: null == departureTime
          ? _value.departureTime
          : departureTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      fare: null == fare
          ? _value.fare
          : fare // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleType: null == vehicleType
          ? _value.vehicleType
          : vehicleType // ignore: cast_nullable_to_non_nullable
              as String,
      passengerId: freezed == passengerId
          ? _value.passengerId
          : passengerId // ignore: cast_nullable_to_non_nullable
              as String?,
      passengerName: freezed == passengerName
          ? _value.passengerName
          : passengerName // ignore: cast_nullable_to_non_nullable
              as String?,
      otp: freezed == otp
          ? _value.otp
          : otp // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RideModelImplCopyWith<$Res>
    implements $RideModelCopyWith<$Res> {
  factory _$$RideModelImplCopyWith(
          _$RideModelImpl value, $Res Function(_$RideModelImpl) then) =
      __$$RideModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String rideId,
      String driverId,
      String driverName,
      String? driverPhotoUrl,
      String pickupAddress,
      String destinationAddress,
      double? pickupLat,
      double? pickupLng,
      double? destinationLat,
      double? destinationLng,
      String? encodedPolyline,
      String? distanceText,
      String? durationText,
      double? driverCurrentLat,
      double? driverCurrentLng,
      DateTime departureTime,
      int fare,
      String status,
      String vehicleType,
      String? passengerId,
      String? passengerName,
      String? otp,
      DateTime? createdAt});
}

/// @nodoc
class __$$RideModelImplCopyWithImpl<$Res>
    extends _$RideModelCopyWithImpl<$Res, _$RideModelImpl>
    implements _$$RideModelImplCopyWith<$Res> {
  __$$RideModelImplCopyWithImpl(
      _$RideModelImpl _value, $Res Function(_$RideModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? rideId = null,
    Object? driverId = null,
    Object? driverName = null,
    Object? driverPhotoUrl = freezed,
    Object? pickupAddress = null,
    Object? destinationAddress = null,
    Object? pickupLat = freezed,
    Object? pickupLng = freezed,
    Object? destinationLat = freezed,
    Object? destinationLng = freezed,
    Object? encodedPolyline = freezed,
    Object? distanceText = freezed,
    Object? durationText = freezed,
    Object? driverCurrentLat = freezed,
    Object? driverCurrentLng = freezed,
    Object? departureTime = null,
    Object? fare = null,
    Object? status = null,
    Object? vehicleType = null,
    Object? passengerId = freezed,
    Object? passengerName = freezed,
    Object? otp = freezed,
    Object? createdAt = freezed,
  }) {
    return _then(_$RideModelImpl(
      rideId: null == rideId
          ? _value.rideId
          : rideId // ignore: cast_nullable_to_non_nullable
              as String,
      driverId: null == driverId
          ? _value.driverId
          : driverId // ignore: cast_nullable_to_non_nullable
              as String,
      driverName: null == driverName
          ? _value.driverName
          : driverName // ignore: cast_nullable_to_non_nullable
              as String,
      driverPhotoUrl: freezed == driverPhotoUrl
          ? _value.driverPhotoUrl
          : driverPhotoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      pickupAddress: null == pickupAddress
          ? _value.pickupAddress
          : pickupAddress // ignore: cast_nullable_to_non_nullable
              as String,
      destinationAddress: null == destinationAddress
          ? _value.destinationAddress
          : destinationAddress // ignore: cast_nullable_to_non_nullable
              as String,
      pickupLat: freezed == pickupLat
          ? _value.pickupLat
          : pickupLat // ignore: cast_nullable_to_non_nullable
              as double?,
      pickupLng: freezed == pickupLng
          ? _value.pickupLng
          : pickupLng // ignore: cast_nullable_to_non_nullable
              as double?,
      destinationLat: freezed == destinationLat
          ? _value.destinationLat
          : destinationLat // ignore: cast_nullable_to_non_nullable
              as double?,
      destinationLng: freezed == destinationLng
          ? _value.destinationLng
          : destinationLng // ignore: cast_nullable_to_non_nullable
              as double?,
      encodedPolyline: freezed == encodedPolyline
          ? _value.encodedPolyline
          : encodedPolyline // ignore: cast_nullable_to_non_nullable
              as String?,
      distanceText: freezed == distanceText
          ? _value.distanceText
          : distanceText // ignore: cast_nullable_to_non_nullable
              as String?,
      durationText: freezed == durationText
          ? _value.durationText
          : durationText // ignore: cast_nullable_to_non_nullable
              as String?,
      driverCurrentLat: freezed == driverCurrentLat
          ? _value.driverCurrentLat
          : driverCurrentLat // ignore: cast_nullable_to_non_nullable
              as double?,
      driverCurrentLng: freezed == driverCurrentLng
          ? _value.driverCurrentLng
          : driverCurrentLng // ignore: cast_nullable_to_non_nullable
              as double?,
      departureTime: null == departureTime
          ? _value.departureTime
          : departureTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      fare: null == fare
          ? _value.fare
          : fare // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleType: null == vehicleType
          ? _value.vehicleType
          : vehicleType // ignore: cast_nullable_to_non_nullable
              as String,
      passengerId: freezed == passengerId
          ? _value.passengerId
          : passengerId // ignore: cast_nullable_to_non_nullable
              as String?,
      passengerName: freezed == passengerName
          ? _value.passengerName
          : passengerName // ignore: cast_nullable_to_non_nullable
              as String?,
      otp: freezed == otp
          ? _value.otp
          : otp // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RideModelImpl implements _RideModel {
  const _$RideModelImpl(
      {required this.rideId,
      required this.driverId,
      required this.driverName,
      this.driverPhotoUrl,
      required this.pickupAddress,
      required this.destinationAddress,
      this.pickupLat,
      this.pickupLng,
      this.destinationLat,
      this.destinationLng,
      this.encodedPolyline,
      this.distanceText,
      this.durationText,
      this.driverCurrentLat,
      this.driverCurrentLng,
      required this.departureTime,
      required this.fare,
      required this.status,
      required this.vehicleType,
      this.passengerId,
      this.passengerName,
      this.otp,
      this.createdAt});

  factory _$RideModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$RideModelImplFromJson(json);

  @override
  final String rideId;
  @override
  final String driverId;
  @override
  final String driverName;
  @override
  final String? driverPhotoUrl;
  @override
  final String pickupAddress;
  @override
  final String destinationAddress;
  @override
  final double? pickupLat;
  @override
  final double? pickupLng;
  @override
  final double? destinationLat;
  @override
  final double? destinationLng;
// NEW: Routing Data
  @override
  final String? encodedPolyline;
  @override
  final String? distanceText;
  @override
  final String? durationText;
  @override
  final double? driverCurrentLat;
  @override
  final double? driverCurrentLng;
  @override
  final DateTime departureTime;
  @override
  final int fare;
  @override
  final String status;
  @override
  final String vehicleType;
  @override
  final String? passengerId;
  @override
  final String? passengerName;
  @override
  final String? otp;
  @override
  final DateTime? createdAt;

  @override
  String toString() {
    return 'RideModel(rideId: $rideId, driverId: $driverId, driverName: $driverName, driverPhotoUrl: $driverPhotoUrl, pickupAddress: $pickupAddress, destinationAddress: $destinationAddress, pickupLat: $pickupLat, pickupLng: $pickupLng, destinationLat: $destinationLat, destinationLng: $destinationLng, encodedPolyline: $encodedPolyline, distanceText: $distanceText, durationText: $durationText, driverCurrentLat: $driverCurrentLat, driverCurrentLng: $driverCurrentLng, departureTime: $departureTime, fare: $fare, status: $status, vehicleType: $vehicleType, passengerId: $passengerId, passengerName: $passengerName, otp: $otp, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RideModelImpl &&
            (identical(other.rideId, rideId) || other.rideId == rideId) &&
            (identical(other.driverId, driverId) ||
                other.driverId == driverId) &&
            (identical(other.driverName, driverName) ||
                other.driverName == driverName) &&
            (identical(other.driverPhotoUrl, driverPhotoUrl) ||
                other.driverPhotoUrl == driverPhotoUrl) &&
            (identical(other.pickupAddress, pickupAddress) ||
                other.pickupAddress == pickupAddress) &&
            (identical(other.destinationAddress, destinationAddress) ||
                other.destinationAddress == destinationAddress) &&
            (identical(other.pickupLat, pickupLat) ||
                other.pickupLat == pickupLat) &&
            (identical(other.pickupLng, pickupLng) ||
                other.pickupLng == pickupLng) &&
            (identical(other.destinationLat, destinationLat) ||
                other.destinationLat == destinationLat) &&
            (identical(other.destinationLng, destinationLng) ||
                other.destinationLng == destinationLng) &&
            (identical(other.encodedPolyline, encodedPolyline) ||
                other.encodedPolyline == encodedPolyline) &&
            (identical(other.distanceText, distanceText) ||
                other.distanceText == distanceText) &&
            (identical(other.durationText, durationText) ||
                other.durationText == durationText) &&
            (identical(other.driverCurrentLat, driverCurrentLat) ||
                other.driverCurrentLat == driverCurrentLat) &&
            (identical(other.driverCurrentLng, driverCurrentLng) ||
                other.driverCurrentLng == driverCurrentLng) &&
            (identical(other.departureTime, departureTime) ||
                other.departureTime == departureTime) &&
            (identical(other.fare, fare) || other.fare == fare) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.vehicleType, vehicleType) ||
                other.vehicleType == vehicleType) &&
            (identical(other.passengerId, passengerId) ||
                other.passengerId == passengerId) &&
            (identical(other.passengerName, passengerName) ||
                other.passengerName == passengerName) &&
            (identical(other.otp, otp) || other.otp == otp) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        rideId,
        driverId,
        driverName,
        driverPhotoUrl,
        pickupAddress,
        destinationAddress,
        pickupLat,
        pickupLng,
        destinationLat,
        destinationLng,
        encodedPolyline,
        distanceText,
        durationText,
        driverCurrentLat,
        driverCurrentLng,
        departureTime,
        fare,
        status,
        vehicleType,
        passengerId,
        passengerName,
        otp,
        createdAt
      ]);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$RideModelImplCopyWith<_$RideModelImpl> get copyWith =>
      __$$RideModelImplCopyWithImpl<_$RideModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RideModelImplToJson(
      this,
    );
  }
}

abstract class _RideModel implements RideModel {
  const factory _RideModel(
      {required final String rideId,
      required final String driverId,
      required final String driverName,
      final String? driverPhotoUrl,
      required final String pickupAddress,
      required final String destinationAddress,
      final double? pickupLat,
      final double? pickupLng,
      final double? destinationLat,
      final double? destinationLng,
      final String? encodedPolyline,
      final String? distanceText,
      final String? durationText,
      final double? driverCurrentLat,
      final double? driverCurrentLng,
      required final DateTime departureTime,
      required final int fare,
      required final String status,
      required final String vehicleType,
      final String? passengerId,
      final String? passengerName,
      final String? otp,
      final DateTime? createdAt}) = _$RideModelImpl;

  factory _RideModel.fromJson(Map<String, dynamic> json) =
      _$RideModelImpl.fromJson;

  @override
  String get rideId;
  @override
  String get driverId;
  @override
  String get driverName;
  @override
  String? get driverPhotoUrl;
  @override
  String get pickupAddress;
  @override
  String get destinationAddress;
  @override
  double? get pickupLat;
  @override
  double? get pickupLng;
  @override
  double? get destinationLat;
  @override
  double? get destinationLng;
  @override // NEW: Routing Data
  String? get encodedPolyline;
  @override
  String? get distanceText;
  @override
  String? get durationText;
  @override
  double? get driverCurrentLat;
  @override
  double? get driverCurrentLng;
  @override
  DateTime get departureTime;
  @override
  int get fare;
  @override
  String get status;
  @override
  String get vehicleType;
  @override
  String? get passengerId;
  @override
  String? get passengerName;
  @override
  String? get otp;
  @override
  DateTime? get createdAt;
  @override
  @JsonKey(ignore: true)
  _$$RideModelImplCopyWith<_$RideModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
