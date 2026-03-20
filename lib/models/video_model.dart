import 'package:cloud_firestore/cloud_firestore.dart';

class VideoModel {
  const VideoModel({
    required this.id,
    required this.title,
    required this.profession,
    required this.description,
    required this.category,
    required this.videoUrl,
    required this.collegeName,
    required this.createdBy,
    required this.likes,
    required this.views,
    required this.tags,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String profession;
  final String description;
  final String category;
  final String videoUrl;
  final String collegeName;
  final String createdBy;
  final int likes;
  final int views;
  final List<String> tags;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'profession': profession,
      'description': description,
      'category': category,
      'videoUrl': videoUrl,
      'collegeName': collegeName,
      'createdBy': createdBy,
      'likes': likes,
      'views': views,
      'tags': tags,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  static int _readInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return 0;
  }

  static List<String> _readTags(dynamic value, String fallbackCategory) {
    if (value is List) {
      return value.map((item) => item.toString()).where((item) => item.isNotEmpty).toList();
    }
    if (fallbackCategory.isEmpty) {
      return const [];
    }
    return [fallbackCategory];
  }

  factory VideoModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final timestamp = data['createdAt'];
    final category = data['category'] as String? ?? '';
    return VideoModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      profession: data['profession'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: category,
      videoUrl: data['videoUrl'] as String? ?? '',
      collegeName: data['collegeName'] as String? ?? '',
      createdBy: data['createdBy'] as String? ?? '',
      likes: _readInt(data['likes']),
      views: _readInt(data['views']),
      tags: _readTags(data['tags'], category),
      createdAt: timestamp is Timestamp ? timestamp.toDate() : DateTime.now(),
    );
  }
}
