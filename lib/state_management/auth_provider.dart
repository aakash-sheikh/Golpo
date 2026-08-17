import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:golpo/models/user_model.dart';

class AuthProvider with ChangeNotifier {
  UserModel? currentUser;
  bool isLoading = false;
  String? errorMessage;

  final CollectionReference usersCollection =
      FirebaseFirestore.instance.collection('users');

  String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<bool> register(String name, String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    final existing = await usersCollection.where("email", isEqualTo: email).get();

    if (existing.docs.isNotEmpty) {
      errorMessage = "Email already registered";
      isLoading = false;
      notifyListeners();
      return false;
    }

    final String id = DateTime.now().microsecondsSinceEpoch.toString();

    final UserModel newUser = UserModel(
      id: id,
      name: name,
      email: email,
      passwordHash: hashPassword(password),
      createdAt: DateTime.now(),
    );

    await usersCollection.doc(id).set(newUser.toJson());

    currentUser = newUser;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("userId", id);

    isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> login(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    final hashedPassword = hashPassword(password);

    final result = await usersCollection
        .where("email", isEqualTo: email)
        .where("passwordHash", isEqualTo: hashedPassword)
        .get();

    if (result.docs.isEmpty) {
      errorMessage = "Invalid email or password";
      isLoading = false;
      notifyListeners();
      return false;
    }

    final UserModel user =
        UserModel.fromJson(result.docs.first.data() as Map<String, dynamic>);
    currentUser = user;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("userId", user.id);

    isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final String? userId = prefs.getString("userId");

    if (userId == null) {
      return;
    }

    final doc = await usersCollection.doc(userId).get();

    if (doc.exists) {
      currentUser = UserModel.fromJson(doc.data() as Map<String, dynamic>);
      notifyListeners();
    }
  }

  Future<void> logout() async {
    currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("userId");
    notifyListeners();
  }
}