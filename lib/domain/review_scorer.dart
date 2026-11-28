import '../models/project_review_summary.dart';

/// Demo scoring for a submitted project.
///
/// This is a placeholder for the real AI review. Keeping it in one pure
/// function means the backend call can replace it without touching state.
class ReviewScorer {
  const ReviewScorer._();

  static ProjectReviewSummary score({
    required String projectTitle,
    required int metCount,
    required int totalCount,
  }) {
    final briefScore =
        totalCount == 0 ? 0 : ((metCount / totalCount) * 100).round();
    final codeQuality = (76 + (metCount * 2)).clamp(70, 96);
    final testsScore = metCount >= totalCount ? 86 : 68;
    final overall =
        ((briefScore * 0.4 + codeQuality * 0.3 + testsScore * 0.2 + 100 * 0.1) /
                10)
            .clamp(5.0, 9.8);

    return ProjectReviewSummary(
      projectTitle: projectTitle,
      score: double.parse(overall.toStringAsFixed(1)),
      metCount: metCount,
      totalCount: totalCount,
      briefMatch: briefScore,
      codeQuality: codeQuality,
      testsScore: testsScore,
      onTimeScore: 100,
    );
  }
}
