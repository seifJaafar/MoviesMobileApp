import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/match_result.dart';

class UserService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<UserModel> _allUsers = [];
  List<UserModel> get allUsers => _allUsers;

  Future<void> fetchAllUsers() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      _allUsers = snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data(), doc.id))
          .toList();
      notifyListeners();
    } catch (e) {
      print('Error fetching users: $e');
    }
  }

  Future<void> toggleUserStatus(String userId, bool isActive) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'isActive': isActive,
      });
      await fetchAllUsers();
    } catch (e) {
      print('Error toggling user status: $e');
    }
  }

  Future<List<MatchResult>> findMatches(UserModel currentUser) async {
    await fetchAllUsers();

    List<MatchResult> matches = [];

    for (var user in _allUsers) {
      if (user.uid == currentUser.uid || !user.isActive) continue;

      final matchPercentage = calculateMatchPercentage(
        currentUser.favoriteMovies,
        user.favoriteMovies,
      );
      print(matchPercentage);
      if (matchPercentage >= 75) {
        final commonMovies = currentUser.favoriteMovies
            .where((movie) => user.favoriteMovies.contains(movie))
            .toList();

        matches.add(MatchResult(
          user: user,
          matchPercentage: matchPercentage,
          commonMovies: commonMovies,
        ));
      }
    }

    matches.sort((a, b) => b.matchPercentage.compareTo(a.matchPercentage));
    return matches;
  }

  double calculateMatchPercentage(List<String> list1, List<String> list2) {
    if (list1.isEmpty || list2.isEmpty) return 0.0;

    final set1 = Set<String>.from(list1);
    final set2 = Set<String>.from(list2);

    final intersection = set1.intersection(set2).length;
    final union = set1.union(set2).length;

    return (intersection / union) * 100;
  }

  Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
    } catch (e) {
      print('Error getting user: $e');
    }
    return null;
  }
}