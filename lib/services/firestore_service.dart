import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/interaction_model.dart';
import '../models/video_model.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _videos =>
      _firestore.collection('videos');
  CollectionReference<Map<String, dynamic>> get _interactions =>
      _firestore.collection('interactions');

  Stream<List<VideoModel>> watchVideos() {
    return _videos
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(VideoModel.fromDoc).toList());
  }

  Stream<List<VideoModel>> watchCollegeVideos(String collegeId) {
    return _videos
        .where('createdBy', isEqualTo: collegeId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(VideoModel.fromDoc).toList());
  }

  Stream<List<InteractionModel>> watchUserInteractions(String userId) {
    return _interactions
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(InteractionModel.fromDoc).toList());
  }

  Future<void> createVideo(VideoModel video) async {
    await _videos.add(video.toMap());
  }

  Future<void> addView(String videoId) async {
    if (videoId.isEmpty) {
      return;
    }
    await _videos.doc(videoId).set({
      'views': FieldValue.increment(1),
    }, SetOptions(merge: true));
  }

  Future<void> setLike({
    required String userId,
    required VideoModel video,
    required bool liked,
  }) async {
    final interactionId = '${userId}_${video.id}';
    final interactionRef = _interactions.doc(interactionId);
    final videoRef = _videos.doc(video.id);

    await _firestore.runTransaction((transaction) async {
      final interactionSnapshot = await transaction.get(interactionRef);
      final interactionData = interactionSnapshot.data();
      final previousLike = interactionData?['liked'] as bool? ?? false;
      final currentWatchTime = interactionData?['watchTime'] is num
          ? (interactionData?['watchTime'] as num).toInt()
          : 0;

      transaction.set(interactionRef, {
        'userId': userId,
        'videoId': video.id,
        'liked': liked,
        'watchTime': currentWatchTime,
        'categories': [video.category, ...video.tags].toSet().toList(),
      }, SetOptions(merge: true));

      if (previousLike == liked) {
        return;
      }

      transaction.set(videoRef, {
        'likes': FieldValue.increment(liked ? 1 : -1),
      }, SetOptions(merge: true));
    });
  }

  Future<void> saveWatchTime({
    required String userId,
    required VideoModel video,
    required int watchTime,
  }) async {
    final interactionId = '${userId}_${video.id}';
    await _interactions.doc(interactionId).set({
      'userId': userId,
      'videoId': video.id,
      'liked': false,
      'watchTime': watchTime,
      'categories': [video.category, ...video.tags].toSet().toList(),
    }, SetOptions(merge: true));
  }
}
