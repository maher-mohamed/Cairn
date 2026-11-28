import '../data/cairn_demo_data.dart';

class MentorBooking {
  const MentorBooking({
    required this.mentor,
    required this.slot,
    required this.topic,
  });

  final MentorItem mentor;
  final String slot;
  final String topic;
}
