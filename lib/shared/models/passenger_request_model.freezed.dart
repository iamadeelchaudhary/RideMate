// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'passenger_request_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

PassengerRequestModel _$PassengerRequestModelFromJson(
    Map<String, dynamic> json) {
  return _PassengerRequestModel.fromJson(json);
}

/// @nodoc
mixin _$PassengerRequestModel {
  String get requestId => throw _privateConstructorUsedError;
  String get passengerId => throw _privateConstructorUsedError;
  String get passengerName => throw _privateConstructorUsedError;
  String? get passengerPhotoUrl =>
      throw _privateConstructorUsedError; // Exact Addresses & Coordinates
  String get pickupAddress => throw _privateConstructorUsedError;
  String get destinationAddress => throw _privateConstructorUsedError;
  double? get pickupLat => throw _privateConstructorUsedError;
  double? get pickupLng => throw _privateConstructorUsedError;
  double? get destinationLat => throw _privateConstructorUsedError;
  double? get destinationLng => throw _privateConstructorUsedError;
  DateTime get departureTime => throw _privateConstructorUsedError;
  String get status =>
      throw _privateConstructorUsedError; // 'open', 'fulfilled', 'cancelled'
  DateTime? get createdAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $PassengerRequestModelCopyWith<PassengerRequestModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PassengerRequestModelCopyWith<$Res> {
  factory $PassengerRequestModelCopyWith(PassengerRequestModel value,
          $Res Function(PassengerRequestModel) then) =
      _$PassengerRequestModelCopyWithImpl<$Res, PassengerRequestModel>;
  @useResult
  $Res call(
      {String requestId,
      String passengerId,
      String passengerName,
      String? passengerPhotoUrl,
      String pickupAddress,
      String destinationAddress,
      double? pickupLat,
      double? pickupLng,
      double? destinationLat,
      double? destinationLng,
      DateTime departureTime,
      String status,
      DateTime? createdAt});
}

/// @nodoc
class _$PassengerRequestModelCopyWithImpl<$Res,
        $Val extends PassengerRequestModel>
    implements $PassengerRequestModelCopyWith<$Res> {
  _$PassengerRequestModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? requestId = null,
    Object? passengerId = null,
    Object? passengerName = null,
    Object? passengerPhotoUrl = freezed,
    Object? pickupAddress = null,
    Object? destinationAddress = null,
    Object? pickupLat = freezed,
    Object? pickupLng = freezed,
    Object? destinationLat = freezed,
    Object? destinationLng = freezed,
    Object? departureTime = null,
    Object? status = null,
    Object? createdAt = freezed,
  }) {
    return _then(_value.copyWith(
      requestId: null == requestId
          ? _value.requestId
          : requestId // ignore: cast_nullable_to_non_nullable
              as String,
      passengerId: null == passengerId
          ? _value.passengerId
          : passengerId // ignore: cast_nullable_to_non_nullable
              as String,
      passengerName: null == passengerName
          ? _value.passengerName
          : passengerName // ignore: cast_nullable_to_non_nullable
              as String,
      passengerPhotoUrl: freezed == passengerPhotoUrl
          ? _value.passengerPhotoUrl
          : passengerPhotoUrl // ignore: cast_nullable_to_non_nullable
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
      departureTime: null == departureTime
          ? _value.departureTime
          : departureTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PassengerRequestModelImplCopyWith<$Res>
    implements $PassengerRequestModelCopyWith<$Res> {
  factory _$$PassengerRequestModelImplCopyWith(
          _$PassengerRequestModelImpl value,
          $Res Function(_$PassengerRequestModelImpl) then) =
      __$$PassengerRequestModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String requestId,
      String passengerId,
      String passengerName,
      String? passengerPhotoUrl,
      String pickupAddress,
      String destinationAddress,
      double? pickupLat,
      double? pickupLng,
      double? destinationLat,
      double? destinationLng,
      DateTime departureTime,
      String status,
      DateTime? createdAt});
}

/// @nodoc
class __$$PassengerRequestModelImplCopyWithImpl<$Res>
    extends _$PassengerRequestModelCopyWithImpl<$Res,
        _$PassengerRequestModelImpl>
    implements _$$PassengerRequestModelImplCopyWith<$Res> {
  __$$PassengerRequestModelImplCopyWithImpl(_$PassengerRequestModelImpl _value,
      $Res Function(_$PassengerRequestModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? requestId = null,
    Object? passengerId = null,
    Object? passengerName = null,
    Object? passengerPhotoUrl = freezed,
    Object? pickupAddress = null,
    Object? destinationAddress = null,
    Object? pickupLat = freezed,
    Object? pickupLng = freezed,
    Object? destinationLat = freezed,
    Object? destinationLng = freezed,
    Object? departureTime = null,
    Object? status = null,
    Object? createdAt = freezed,
  }) {
    return _then(_$PassengerRequestModelImpl(
      requestId: null == requestId
          ? _value.requestId
          : requestId // ignore: cast_nullable_to_non_nullable
              as String,
      passengerId: null == passengerId
          ? _value.passengerId
          : passengerId // ignore: cast_nullable_to_non_nullable
              as String,
      passengerName: null == passengerName
          ? _value.passengerName
          : passengerName // ignore: cast_nullable_to_non_nullable
              as String,
      passengerPhotoUrl: freezed == passengerPhotoUrl
          ? _value.passengerPhotoUrl
          : passengerPhotoUrl // ignore: cast_nullable_to_non_nullable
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
      departureTime: null == departureTime
          ? _value.departureTime
          : departureTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PassengerRequestModelImpl implements _PassengerRequestModel {
  const _$PassengerRequestModelImpl(
      {required this.requestId,
      required this.passengerId,
      required this.passengerName,
      this.passengerPhotoUrl,
      required this.pickupAddress,
      required this.destinationAddress,
      this.pickupLat,
      this.pickupLng,
      this.destinationLat,
      this.destinationLng,
      required this.departureTime,
      required this.status,
      this.createdAt});

  factory _$PassengerRequestModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$PassengerRequestModelImplFromJson(json);

  @override
  final String requestId;
  @override
  final String passengerId;
  @override
  final String passengerName;
  @override
  final String? passengerPhotoUrl;
// Exact Addresses & Coordinates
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
  @override
  final DateTime departureTime;
  @override
  final String status;
// 'open', 'fulfilled', 'cancelled'
  @override
  final DateTime? createdAt;

  @override
  String toString() {
    return 'PassengerRequestModel(requestId: $requestId, passengerId: $passengerId, passengerName: $passengerName, passengerPhotoUrl: $passengerPhotoUrl, pickupAddress: $pickupAddress, destinationAddress: $destinationAddress, pickupLat: $pickupLat, pickupLng: $pickupLng, destinationLat: $destinationLat, destinationLng: $destinationLng, departureTime: $departureTime, status: $status, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PassengerRequestModelImpl &&
            (identical(other.requestId, requestId) ||
                other.requestId == requestId) &&
            (identical(other.passengerId, passengerId) ||
                other.passengerId == passengerId) &&
            (identical(other.passengerName, passengerName) ||
                other.passengerName == passengerName) &&
            (identical(other.passengerPhotoUrl, passengerPhotoUrl) ||
                other.passengerPhotoUrl == passengerPhotoUrl) &&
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
            (identical(other.departureTime, departureTime) ||
                other.departureTime == departureTime) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      requestId,
      passengerId,
      passengerName,
      passengerPhotoUrl,
      pickupAddress,
      destinationAddress,
      pickupLat,
      pickupLng,
      destinationLat,
      destinationLng,
      departureTime,
      status,
      createdAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$PassengerRequestModelImplCopyWith<_$PassengerRequestModelImpl>
      get copyWith => __$$PassengerRequestModelImplCopyWithImpl<
          _$PassengerRequestModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PassengerRequestModelImplToJson(
      this,
    );
  }
}

abstract class _PassengerRequestModel implements PassengerRequestModel {
  const factory _PassengerRequestModel(
      {required final String requestId,
      required final String passengerId,
      required final String passengerName,
      final String? passengerPhotoUrl,
      required final String pickupAddress,
      required final String destinationAddress,
      final double? pickupLat,
      final double? pickupLng,
      final double? destinationLat,
      final double? destinationLng,
      required final DateTime departureTime,
      required final String status,
      final DateTime? createdAt}) = _$PassengerRequestModelImpl;

  factory _PassengerRequestModel.fromJson(Map<String, dynamic> json) =
      _$PassengerRequestModelImpl.fromJson;

  @override
  String get requestId;
  @override
  String get passengerId;
  @override
  String get passengerName;
  @override
  String? get passengerPhotoUrl;
  @override // Exact Addresses & Coordinates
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
  @override
  DateTime get departureTime;
  @override
  String get status;
  @override // 'open', 'fulfilled', 'cancelled'
  DateTime? get createdAt;
  @override
  @JsonKey(ignore: true)
  _$$PassengerRequestModelImplCopyWith<_$PassengerRequestModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
