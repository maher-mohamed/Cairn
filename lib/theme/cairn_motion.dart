/// Shared motion timings for consistent, fluid Cairn interactions.
abstract final class CairnMotion {
  static const Duration fast = Duration(milliseconds: 220);
  static const Duration control = Duration(milliseconds: 320);
  static const Duration page = Duration(milliseconds: 520);
  static const Duration reveal = Duration(milliseconds: 680);
  static const Duration stagger = Duration(milliseconds: 55);
}
