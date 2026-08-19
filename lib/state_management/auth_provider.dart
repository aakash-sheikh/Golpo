import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:golpo/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  static const String _kUserIdKey = 'golpo_user_id';

  final CollectionReference usersRef =
      FirebaseFirestore.instance.collection('users');

  UserModel? currentUser;
  bool isLoading = false;
  String? errorMessage;

  String hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  Future<void> _persistSession(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserIdKey, userId);
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kUserIdKey);
  }

  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedUserId = prefs.getString(_kUserIdKey);

    if (savedUserId == null) return false;

    try {
      final doc = await usersRef.doc(savedUserId).get();

      if (!doc.exists) {
        await prefs.remove(_kUserIdKey);
        return false;
      }

      currentUser = UserModel.fromJson(doc.data() as Map<String, dynamic>);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final String normalizedEmail = email.toLowerCase();

      final existing = await usersRef
          .where('email', isEqualTo: normalizedEmail)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        errorMessage = "An account with this email already exists";
        isLoading = false;
        notifyListeners();
        return false;
      }

      final docRef = usersRef.doc();
      final UserModel newUser = UserModel(
        id: docRef.id,
        name: name,
        email: normalizedEmail,
        passwordHash: hashPassword(password),
        createdAt: DateTime.now(),
      );

      await docRef.set(newUser.toJson());
      await _persistSession(newUser.id);

      currentUser = newUser;
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = "Registration failed. Please try again.";
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final String normalizedEmail = email.toLowerCase();

      final query = await usersRef
          .where('email', isEqualTo: normalizedEmail)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        errorMessage = "No account found with this email";
        isLoading = false;
        notifyListeners();
        return false;
      }

      final userDoc = query.docs.first;
      final UserModel user =
          UserModel.fromJson(userDoc.data() as Map<String, dynamic>);

      if (user.passwordHash != hashPassword(password)) {
        errorMessage = "Incorrect password";
        isLoading = false;
        notifyListeners();
        return false;
      }

      await _persistSession(user.id);

      currentUser = user;
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = "Login failed. Please try again.";
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _clearSession();
    currentUser = null;
    errorMessage = null;
    notifyListeners();
  }
}