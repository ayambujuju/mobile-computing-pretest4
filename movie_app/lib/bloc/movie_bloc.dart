import 'package:flutter_bloc/flutter_bloc.dart';
import '../model/movie.dart';
import '../repository/movie_repository.dart';

// ===================== EVENTS =====================
abstract class MovieEvent {}

class FetchMovies extends MovieEvent {}

// ===================== STATES =====================
abstract class MovieState {}

class MovieInitial extends MovieState {}

class MovieLoading extends MovieState {}

class MovieLoaded extends MovieState {
  final List<Movie> movies;
  final bool fromCache;

  MovieLoaded(this.movies, {this.fromCache = false});
}

class MovieError extends MovieState {
  final String message;

  MovieError(this.message);
}

// ===================== BLOC =====================
class MovieBloc extends Bloc<MovieEvent, MovieState> {
  final MovieRepository repository;

  MovieBloc(this.repository) : super(MovieInitial()) {
    on<FetchMovies>(_onFetchMovies);
  }

  Future<void> _onFetchMovies(
      FetchMovies event, Emitter<MovieState> emit) async {
    emit(MovieLoading());
    try {
      final movies = await repository.getMovies();
      emit(MovieLoaded(movies));
    } catch (e) {
      emit(MovieError('Gagal memuat data: $e'));
    }
  }
}