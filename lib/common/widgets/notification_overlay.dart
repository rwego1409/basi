import 'package:flutter/material.dart';
import 'animated_state_widgets.dart';

class NotificationOverlay extends StatefulWidget {
  final Widget child;

  const NotificationOverlay({
    super.key,
    required this.child,
  });

  @override
  State<NotificationOverlay> createState() => NotificationOverlayState();

  static NotificationOverlayState? of(BuildContext context) {
    return context.findAncestorStateOfType<NotificationOverlayState>();
  }
}

class NotificationOverlayState extends State<NotificationOverlay> {
  final List<NotificationItem> _notifications = [];

  void showNotification(
    String message, {
    NotificationType type = NotificationType.info,
    Duration duration = const Duration(seconds: 4),
  }) {
    final notif = NotificationItem(
      id: DateTime.now().microsecond,
      message: message,
      type: type,
      duration: duration,
    );

    setState(() {
      _notifications.add(notif);
    });

    Future.delayed(duration, () {
      _removeNotification(notif.id);
    });
  }

  void _removeNotification(int id) {
    setState(() {
      _notifications.removeWhere((n) => n.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: _notifications.map((notif) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AnimatedNotificationWidget(
                      message: notif.message,
                      type: notif.type,
                      displayDuration: notif.duration,
                      onDismiss: () => _removeNotification(notif.id),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class NotificationItem {
  final int id;
  final String message;
  final NotificationType type;
  final Duration duration;

  NotificationItem({
    required this.id,
    required this.message,
    required this.type,
    required this.duration,
  });
}

extension NotificationContext on BuildContext {
  void showNotification(
    String message, {
    NotificationType type = NotificationType.info,
    Duration duration = const Duration(seconds: 4),
  }) {
    NotificationOverlay.of(this)?.showNotification(
      message,
      type: type,
      duration: duration,
    );
  }
}
