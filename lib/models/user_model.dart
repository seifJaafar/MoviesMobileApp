class UserModel {
  final String uid;
  final String firstName;
  final String lastName;
  final int age;
  final String? photoUrl;
  final bool isAdmin;
  final bool isActive;
  final List<String> favoriteMovies;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.age,
    this.photoUrl,
    this.isAdmin = false,
    this.isActive = true,
    this.favoriteMovies = const [],
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      age: map['age'] ?? 0,
      photoUrl: map['photoUrl'],
      isAdmin: map['isAdmin'] ?? false,
      isActive: map['isActive'] ?? true,
      favoriteMovies: List<String>.from(map['favoriteMovies'] ?? []),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'age': age,
      'photoUrl': photoUrl,
      'isAdmin': isAdmin,
      'isActive': isActive,
      'favoriteMovies': favoriteMovies,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}