import 'package:cloud_firestore/cloud_firestore.dart';

class InteractionModel {
  const InteractionModel({
    required this.id,
    required this.userId,
    required this.videoId,
    required this.liked,
    required this.watchTime,
    required this.categories,
  });

  final String id;
  final String userId;
  final String videoId;
  final bool liked;
  final int watchTime;
  final List<String> categories;

  static int _readInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return 0;
  }

  factory InteractionModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return InteractionModel(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      videoId: data['videoId'] as String? ?? '',
      liked: data['liked'] as bool? ?? false,
      watchTime: _readInt(data['watchTime']),
      categories: List<String>.from(
        data['categories'] as List<dynamic>? ?? const [],
      ),
    );
  }
}
