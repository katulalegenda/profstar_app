import 'video_model.dart';

class RecommendedVideo {
  const RecommendedVideo({
    required this.video,
    required this.score,
  });

  final VideoModel video;
  final double score;
}
