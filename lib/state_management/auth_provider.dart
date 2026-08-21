import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:golpo/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  // ============================================================
  // SESSION KEY
  // ============================================================

  static const String _userIdKey = 'golpo_user_id';

  // ============================================================
  // FIRESTORE
  // ============================================================

  final CollectionReference<Map<String, dynamic>> usersRef =
      FirebaseFirestore.instance.collection('users');

  // ============================================================
  // STATE
  // ============================================================

  UserModel? currentUser;

  bool isLoading = false;

  String? errorMessage;

  // ============================================================
  // PASSWORD HASH
  // ============================================================

  String hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  // ============================================================
  // SESSION
  // ============================================================

  Future<void> _persistSession(String userId) async {
    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    await prefs.setString(_userIdKey, userId);
  }

  Future<void> _clearSession() async {
    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    await prefs.remove(_userIdKey);
  }

  // ============================================================
  // AUTO LOGIN
  // ============================================================

  Future<bool> tryAutoLogin() async {
    try {
      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      final String? savedUserId =
          prefs.getString(_userIdKey);

      if (savedUserId == null ||
          savedUserId.trim().isEmpty) {
        return false;
      }

      final DocumentSnapshot<Map<String, dynamic>> doc =
          await usersRef.doc(savedUserId).get();

      if (!doc.exists || doc.data() == null) {
        await _clearSession();
        return false;
      }

      currentUser = UserModel.fromJson(
        doc.data()!,
      );

      notifyListeners();

      return true;
    } catch (e) {
      debugPrint(
        'AUTO LOGIN ERROR: $e',
      );

      currentUser = null;

      return false;
    }
  }

  // ============================================================
  // REGISTER
  // ============================================================

  Future<bool> register(
    String name,
    String email,
    String password,
  ) async {
    isLoading = true;
    errorMessage = null;

    notifyListeners();

    try {
      final String cleanName = name.trim();

      final String normalizedEmail =
          email.trim().toLowerCase();

      final String cleanPassword =
          password.trim();

      // --------------------------------------------------------
      // BASIC VALIDATION
      // --------------------------------------------------------

      if (cleanName.isEmpty) {
        errorMessage = 'Please enter your name.';
        isLoading = false;
        notifyListeners();
        return false;
      }

      if (normalizedEmail.isEmpty) {
        errorMessage = 'Please enter your email.';
        isLoading = false;
        notifyListeners();
        return false;
      }

      if (cleanPassword.isEmpty) {
        errorMessage = 'Please enter your password.';
        isLoading = false;
        notifyListeners();
        return false;
      }

      // --------------------------------------------------------
      // CHECK EXISTING EMAIL
      // --------------------------------------------------------

      final QuerySnapshot<Map<String, dynamic>> existing =
          await usersRef
              .where(
                'email',
                isEqualTo: normalizedEmail,
              )
              .limit(1)
              .get();

      if (existing.docs.isNotEmpty) {
        errorMessage =
            'An account with this email already exists.';

        isLoading = false;
        notifyListeners();

        return false;
      }

      // --------------------------------------------------------
      // CREATE USER
      // --------------------------------------------------------

      final DocumentReference<Map<String, dynamic>> docRef =
          usersRef.doc();

      final DateTime now = DateTime.now();

      final UserModel newUser = UserModel(
        id: docRef.id,
        name: cleanName,
        email: normalizedEmail,
        passwordHash: hashPassword(cleanPassword),
        createdAt: now,
        isOnline: true,
        lastSeen: now,
        photoUrl: null,
      );

      // --------------------------------------------------------
      // SAVE USER TO FIRESTORE
      // --------------------------------------------------------

      await docRef.set(
        newUser.toJson(),
      );

      // --------------------------------------------------------
      // SAVE SESSION
      // --------------------------------------------------------

      await _persistSession(
        newUser.id,
      );

      currentUser = newUser;

      isLoading = false;

      notifyListeners();

      return true;
    } catch (e) {
      debugPrint(
        'REGISTER ERROR: $e',
      );

      errorMessage =
          'Registration failed. Please try again.';

      isLoading = false;

      notifyListeners();

      return false;
    }
  }

  // ============================================================
  // LOGIN
  // ============================================================

  Future<bool> login(
    String email,
    String password,
  ) async {
    isLoading = true;
    errorMessage = null;

    notifyListeners();

    try {
      final String normalizedEmail =
          email.trim().toLowerCase();

      final String cleanPassword =
          password.trim();

      // --------------------------------------------------------
      // VALIDATION
      // --------------------------------------------------------

      if (normalizedEmail.isEmpty) {
        errorMessage = 'Please enter your email.';

        isLoading = false;
        notifyListeners();

        return false;
      }

      if (cleanPassword.isEmpty) {
        errorMessage = 'Please enter your password.';

        isLoading = false;
        notifyListeners();

        return false;
      }

      // --------------------------------------------------------
      // FIND USER
      // --------------------------------------------------------

      final QuerySnapshot<Map<String, dynamic>> query =
          await usersRef
              .where(
                'email',
                isEqualTo: normalizedEmail,
              )
              .limit(1)
              .get();

      if (query.docs.isEmpty) {
        errorMessage =
            'No account found with this email.';

        isLoading = false;
        notifyListeners();

        return false;
      }

      // --------------------------------------------------------
      // READ USER
      // --------------------------------------------------------

      final DocumentSnapshot<Map<String, dynamic>> userDoc =
          query.docs.first;

      final Map<String, dynamic>? data =
          userDoc.data();

      if (data == null) {
        errorMessage =
            'Unable to load your account.';

        isLoading = false;
        notifyListeners();

        return false;
      }

      final UserModel user =
          UserModel.fromJson(data);

      // --------------------------------------------------------
      // CHECK PASSWORD
      // --------------------------------------------------------

      final String enteredPasswordHash =
          hashPassword(cleanPassword);

      if (user.passwordHash != enteredPasswordHash) {
        errorMessage =
            'Incorrect password.';

        isLoading = false;
        notifyListeners();

        return false;
      }

      // --------------------------------------------------------
      // UPDATE ONLINE STATUS
      // --------------------------------------------------------

      try {
        await usersRef.doc(user.id).update({
          'isOnline': true,
          'lastSeen': Timestamp.fromDate(
            DateTime.now(),
          ),
        });
      } catch (e) {
        debugPrint(
          'ONLINE STATUS UPDATE ERROR: $e',
        );
      }

      // --------------------------------------------------------
      // SAVE SESSION
      // --------------------------------------------------------

      await _persistSession(
        user.id,
      );

      // --------------------------------------------------------
      // UPDATE LOCAL USER
      // --------------------------------------------------------

      currentUser = UserModel(
        id: user.id,
        name: user.name,
        email: user.email,
        passwordHash: user.passwordHash,
        createdAt: user.createdAt,
        isOnline: true,
        lastSeen: DateTime.now(),
        photoUrl: user.photoUrl,
      );

      isLoading = false;

      notifyListeners();

      return true;
    } catch (e) {
      debugPrint(
        'LOGIN ERROR: $e',
      );

      errorMessage =
          'Login failed. Please try again.';

      isLoading = false;

      notifyListeners();

      return false;
    }
  }

  // ============================================================
  // UPDATE PROFILE (NAME)
  // ============================================================

  Future<bool> updateProfile(String newName) async {
    if (currentUser == null) {
      errorMessage = 'User is not logged in.';
      notifyListeners();
      return false;
    }

    final String cleanName = newName.trim();

    if (cleanName.isEmpty) {
      errorMessage = 'Name cannot be empty.';
      notifyListeners();
      return false;
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final UserModel oldUser = currentUser!;

      await usersRef.doc(oldUser.id).update({
        'name': cleanName,
      });

      currentUser = UserModel(
        id: oldUser.id,
        name: cleanName,
        email: oldUser.email,
        passwordHash: oldUser.passwordHash,
        createdAt: oldUser.createdAt,
        isOnline: oldUser.isOnline,
        lastSeen: oldUser.lastSeen,
        photoUrl: oldUser.photoUrl,
      );

      isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      debugPrint('UPDATE PROFILE ERROR: $e');

      errorMessage = 'Could not update profile. Please try again.';

      isLoading = false;
      notifyListeners();

      return false;
    }
  }

  // ============================================================
  // PROFILE PHOTO
  // ============================================================

  Future<bool> uploadProfilePhoto(
    ImageSource source,
  ) async {
    if (currentUser == null) {
      errorMessage =
          'User is not logged in.';

      notifyListeners();

      return false;
    }

    try {
      isLoading = true;
      errorMessage = null;

      notifyListeners();

      // --------------------------------------------------------
      // PICK IMAGE
      // --------------------------------------------------------

      final ImagePicker picker =
          ImagePicker();

      final XFile? image =
          await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 800,
        maxHeight: 800,
      );

      // --------------------------------------------------------
      // USER CANCELLED
      // --------------------------------------------------------

      if (image == null) {
        debugPrint(
          'IMAGE PICKER: User cancelled.',
        );

        isLoading = false;

        notifyListeners();

        return false;
      }

      // --------------------------------------------------------
      // USER ID
      // --------------------------------------------------------

      final String userId =
          currentUser!.id;

      debugPrint(
        'USER ID: $userId',
      );

      debugPrint(
        'IMAGE PATH: ${image.path}',
      );

      // --------------------------------------------------------
      // READ IMAGE
      // --------------------------------------------------------

      final Uint8List bytes =
          await image.readAsBytes();

      debugPrint(
        'IMAGE SIZE: ${bytes.length} bytes',
      );

      if (bytes.isEmpty) {
        throw Exception(
          'Selected image is empty.',
        );
      }

      // --------------------------------------------------------
      // FIREBASE STORAGE
      // --------------------------------------------------------

      final Reference storageRef =
          FirebaseStorage.instance
              .ref()
              .child('profile_pictures')
              .child('$userId.jpg');

      debugPrint(
        'STORAGE PATH: ${storageRef.fullPath}',
      );

      // --------------------------------------------------------
      // UPLOAD
      // --------------------------------------------------------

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
        'UPLOAD COMPLETE: ${snapshot.state}',
      );

      debugPrint(
        'UPLOADED BYTES: ${snapshot.bytesTransferred}',
      );

      // --------------------------------------------------------
      // VERIFY UPLOAD
      // --------------------------------------------------------

      await storageRef.getMetadata();

      debugPrint(
        'FILE EXISTS: ${storageRef.fullPath}',
      );

      // --------------------------------------------------------
      // GET DOWNLOAD URL
      // --------------------------------------------------------

      final String photoUrl =
          await storageRef.getDownloadURL();

      debugPrint(
        'DOWNLOAD URL: $photoUrl',
      );

      // --------------------------------------------------------
      // UPDATE FIRESTORE
      // --------------------------------------------------------

      await usersRef.doc(userId).update({
        'photoUrl': photoUrl,
      });

      debugPrint(
        'FIRESTORE PHOTO URL UPDATED',
      );

      // --------------------------------------------------------
      // UPDATE LOCAL USER
      // --------------------------------------------------------

      final UserModel oldUser =
          currentUser!;

      currentUser = UserModel(
        id: oldUser.id,
        name: oldUser.name,
        email: oldUser.email,
        passwordHash: oldUser.passwordHash,
        createdAt: oldUser.createdAt,
        isOnline: oldUser.isOnline,
        lastSeen: oldUser.lastSeen,
        photoUrl: photoUrl,
      );

      isLoading = false;

      notifyListeners();

      return true;
    } catch (e) {
      debugPrint(
        'PROFILE PHOTO ERROR: $e',
      );

      errorMessage =
          'Could not upload profile picture.';

      isLoading = false;

      notifyListeners();

      return false;
    }
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> logout() async {
    try {
      if (currentUser != null) {
        try {
          await usersRef.doc(
            currentUser!.id,
          ).update({
            'isOnline': false,
            'lastSeen': Timestamp.fromDate(
              DateTime.now(),
            ),
          });
        } catch (e) {
          debugPrint(
            'LOGOUT STATUS UPDATE ERROR: $e',
          );
        }
      }

      await _clearSession();

      currentUser = null;
      errorMessage = null;
      isLoading = false;

      notifyListeners();
    } catch (e) {
      debugPrint(
        'LOGOUT ERROR: $e',
      );

      currentUser = null;
      errorMessage = null;
      isLoading = false;

      notifyListeners();
    }
  }
}