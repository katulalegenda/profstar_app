import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../models/app_user.dart';
import '../../models/interaction_model.dart';
import '../../models/recommended_video.dart';
import '../../models/video_model.dart';
import '../../services/firestore_service.dart';
import '../../services/recommendation_service.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    const recommendationService = RecommendationService();

    return StreamBuilder<List<VideoModel>>(
      stream: firestoreService.watchVideos(),
      builder: (context, videosSnapshot) {
        if (videosSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final videos = videosSnapshot.data ?? const <VideoModel>[];
        return StreamBuilder<List<InteractionModel>>(
          stream: firestoreService.watchUserInteractions(user.id),
          builder: (context, interactionSnapshot) {
            if (interactionSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final interactions =
                interactionSnapshot.data ?? const <InteractionModel>[];
            final recommended = recommendationService.rankVideos(
              user: user,
              videos: videos,
              interactions: interactions,
            );

            if (recommended.isEmpty) {
              return const Scaffold(
                body: Center(
                  child: Text(
                    'Пока нет видео',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              );
            }

            return Scaffold(
              body: PageView.builder(
                scrollDirection: Axis.vertical,
                itemCount: recommended.length,
                itemBuilder: (context, index) {
                  final video = recommended[index].video;
                  final isLiked = interactions.any(
                    (item) => item.videoId == video.id && item.liked,
                  );
                  return FeedVideoCard(
                    recommendedVideo: recommended[index],
                    isLiked: isLiked,
                    onViewed: () => firestoreService.addView(video.id),
                    onLikeToggle: () => firestoreService.setLike(
                      userId: user.id,
                      video: video,
                      liked: !isLiked,
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

class FeedVideoCard extends StatefulWidget {
  const FeedVideoCard({
    super.key,
    required this.recommendedVideo,
    required this.isLiked,
    required this.onViewed,
    required this.onLikeToggle,
  });

  final RecommendedVideo recommendedVideo;
  final bool isLiked;
  final Future<void> Function() onViewed;
  final Future<void> Function() onLikeToggle;

  @override
  State<FeedVideoCard> createState() => _FeedVideoCardState();
}

class _FeedVideoCardState extends State<FeedVideoCard> {
  VideoPlayerController? _controller;
  bool _isLoading = true;
  bool _hasError = false;
  bool _viewTracked = false;
  bool _likeBusy = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    final url = widget.recommendedVideo.video.videoUrl.trim();
    if (url.isEmpty || (!url.startsWith('http://') && !url.startsWith('https://'))) {
      if (!mounted) {
        return;
      }
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
      return;
    }

    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.play();

      if (!_viewTracked) {
        _viewTracked = true;
        await widget.onViewed();
      }

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _isLoading = false;
      });
    } catch (_) {
      await controller.dispose();
      if (!mounted) {
        return;
      }
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _togglePause() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _toggleLike() async {
    if (_likeBusy) {
      return;
    }

    setState(() => _likeBusy = true);
    try {
      await widget.onLikeToggle();
    } finally {
      if (mounted) {
        setState(() => _likeBusy = false);
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.recommendedVideo.video;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_hasError || _controller == null || !_controller!.value.isInitialized) {
      return Container(
        color: Colors.black,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: const Text(
          'Видео не загрузилось',
          style: TextStyle(color: Colors.white, fontSize: 18),
          textAlign: TextAlign.center,
        ),
      );
    }

    return GestureDetector(
      onTap: _togglePause,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _controller!.value.size.width,
              height: _controller!.value.size.height,
              child: VideoPlayer(_controller!),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Color(0x22000000),
                  Color(0xCC000000),
                ],
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 120,
            child: Column(
              children: [
                IconButton.filled(
                  onPressed: _likeBusy ? null : _toggleLike,
                  icon: Icon(
                    widget.isLiked ? Icons.favorite : Icons.favorite_border,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text('${video.likes}', style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 16),
                const Icon(Icons.remove_red_eye_outlined, color: Colors.white),
                const SizedBox(height: 8),
                Text('${video.views}', style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 88,
            bottom: 36,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.profession.isEmpty ? video.title : video.profession,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  video.collegeName.isEmpty ? 'Колледж' : video.collegeName,
                  style: const TextStyle(
                    color: Color(0xFF63F5B0),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (video.title.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    video.title,
                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
