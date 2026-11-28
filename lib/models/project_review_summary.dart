class ProjectReviewSummary {
  const ProjectReviewSummary({
    required this.projectTitle,
    required this.score,
    required this.metCount,
    required this.totalCount,
    required this.briefMatch,
    required this.codeQuality,
    required this.testsScore,
    required this.onTimeScore,
  });

  final String projectTitle;
  final double score;
  final int metCount;
  final int totalCount;
  final int briefMatch;
  final int codeQuality;
  final int testsScore;
  final int onTimeScore;
}
