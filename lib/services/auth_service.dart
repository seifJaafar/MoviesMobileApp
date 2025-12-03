import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  bool get isLoggedIn => _auth.currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  AuthService() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser != null) {
      await loadCurrentUser();
    } else {
      _currentUser = null;
      notifyListeners();
    }
  }

  Future<void> loadCurrentUser() async {
    if (_auth.currentUser != null) {
      final doc = await _firestore
          .collection('users')
          .doc(_auth.currentUser!.uid)
          .get();

      if (doc.exists) {
        _currentUser = UserModel.fromMap(doc.data()!, doc.id);
        notifyListeners();
      }
    }
  }
  Future<void> forceLogout() async {
    // Sign out from Firebase
    await _auth.signOut();

    // Clear the local user
    _currentUser = null;

    // Notify listeners to update UI
    notifyListeners();
  }

  Future<String?> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required int age,
    File? photoFile,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      String? photoUrl;
      if (photoFile != null) {
        photoUrl = await _uploadPhoto(credential.user!.uid, photoFile);
      }

      final user = UserModel(
        uid: credential.user!.uid,
        firstName: firstName,
        lastName: lastName,
        age: age,
        photoUrl: photoUrl,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(user.uid).set(user.toMap());
      _currentUser = user;
      notifyListeners();

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Une erreur est survenue';
    } catch (e) {
      return 'Une erreur est survenue';
    }
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      await loadCurrentUser();

      if (_currentUser != null && !_currentUser!.isActive) {
        await signOut();
        return 'Votre compte a été désactivé';
      }

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Email ou mot de passe incorrect';
    } catch (e) {
      return 'Une erreur est survenue';
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<String?> _uploadPhoto(String uid, File file) async {
    try {
      final ref = _storage.ref().child('user_photos').child('$uid.jpg');
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  Future<void> addToFavorites(String movieId) async {
    if (_currentUser == null) return;

    final updatedFavorites = List<String>.from(_currentUser!.favoriteMovies);
    if (!updatedFavorites.contains(movieId)) {
      updatedFavorites.add(movieId);

      await _firestore.collection('users').doc(_currentUser!.uid).update({
        'favoriteMovies': updatedFavorites,
      });

      _currentUser = UserModel(
        uid: _currentUser!.uid,
        firstName: _currentUser!.firstName,
        lastName: _currentUser!.lastName,
        age: _currentUser!.age,
        photoUrl: _currentUser!.photoUrl,
        isAdmin: _currentUser!.isAdmin,
        isActive: _currentUser!.isActive,
        favoriteMovies: updatedFavorites,
        createdAt: _currentUser!.createdAt,
      );
      notifyListeners();
    }
  }

  Future<void> removeFromFavorites(String movieId) async {
    if (_currentUser == null) return;

    final updatedFavorites = List<String>.from(_currentUser!.favoriteMovies);
    updatedFavorites.remove(movieId);

    await _firestore.collection('users').doc(_currentUser!.uid).update({
      'favoriteMovies': updatedFavorites,
    });

    _currentUser = UserModel(
      uid: _currentUser!.uid,
      firstName: _currentUser!.firstName,
      lastName: _currentUser!.lastName,
      age: _currentUser!.age,
      photoUrl: _currentUser!.photoUrl,
      isAdmin: _currentUser!.isAdmin,
      isActive: _currentUser!.isActive,
      favoriteMovies: updatedFavorites,
      createdAt: _currentUser!.createdAt,
    );
    notifyListeners();
  }

  bool isFavorite(String movieId) {
    return _currentUser?.favoriteMovies.contains(movieId) ?? false;
  }
}