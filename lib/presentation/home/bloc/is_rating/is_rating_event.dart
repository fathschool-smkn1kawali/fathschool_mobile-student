part of 'is_rating_bloc.dart';

@freezed
class IsRatingEvent with _$IsRatingEvent {
  const factory IsRatingEvent.started() = _Started;
  const factory IsRatingEvent.isRating() = _IsRating;
}
