/// One "what to learn next" entry shown on the Insights screen.
class LearningRecommendation {
  const LearningRecommendation({
    required this.rank,
    required this.title,
    required this.priority,
    required this.description,
    required this.isHighPriority,
  });

  final int rank;
  final String title;
  final String priority;
  final String description;
  final bool isHighPriority;
}
