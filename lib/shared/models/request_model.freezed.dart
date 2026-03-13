// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

RequestModel _$RequestModelFromJson(Map<String, dynamic> json) {
  return _RequestModel.fromJson(json);
}

/// @nodoc
mixin _$RequestModel {
  String get requestId => throw _privateConstructorUsedError;
  String get rideId => throw _privateConstructorUsedError;
  String get passengerId => throw _privateConstructorUsedError;
  String get passengerName => throw _privateConstructorUsedError;
  String? get passengerPhotoUrl => throw _privateConstructorUsedError;
  double get passengerRating => throw _privateConstructorUsedError;
  String get status =>
      throw _privateConstructorUsedError; // 'pending', 'accepted', 'declined', 'cancelled'
  DateTime get requestedAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $RequestModelCopyWith<RequestModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RequestModelCopyWith<$Res> {
  factory $RequestModelCopyWith(
          RequestModel value, $Res Function(RequestModel) then) =
      _$RequestModelCopyWithImpl<$Res, RequestModel>;
  @useResult
  $Res call(
      {String requestId,
      String rideId,
      String passengerId,
      String passengerName,
      String? passengerPhotoUrl,
      double passengerRating,
      String status,
      DateTime requestedAt});
}

/// @nodoc
class _$RequestModelCopyWithImpl<$Res, $Val extends RequestModel>
    implements $RequestModelCopyWith<$Res> {
  _$RequestModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? requestId = null,
    Object? rideId = null,
    Object? passengerId = null,
    Object? passengerName = null,
    Object? passengerPhotoUrl = freezed,
    Object? passengerRating = null,
    Object? status = null,
    Object? requestedAt = null,
  }) {
    return _then(_value.copyWith(
      requestId: null == requestId
          ? _value.requestId
          : requestId // ignore: cast_nullable_to_non_nullable
              as String,
      rideId: null == rideId
          ? _value.rideId
          : rideId // ignore: cast_nullable_to_non_nullable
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
      passengerRating: null == passengerRating
          ? _value.passengerRating
          : passengerRating // ignore: cast_nullable_to_non_nullable
              as double,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      requestedAt: null == requestedAt
          ? _value.requestedAt
          : requestedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RequestModelImplCopyWith<$Res>
    implements $RequestModelCopyWith<$Res> {
  factory _$$RequestModelImplCopyWith(
          _$RequestModelImpl value, $Res Function(_$RequestModelImpl) then) =
      __$$RequestModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String requestId,
      String rideId,
      String passengerId,
      String passengerName,
      String? passengerPhotoUrl,
      double passengerRating,
      String status,
      DateTime requestedAt});
}

/// @nodoc
class __$$RequestModelImplCopyWithImpl<$Res>
    extends _$RequestModelCopyWithImpl<$Res, _$RequestModelImpl>
    implements _$$RequestModelImplCopyWith<$Res> {
  __$$RequestModelImplCopyWithImpl(
      _$RequestModelImpl _value, $Res Function(_$RequestModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? requestId = null,
    Object? rideId = null,
    Object? passengerId = null,
    Object? passengerName = null,
    Object? passengerPhotoUrl = freezed,
    Object? passengerRating = null,
    Object? status = null,
    Object? requestedAt = null,
  }) {
    return _then(_$RequestModelImpl(
      requestId: null == requestId
          ? _value.requestId
          : requestId // ignore: cast_nullable_to_non_nullable
              as String,
      rideId: null == rideId
          ? _value.rideId
          : rideId // ignore: cast_nullable_to_non_nullable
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
      passengerRating: null == passengerRating
          ? _value.passengerRating
          : passengerRating // ignore: cast_nullable_to_non_nullable
              as double,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      requestedAt: null == requestedAt
          ? _value.requestedAt
          : requestedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RequestModelImpl implements _RequestModel {
  const _$RequestModelImpl(
      {required this.requestId,
      required this.rideId,
      required this.passengerId,
      required this.passengerName,
      this.passengerPhotoUrl,
      this.passengerRating = 5.0,
      required this.status,
      required this.requestedAt});

  factory _$RequestModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$RequestModelImplFromJson(json);

  @override
  final String requestId;
  @override
  final String rideId;
  @override
  final String passengerId;
  @override
  final String passengerName;
  @override
  final String? passengerPhotoUrl;
  @override
  @JsonKey()
  final double passengerRating;
  @override
  final String status;
// 'pending', 'accepted', 'declined', 'cancelled'
  @override
  final DateTime requestedAt;

  @override
  String toString() {
    return 'RequestModel(requestId: $requestId, rideId: $rideId, passengerId: $passengerId, passengerName: $passengerName, passengerPhotoUrl: $passengerPhotoUrl, passengerRating: $passengerRating, status: $status, requestedAt: $requestedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RequestModelImpl &&
            (identical(other.requestId, requestId) ||
                other.requestId == requestId) &&
            (identical(other.rideId, rideId) || other.rideId == rideId) &&
            (identical(other.passengerId, passengerId) ||
                other.passengerId == passengerId) &&
            (identical(other.passengerName, passengerName) ||
                other.passengerName == passengerName) &&
            (identical(other.passengerPhotoUrl, passengerPhotoUrl) ||
                other.passengerPhotoUrl == passengerPhotoUrl) &&
            (identical(other.passengerRating, passengerRating) ||
                other.passengerRating == passengerRating) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.requestedAt, requestedAt) ||
                other.requestedAt == requestedAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, requestId, rideId, passengerId,
      passengerName, passengerPhotoUrl, passengerRating, status, requestedAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$RequestModelImplCopyWith<_$RequestModelImpl> get copyWith =>
      __$$RequestModelImplCopyWithImpl<_$RequestModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RequestModelImplToJson(
      this,
    );
  }
}

abstract class _RequestModel implements RequestModel {
  const factory _RequestModel(
      {required final String requestId,
      required final String rideId,
      required final String passengerId,
      required final String passengerName,
      final String? passengerPhotoUrl,
      final double passengerRating,
      required final String status,
      required final DateTime requestedAt}) = _$RequestModelImpl;

  factory _RequestModel.fromJson(Map<String, dynamic> json) =
      _$RequestModelImpl.fromJson;

  @override
  String get requestId;
  @override
  String get rideId;
  @override
  String get passengerId;
  @override
  String get passengerName;
  @override
  String? get passengerPhotoUrl;
  @override
  double get passengerRating;
  @override
  String get status;
  @override // 'pending', 'accepted', 'declined', 'cancelled'
  DateTime get requestedAt;
  @override
  @JsonKey(ignore: true)
  _$$RequestModelImplCopyWith<_$RequestModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
