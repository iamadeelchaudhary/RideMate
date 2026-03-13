import 'package:freezed_annotation/freezed_annotation.dart';

part 'ride_model.freezed.dart';
part 'ride_model.g.dart';

@freezed
class RideModel with _$RideModel {
  const factory RideModel({
    required String rideId,
    required String driverId,
    required String driverName,
    String? driverPhotoUrl,

    required String pickupAddress,
    required String destinationAddress,

    double? pickupLat,
    double? pickupLng,
    double? destinationLat,
    double? destinationLng,

    // NEW: Routing Data
    String? encodedPolyline,
    String? distanceText,
    String? durationText,

    double? driverCurrentLat,
    double? driverCurrentLng,

    required DateTime departureTime,
    required int fare,
    required String status,
    required String vehicleType,

    String? passengerId,
    String? passengerName,
    String? otp,
    DateTime? createdAt,
  }) = _RideModel;

  factory RideModel.fromJson(Map<String, dynamic> json) => _$RideModelFromJson(json);
}