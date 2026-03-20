import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../models/interaction_model.dart';
import '../../models/video_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../college/college_upload_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    final authService = AuthService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль'),
        actions: [
          IconButton(
            onPressed: () async {
              await authService.signOut();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder<List<InteractionModel>>(
        stream: firestoreService.watchUserInteractions(user.id),
        builder: (context, interactionSnapshot) {
          final interactions = interactionSnapshot.data ?? const <InteractionModel>[];
          return StreamBuilder<List<VideoModel>>(
            stream: user.isCollege
                ? firestoreService.watchCollegeVideos(user.id)
                : firestoreService.watchVideos(),
            builder: (context, videosSnapshot) {
              if (videosSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final videos = videosSnapshot.data ?? const <VideoModel>[];
              final likedIds =
                  interactions.where((item) => item.liked).map((item) => item.videoId).toSet();
              final watchedIds = interactions.map((item) => item.videoId).toSet();
              final likedVideos = videos.where((video) => likedIds.contains(video.id)).toList();
              final watchedVideos = videos.where((video) => watchedIds.contains(video.id)).toList();

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141B27),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(user.email, style: const TextStyle(color: Colors.white70)),
                        const SizedBox(height: 8),
                        Text(user.isCollege ? 'Роль: Колледж' : 'Роль: Студент'),
                        if (user.interests.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: user.interests
                                .map((interest) => Chip(label: Text(interest)))
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (user.isCollege) ...[
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CollegeUploadScreen(user: user),
                          ),
                        );
                      },
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Загрузить видео'),
                    ),
                  ],
                  const SizedBox(height: 24),
                  _VideoSection(
                    title: user.isCollege ? 'Мои видео' : 'Понравившиеся видео',
                    videos: user.isCollege ? videos : likedVideos,
                  ),
                  if (!user.isCollege) ...[
                    const SizedBox(height: 24),
                    _VideoSection(
                      title: 'История просмотров',
                      videos: watchedVideos,
                    ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _VideoSection extends StatelessWidget {
  const _VideoSection({
    required this.title,
    required this.videos,
  });

  final String title;
  final List<VideoModel> videos;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        if (videos.isEmpty)
          const Text('Пока пусто', style: TextStyle(color: Colors.white70))
        else
          ...videos.map((video) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF141B27),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.profession.isEmpty ? video.title : video.profession,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    video.title,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
