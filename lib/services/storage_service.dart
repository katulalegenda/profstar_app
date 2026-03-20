import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Future<String> uploadVideo({
    required File file,
    required String userId,
  }) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.mp4';
    final ref = _storage.ref('videos/$userId/$fileName');
    await ref.putFile(file);
    return ref.getDownloadURL();
  }
}
