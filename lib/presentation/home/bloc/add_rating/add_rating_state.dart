part of 'add_rating_bloc.dart';

@freezed
class AddRatingState with _$AddRatingState {
  const factory AddRatingState.initial() = _Initial;
  const factory AddRatingState.loading() = _Loading;
  const factory AddRatingState.success(String message) = _Success;
  const factory AddRatingState.failure(String error) = _Failure;
}
