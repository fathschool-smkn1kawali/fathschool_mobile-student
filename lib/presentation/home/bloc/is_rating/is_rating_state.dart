part of 'is_rating_bloc.dart';

@freezed
class IsRatingState with _$IsRatingState {
  const factory IsRatingState.initial() = _Initial;
  const factory IsRatingState.loading() = _Loading;
  const factory IsRatingState.success(RatingStatus data) = _Success;
  const factory IsRatingState.error(String message) = _Error;
}

class RatingStatus {
  final bool message;
  final bool status;

  RatingStatus({
    required this.message,
    required this.status,
  });
}