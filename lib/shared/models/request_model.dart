import 'package:freezed_annotation/freezed_annotation.dart';

part 'request_model.freezed.dart';
part 'request_model.g.dart';

@freezed
class RequestModel with _$RequestModel {
  const factory RequestModel({
    required String requestId,
    required String rideId,
    required String passengerId,
    required String passengerName,
    String? passengerPhotoUrl,
    @Default(5.0) double passengerRating,
    required String status, // 'pending', 'accepted', 'declined', 'cancelled'
    required DateTime requestedAt,
  }) = _RequestModel;

  factory RequestModel.fromJson(Map<String, dynamic> json) => _$RequestModelFromJson(json);
}