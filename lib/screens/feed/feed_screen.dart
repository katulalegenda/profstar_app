import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../models/video_model.dart';
import '../../services/firestore_service.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return StreamBuilder<List<VideoModel>>(
      stream: firestoreService.watchVideos(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final videos = snapshot.data!;

        return Scaffold(
          backgroundColor: Colors.black,
          body: PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: videos.length,
            itemBuilder: (context, index) {
              final video = videos[index];

              return Stack(
                fit: StackFit.expand,
                children: [
                  // ФЕЙК ВИДЕО
                  Container(
                    color: Colors.black,
                    child: Center(
                      child: Text(
                        video.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                        ),
                      ),
                    ),
                  ),

                  // градиент
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.black54,
                          Colors.black,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),

                  // ⭐ справа
                  Positioned(
                    right: 16,
                    bottom: 120,
                    child: Column(
                      children: [
                        const Icon(Icons.star, color: Colors.yellow),
                        Text('${video.likes}',
                            style: const TextStyle(color: Colors.white)),
                        const SizedBox(height: 16),
                        const Icon(Icons.remove_red_eye,
                            color: Colors.white),
                        Text('${video.views}',
                            style: const TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),

                  // текст
                  Positioned(
                    left: 16,
                    bottom: 40,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(video.profession,
                            style: const TextStyle(color: Colors.white)),
                        Text(video.collegeName,
                            style:
                                const TextStyle(color: Colors.greenAccent)),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}