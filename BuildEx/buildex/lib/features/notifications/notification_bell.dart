import 'package:flutter/material.dart';

import 'notifications_screen.dart';

/// Shared bell used in every app bar. Opens the notifications inbox.
///
/// [color] lets dark/teal app bars force white icons; when null the icon
/// inherits the surrounding app bar's icon theme.
class NotificationBell extends StatelessWidget {
  final Color? color;
  const NotificationBell({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Notifications',
      icon: Icon(Icons.notifications_none_rounded, color: color),
      onPressed: () => Navigator.pushNamed(context, NotificationsScreen.route),
    );
  }
}
