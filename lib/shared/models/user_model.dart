import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class VehicleModel with _$VehicleModel {
  const factory VehicleModel({
    required String type,
    required String modelName,
    required String plateNumber,
  }) = _VehicleModel;

  factory VehicleModel.fromJson(Map<String, dynamic> json) => _$VehicleModelFromJson(json);
}

@freezed
class UserModel with _$UserModel {
  // FIXED: The explicitToJson property belongs to JsonSerializable, placed right here!
  @JsonSerializable(explicitToJson: true)
  const factory UserModel({
    required String uid,
    required String phone,
    String? name,

    String? enrollmentNumber,
    String? idCardUrl,

    String? profilePhotoUrl,
    String? role,
    String? userType,

    String? fcmToken,

    @Default(false) bool isVerified,
    @Default(5.0) double rating,
    @Default(0) int totalRides,
    VehicleModel? vehicle,
    DateTime? createdAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
}