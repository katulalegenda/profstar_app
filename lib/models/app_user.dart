import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { student, college }

class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.role,
    required this.name,
    required this.interests,
    this.avatarUrl,
  });

  final String id;
  final String email;
  final UserRole role;
  final String name;
  final List<String> interests;
  final String? avatarUrl;

  bool get isCollege => role == UserRole.college;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'role': role.name,
      'name': name,
      'interests': interests,
      'avatarUrl': avatarUrl,
    };
  }

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return AppUser(
      id: doc.id,
      email: data['email'] as String? ?? '',
      role: (data['role'] as String? ?? 'student') == 'college'
          ? UserRole.college
          : UserRole.student,
      name: data['name'] as String? ?? '',
      interests: List<String>.from(data['interests'] as List<dynamic>? ?? []),
      avatarUrl: data['avatarUrl'] as String?,
    );
  }
}
