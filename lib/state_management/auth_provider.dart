import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';

import 'package:golpo/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  static const String _kUserIdKey = 'golpo_user_id';

  final CollectionReference usersRef =
      FirebaseFirestore.instance.collection('users');

  UserModel? currentUser;

  bool isLoading = false;
  String? errorMessage;

  // --------------------------------------------------
  // PASSWORD HASH
  // --------------------------------------------------

  String hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  // --------------------------------------------------
  // SESSION
  // --------------------------------------------------

  Future<void> _persistSession(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserIdKey, userId);
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kUserIdKey);
  }

  // --------------------------------------------------
  // AUTO LOGIN
  // --------------------------------------------------

  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();

    final String? savedUserId =
        prefs.getString(_kUserIdKey);

    if (savedUserId == null) {
      return false;
    }

    try {
      final doc =
          await usersRef.doc(savedUserId).get();

      if (!doc.exists) {
        await prefs.remove(_kUserIdKey);
        return false;
      }

      currentUser = UserModel.fromJson(
        doc.data() as Map<String, dynamic>,
      );

      notifyListeners();

      return true;
    } catch (e) {
      debugPrint("AUTO LOGIN ERROR: $e");
      return false;
    }
  }

  // --------------------------------------------------
  // REGISTER
  // --------------------------------------------------

  Future<bool> register(
    String name,
    String email,
    String password,
  ) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final String normalizedEmail =
          email.toLowerCase();

      final existing = await usersRef
          .where(
            'email',
            isEqualTo: normalizedEmail,
          )
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        errorMessage =
            "An account with this email already exists";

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
        isOnline: true,
        lastSeen: DateTime.now(),
        photoUrl: null,
      );

      await docRef.set(newUser.toJson());

      await _persistSession(newUser.id);

      currentUser = newUser;

      isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      debugPrint("REGISTER ERROR: $e");

      errorMessage =
          "Registration failed. Please try again.";

      isLoading = false;
      notifyListeners();

      return false;
    }
  }

  // --------------------------------------------------
  // LOGIN
  // --------------------------------------------------

  Future<bool> login(
    String email,
    String password,
  ) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final String normalizedEmail =
          email.toLowerCase();

      final query = await usersRef
          .where(
            'email',
            isEqualTo: normalizedEmail,
          )
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        errorMessage =
            "No account found with this email";

        isLoading = false;
        notifyListeners();

        return false;
      }

      final userDoc = query.docs.first;

      final UserModel user =
          UserModel.fromJson(
        userDoc.data()
            as Map<String, dynamic>,
      );

      if (user.passwordHash !=
          hashPassword(password)) {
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
      debugPrint("LOGIN ERROR: $e");

      errorMessage =
          "Login failed. Please try again.";

      isLoading = false;
      notifyListeners();

      return false;
    }
  }

  // --------------------------------------------------
  // PROFILE PHOTO
  // --------------------------------------------------

  Future<bool> uploadProfilePhoto(
    ImageSource source,
  ) async {
    if (currentUser == null) {
      errorMessage = "User is not logged in";
      notifyListeners();
      return false;
    }

    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      // --------------------------------------------------
      // PICK IMAGE
      // --------------------------------------------------

      final ImagePicker picker = ImagePicker();

      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 800,
        maxHeight: 800,
      );

      // User cancelled image picker
      if (image == null) {
        debugPrint(
          "IMAGE PICKER: User cancelled",
        );

        isLoading = false;
        notifyListeners();

        return false;
      }

      // --------------------------------------------------
      // USER ID
      // --------------------------------------------------

      final String userId = currentUser!.id;

      debugPrint(
        "USER ID: $userId",
      );

      debugPrint(
        "IMAGE PATH: ${image.path}",
      );

      // --------------------------------------------------
      // FIREBASE STORAGE REFERENCE
      // --------------------------------------------------

      final Reference storageRef =
          FirebaseStorage.instance
              .ref()
              .child('profile_pictures')
              .child('$userId.jpg');

      debugPrint(
        "STORAGE PATH: ${storageRef.fullPath}",
      );

      // --------------------------------------------------
      // READ IMAGE
      // --------------------------------------------------

      final bytes = await image.readAsBytes();

      debugPrint(
        "IMAGE SIZE: ${bytes.length} bytes",
      );

      // --------------------------------------------------
      // UPLOAD IMAGE
      // --------------------------------------------------

      final UploadTask uploadTask =
          storageRef.putData(
        bytes,
        SettableMetadata(
          contentType: 'image/jpeg',
        ),
      );

      final TaskSnapshot snapshot =
          await uploadTask;

      debugPrint(
        "UPLOAD COMPLETE: ${snapshot.state}",
      );

      debugPrint(
        "UPLOADED BYTES: ${snapshot.bytesTransferred}",
      );

      // --------------------------------------------------
      // CHECK FILE EXISTS
      // --------------------------------------------------

      final FullMetadata metadata =
          await storageRef.getMetadata();

      debugPrint(
        "FILE EXISTS: ${metadata.fullPath}",
      );

      // --------------------------------------------------
      // GET DOWNLOAD URL
      // --------------------------------------------------

      final String photoUrl =
          await storageRef.getDownloadURL();

      debugPrint(
        "DOWNLOAD URL: $photoUrl",
      );

      // --------------------------------------------------
      // UPDATE FIRESTORE
      // --------------------------------------------------

      await usersRef.doc(userId).update({
        'photoUrl': photoUrl,
      });

      debugPrint(
        "FIRESTORE PHOTO URL UPDATED",
      );

      // --------------------------------------------------
      // UPDATE LOCAL USER
      // --------------------------------------------------

      currentUser = UserModel(
        id: currentUser!.id,
        name: currentUser!.name,
        email: currentUser!.email,
        passwordHash:
            currentUser!.passwordHash,
        createdAt: currentUser!.createdAt,
        isOnline: currentUser!.isOnline,
        lastSeen: currentUser!.lastSeen,
        photoUrl: photoUrl,
      );

      // --------------------------------------------------
      // COMPLETE
      // --------------------------------------------------

      isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      debugPrint(
        "PROFILE PHOTO ERROR: $e",
      );

      errorMessage =
          "Could not upload profile picture.";

      isLoading = false;
      notifyListeners();

      return false;
    }
  }

  // --------------------------------------------------
  // LOGOUT
  // --------------------------------------------------

  Future<void> logout() async {
    await _clearSession();

    currentUser = null;
    errorMessage = null;

    notifyListeners();
  }
}