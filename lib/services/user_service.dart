import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

class UserService {
  UserService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  // 🔥 СОЗДАНИЕ ПОЛЬЗОВАТЕЛЯ
  Future<void> createUser({
    required String uid,
    required String email,
  }) async {
    final doc = _users.doc(uid);

    final snapshot = await doc.get();
    if (snapshot.exists) return;

    await doc.set({
      'id': uid,
      'email': email,
      'name': email.split('@')[0],
      'isCollege': false,
      'interests': [],
    });
  }

  // 🔥 СЛУШАЕМ ПОЛЬЗОВАТЕЛЯ
  Stream<AppUser?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromDoc(doc);
    });
  }
}