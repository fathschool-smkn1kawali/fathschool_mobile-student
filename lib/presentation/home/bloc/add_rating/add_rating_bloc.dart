import 'package:bloc/bloc.dart';
import 'package:fath_school/data/datasources/rating_remote_datasource.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'add_rating_event.dart';
part 'add_rating_state.dart';
part 'add_rating_bloc.freezed.dart';

class AddRatingBloc extends Bloc<AddRatingEvent, AddRatingState> {
  final RatingRemoteDatasource datasource;

  AddRatingBloc(this.datasource) : super(const _Initial()) {
    on<_AddRating>((event, emit) async {
      emit(const _Loading());
      final result = await datasource.addRating(event.rating, event.comment);
      result.fold(
        (l) => emit(_Failure(l)),
        (r) => emit(_Success(r)),
      );
    });
  }
}
