/// Shared motion timings for consistent Cairn interactions and transitions.
abstract final class CairnMotion {
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration control = Duration(milliseconds: 260);
  static const Duration page = Duration(milliseconds: 420);
  static const Duration reveal = Duration(milliseconds: 560);
  static const Duration stagger = Duration(milliseconds: 70);
}
