import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/movie.dart';

class MovieRepository {
  final String apiKey = '23400d7df8404e47e3725efd0f32a11e';
  final String cacheKey = 'cached_movies';

  Future<List<Movie>> getMovies() async {
    try {
      // Coba fetch dari API
      final url = Uri.parse(
          'https://api.themoviedb.org/3/movie/popular?api_key=$apiKey&language=en-US&page=1');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final movies = (data['results'] as List)
            .map((e) => Movie.fromJson(e))
            .toList();

        // Simpan ke local storage sebagai cache
        await _saveToLocal(movies);
        return movies;
      } else {
        throw Exception('API error');
      }
    } catch (e) {
      // Kalau gagal (no internet), ambil dari local storage
      print('No internet, loading from local storage...');
      return await _loadFromLocal();
    }
  }

  Future<void> _saveToLocal(List<Movie> movies) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = movies.map((m) => json.encode(m.toJson())).toList();
    await prefs.setStringList(cacheKey, jsonList);
  }

  Future<List<Movie>> _loadFromLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(cacheKey) ?? [];
    return jsonList.map((e) => Movie.fromJson(json.decode(e))).toList();
  }
}