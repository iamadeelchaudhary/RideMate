// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rating_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RatingModelImpl _$$RatingModelImplFromJson(Map<String, dynamic> json) =>
    _$RatingModelImpl(
      ratingId: json['ratingId'] as String,
      rideId: json['rideId'] as String,
      reviewerId: json['reviewerId'] as String,
      revieweeId: json['revieweeId'] as String,
      score: (json['score'] as num).toDouble(),
      feedback: json['feedback'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$RatingModelImplToJson(_$RatingModelImpl instance) =>
    <String, dynamic>{
      'ratingId': instance.ratingId,
      'rideId': instance.rideId,
      'reviewerId': instance.reviewerId,
      'revieweeId': instance.revieweeId,
      'score': instance.score,
      'feedback': instance.feedback,
      'createdAt': instance.createdAt.toIso8601String(),
    };
