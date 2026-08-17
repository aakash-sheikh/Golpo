import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:golpo/models/user_model.dart';

class UserProvider with ChangeNotifier {
  final CollectionReference usersCollection =
      FirebaseFirestore.instance.collection('users');

  Stream<List<UserModel>> getAllUsersExcept(String currentUserId) {
    return usersCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => UserModel.fromJson(doc.data() as Map<String, dynamic>))
          .where((user) => user.id != currentUserId)
          .toList();
    });
  }
}