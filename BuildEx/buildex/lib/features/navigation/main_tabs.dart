import 'package:flutter/material.dart';

import '../profile/my_profile_screen.dart';
import '../projects/my_projects_screen.dart';
import '../tasks/my_tasks_screen.dart';
import '../team/my_team_screen.dart';

/// Route names for the four primary bottom-nav destinations, in tab order:
/// Projects (0) | Tasks (1) | Team (2) | Profile (3).
const List<String> mainTabRoutes = [
  MyProjectsScreen.route,
  MyTasksScreen.route,
  MyTeamScreen.route,
  MyProfileScreen.route,
];

/// Switches to the bottom-nav tab at [index].
///
/// Uses pushReplacementNamed so tapping tabs does not stack duplicate pages.
/// Pass [currentIndex] on the four main tab screens so tapping the already
/// active tab is a no-op; omit it from nested screens so a tab still navigates.
void switchToTab(BuildContext context, int index, {int? currentIndex}) {
  if (index == currentIndex) return;
  if (index < 0 || index >= mainTabRoutes.length) return;
  Navigator.pushReplacementNamed(context, mainTabRoutes[index]);
}
