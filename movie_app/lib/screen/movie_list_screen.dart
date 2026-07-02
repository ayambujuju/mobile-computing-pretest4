import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/movie_bloc.dart';
import '../model/movie.dart';
import 'movie_detail_screen.dart';

class MovieListScreen extends StatefulWidget {
  const MovieListScreen({super.key});

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  Set<int> favorites = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Movie Catalog (BLoC)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.red),
            onPressed: () {
              final state = context.read<MovieBloc>().state;
              if (state is MovieLoaded) {
                final favMovies =
                    state.movies.where((m) => favorites.contains(m.id)).toList();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FavoriteScreen(
                      movies: favMovies,
                      favorites: favorites,
                      onToggle: (id) => setState(() {
                        favorites.contains(id)
                            ? favorites.remove(id)
                            : favorites.add(id);
                      }),
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: BlocBuilder<MovieBloc, MovieState>(
        builder: (context, state) {
          if (state is MovieLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is MovieLoaded) {
            return Column(
              children: [
                if (state.fromCache)
                  Container(
                    color: Colors.orange,
                    padding: const EdgeInsets.all(8),
                    child: const Row(
                      children: [
                        Icon(Icons.wifi_off, color: Colors.white),
                        SizedBox(width: 8),
                        Text('Offline - Menampilkan data cache',
                            style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    itemCount: state.movies.length,
                    itemBuilder: (context, index) {
                      final movie = state.movies[index];
                      final isFav = favorites.contains(movie.id);
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        child: ListTile(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MovieDetailScreen(
                                  movie: movie,
                                  isFavorite: isFav,
                                  onToggleFavorite: () =>
                                      setState(() {
                                    isFav
                                        ? favorites.remove(movie.id)
                                        : favorites.add(movie.id);
                                  }),
                                ),
                              ),
                            );
                          },
                          leading: movie.posterPath.isNotEmpty
                              ? Image.network(
                                  'https://image.tmdb.org/t/p/w92${movie.posterPath}',
                                  width: 50,
                                  fit: BoxFit.cover,
                                )
                              : const Icon(Icons.movie),
                          title: Text(movie.title),
                          subtitle: Text(
                            movie.overview,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('⭐ ${movie.voteAverage.toStringAsFixed(1)}'),
                              IconButton(
                                icon: Icon(
                                  isFav
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: isFav ? Colors.red : Colors.grey,
                                ),
                                onPressed: () => setState(() {
                                  isFav
                                      ? favorites.remove(movie.id)
                                      : favorites.add(movie.id);
                                }),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          } else if (state is MovieError) {
            return Center(child: Text(state.message));
          }
          return const Center(child: Text('Tekan refresh untuk memuat data'));
        },
      ),
    );
  }
}

// ===================== FAVORITE SCREEN =====================
class FavoriteScreen extends StatelessWidget {
  final List<Movie> movies;
  final Set<int> favorites;
  final Function(int) onToggle;

  const FavoriteScreen({
    super.key,
    required this.movies,
    required this.favorites,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('My Favorites'),
      ),
      body: movies.isEmpty
          ? const Center(child: Text('Belum ada film favorit!'))
          : ListView.builder(
              itemCount: movies.length,
              itemBuilder: (context, index) {
                final movie = movies[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: movie.posterPath.isNotEmpty
                        ? Image.network(
                            'https://image.tmdb.org/t/p/w92${movie.posterPath}',
                            width: 50,
                            fit: BoxFit.cover,
                          )
                        : const Icon(Icons.movie),
                    title: Text(movie.title),
                    subtitle:
                        Text('⭐ ${movie.voteAverage.toStringAsFixed(1)}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite, color: Colors.red),
                      onPressed: () => onToggle(movie.id),
                    ),
                  ),
                );
              },
            ),
    );
  }
}