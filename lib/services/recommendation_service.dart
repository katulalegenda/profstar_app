import 'dart:math';

import '../models/app_user.dart';
import '../models/interaction_model.dart';
import '../models/recommended_video.dart';
import '../models/video_model.dart';

class RecommendationService {
  const RecommendationService();

  List<RecommendedVideo> rankVideos({
    required AppUser user,
    required List<VideoModel> videos,
    required List<InteractionModel> interactions,
  }) {
    if (videos.isEmpty) {
      return const [];
    }

    final categoryScores = <String, double>{};
    for (final interest in user.interests) {
      categoryScores.update(interest, (value) => value + 4, ifAbsent: () => 4);
    }

    for (final interaction in interactions) {
      final likeBoost = interaction.liked ? 6.0 : 2.0;
      final watchBoost = min(interaction.watchTime / 8, 12).toDouble();
      for (final category in interaction.categories) {
        categoryScores.update(
          category,
          (value) => value + likeBoost + watchBoost,
          ifAbsent: () => likeBoost + watchBoost,
        );
      }
    }

    final random = Random(user.id.hashCode);
    final ranked = videos.map((video) {
      final allTags = [video.category, ...video.tags].toSet();
      final preferredScore = allTags.fold<double>(0, (sum, tag) {
        return sum + (categoryScores[tag] ?? 0);
      });
      final trendingScore = (video.likes * 2 + video.views / 10).toDouble();
      final randomScore = random.nextDouble() * 10;
      final totalScore =
          preferredScore * 0.6 + trendingScore * 0.3 + randomScore * 0.1;
      return RecommendedVideo(video: video, score: totalScore);
    }).toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    return ranked;
  }
}
