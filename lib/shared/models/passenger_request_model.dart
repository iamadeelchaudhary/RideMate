import 'package:freezed_annotation/freezed_annotation.dart';

part 'passenger_request_model.freezed.dart';
part 'passenger_request_model.g.dart';

@freezed
class PassengerRequestModel with _$PassengerRequestModel {
  const factory PassengerRequestModel({
    required String requestId,
    required String passengerId,
    required String passengerName,
    String? passengerPhotoUrl,

    // Exact Addresses & Coordinates
    required String pickupAddress,
    required String destinationAddress,
    double? pickupLat,
    double? pickupLng,
    double? destinationLat,
    double? destinationLng,

    required DateTime departureTime,
    required String status, // 'open', 'fulfilled', 'cancelled'
    DateTime? createdAt,
  }) = _PassengerRequestModel;

  factory PassengerRequestModel.fromJson(Map<String, dynamic> json) => _$PassengerRequestModelFromJson(json);
}