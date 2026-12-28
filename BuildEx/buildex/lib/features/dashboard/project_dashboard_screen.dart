import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../resources/theme/app_colors.dart';
import '../notifications/notification_bell.dart';
import '../../resources/widgets/app_bar.dart';
import '../../resources/widgets/bottom_nav_bar.dart';
import '../../resources/widgets/hero_image_card.dart';
import '../../resources/widgets/info_card.dart';
import '../../resources/widgets/primary_button.dart';
import '../../resources/widgets/progress_ring.dart';
import '../../resources/widgets/status_badge.dart';
import '../../models/phase.dart';
import '../reports/daily_report_audit_screen.dart';
import '../attendance/worker_attendance_screen.dart';
import '../navigation/main_tabs.dart';
import 'widgets/mini_stat_card.dart';
import 'widgets/summary_row.dart';

// Owner: Divya. Figma: Project Dashboard.png.
class ProjectDashboardScreen extends StatefulWidget {
  static const route = '/dashboard';
  final String? projectId;
  const ProjectDashboardScreen({super.key, this.projectId});

  @override
  State<ProjectDashboardScreen> createState() => _ProjectDashboardScreenState();
}

class _ProjectDashboardScreenState extends State<ProjectDashboardScreen> {
  late final String _projectId;
  String _projectName = 'Metro Line Phase 2A';
  String _status = 'ACTIVE';
  double _overallProgress = 0.65;

  @override
  void initState() {
    super.initState();
    _projectId = widget.projectId ?? 'p1';
    _loadProject();
  }

  Future<void> _loadProject() async {
    try {
      final projectSnap = await FirebaseFirestore.instance
          .collection('projects')
          .doc(_projectId)
          .get();
      if (!mounted) return;
      final p = projectSnap.data() ?? <String, dynamic>{};
      final loadedName = (p['name'] ?? _projectName).toString();
      final loadedStatus = (p['status'] ?? 'ACTIVE').toString();
      final loadedProgress = ((p['overall_progress'] ?? 0) as num).toDouble();

      final phaseSnap = await FirebaseFirestore.instance
          .collection('phases')
          .where('project_id', isEqualTo: _projectId)
          .get();
      if (!mounted) return;
      final phases = phaseSnap.docs.map((d) => PhaseModel.fromJson(d.data())).toList();
      final avg = phases.isEmpty
          ? loadedProgress
          : (phases.map((ph) => ph.progressPercent).reduce((a, b) => a + b) / phases.length).toDouble();

      if (!mounted) return;
      setState(() {
        _projectName = loadedName;
        _status = loadedStatus;
        _overallProgress = avg;
      });
    } catch (e) {
      // Keep the last known values if the fetch fails.
      debugPrint('Dashboard load failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BuildExAppBar(
        title: _projectName,
        actions: [
          const NotificationBell(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const HeroImageCard(
            imageAsset: 'assets/images/site_hero.jpg',
            eyebrow: 'LOCATION',
            title: 'North Corridor Sector 7',
          ),
          const SizedBox(height: 12),
          InfoCard(
            child: Row(
              children: [
                ProgressRing(progress: _overallProgress, size: 80),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusBadge(label: 'STATUS: $_status', color: AppColors.primary),
                      SizedBox(height: 8),
                      Row(children: [
                        Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.textSecondary),
                        SizedBox(width: 6),
                        Text('Est. Completion: Oct 2026', style: TextStyle(fontSize: 12)),
                      ]),
                      SizedBox(height: 4),
                      Row(children: [
                        Icon(Icons.account_balance_wallet_outlined,
                            size: 14, color: AppColors.textSecondary),
                        SizedBox(width: 6),
                        Text('Allocated Budget: \$500K', style: TextStyle(fontSize: 12)),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
          ),
            const SizedBox(height: 12),
            const Row(
              children: [
                MiniStatCard(
                  label: 'SPENT TODAY',
                  value: '\$1,250',
                  note: '83% of daily cap',
                  accent: AppColors.primary,
                ),
                SizedBox(width: 12),
                MiniStatCard(
                  label: 'TOTAL COST',
                  value: '\$325,400',
                  note: '65% of total budget',
                  accent: AppColors.accent,
                ),
              ],
            ),
            const SizedBox(height: 12),
            InfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('DAILY SUMMARY', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  const SummaryRow(title: 'Daily Progress', subtitle: 'Completed', done: true),
                  SummaryRow(
                    title: 'Worker Attendance',
                    subtitle: '10 / 12 Present',
                    done: true,
                    onTap: () => Navigator.pushNamed(context, WorkerAttendanceScreen.route),
                  ),
                  const SummaryRow(title: 'Material Log', subtitle: '50 Bags Cement used', done: true),
                  const SummaryRow(title: 'Open Issues', subtitle: '1 Critical Defect', alert: true),
                ],
              ),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'VIEW DAILY REPORT DETAILS',
              onPressed: () => Navigator.pushNamed(context, DailyReportAuditScreen.route),
            ),
          ],
        ),
      bottomNavigationBar: BuildExBottomNav(
        currentIndex: 0,
        onTap: (index) => switchToTab(context, index),
      ),
    );
  }
}