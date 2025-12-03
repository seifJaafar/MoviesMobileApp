import 'user_model.dart';
class MatchResult {
  final UserModel user;
  final double matchPercentage;
  final List<String> commonMovies;

  MatchResult({
    required this.user,
    required this.matchPercentage,
    required this.commonMovies,
  });
}