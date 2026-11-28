import 'package:material_ui/material_ui.dart';

class AppNotification {
  const AppNotification({
    required this.title,
    required this.subtitle,
    required this.timeAgo,
    required this.icon,
    this.routeTarget,
    this.isRead = false,
  });

  final String title;
  final String subtitle;
  final String timeAgo;
  final IconData icon;
  final String? routeTarget;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        title: title,
        subtitle: subtitle,
        timeAgo: timeAgo,
        icon: icon,
        routeTarget: routeTarget,
        isRead: isRead ?? this.isRead,
      );
}
