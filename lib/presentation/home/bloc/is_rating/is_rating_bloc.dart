import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:fath_school/data/datasources/rating_remote_datasource.dart';

part 'is_rating_bloc.freezed.dart';
part 'is_rating_event.dart';
part 'is_rating_state.dart';

class IsRatingBloc extends Bloc<IsRatingEvent, IsRatingState> {
  final RatingRemoteDatasource datasource;

  IsRatingBloc(this.datasource) : super(const _Initial()) {
    on<_IsRating>((event, emit) async {
      emit(const _Loading());
      final result = await datasource.isRating();
      result.fold(
        (failure) => emit(_Error(failure)),
        (data) => emit(_Success(RatingStatus(
          message: data.$1,
          status: data.$2,
        ))),
      );
    });
  }
}
