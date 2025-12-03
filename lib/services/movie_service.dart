import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/movie_model.dart';

class MovieService extends ChangeNotifier {
  // Remplacez par votre clé API TMDb
  static const String _apiKey = 'a32d70c466cc13d5659b3be1ad7615b3';
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  List<MovieModel> _popularMovies = [];
  List<MovieModel> _searchResults = [];
  bool _isLoading = false;

  List<MovieModel> get popularMovies => _popularMovies;
  List<MovieModel> get searchResults => _searchResults;
  bool get isLoading => _isLoading;

  Future<void> fetchPopularMovies({int page = 1}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/movie/popular?api_key=$_apiKey&page=$page&language=fr-FR'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'];
        _popularMovies = results.map((json) => MovieModel.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error fetching popular movies: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchMovies(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/search/movie?api_key=$_apiKey&query=$query&language=fr-FR'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'];
        _searchResults = results.map((json) => MovieModel.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error searching movies: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<MovieModel?> getMovieDetails(int movieId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/movie/$movieId?api_key=$_apiKey&language=fr-FR'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return MovieModel.fromJson(data);
      }
    } catch (e) {
      print('Error fetching movie details: $e');
    }
    return null;
  }

  Future<List<MovieModel>> getMoviesByIds(List<String> movieIds) async {
    List<MovieModel> movies = [];

    for (String id in movieIds) {
      try {
        final movie = await getMovieDetails(int.parse(id));
        if (movie != null) {
          movies.add(movie);
        }
      } catch (e) {
        print('Error fetching movie $id: $e');
      }
    }

    return movies;
  }

  Future<List<MovieModel>> getTopRated() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/movie/top_rated?api_key=$_apiKey&language=fr-FR'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'];
        return results.map((json) => MovieModel.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error fetching top rated movies: $e');
    }
    return [];
  }

  Future<List<MovieModel>> getNowPlaying() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/movie/now_playing?api_key=$_apiKey&language=fr-FR'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'];
        return results.map((json) => MovieModel.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error fetching now playing movies: $e');
    }
    return [];
  }
}