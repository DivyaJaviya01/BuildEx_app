import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../resources/theme/app_colors.dart';
import '../../resources/widgets/app_bar.dart';
import '../../resources/widgets/bottom_nav_bar.dart';
import '../../resources/widgets/filter_chips.dart';
import '../../resources/widgets/info_card.dart';
import '../../resources/widgets/status_badge.dart';
import 'daily_report_audit_screen.dart';
import '../navigation/main_tabs.dart';
import 'widgets/report_history_card.dart';

// Owner: Divya. Figma: Daily Reports History.png (title: Daily Reports).
class DailyReportsHistoryScreen extends StatefulWidget {
  static const route = '/reports-history';
  const DailyReportsHistoryScreen({super.key});

  @override
  State<DailyReportsHistoryScreen> createState() => _DailyReportsHistoryScreenState();
}

class _DailyReportsHistoryScreenState extends State<DailyReportsHistoryScreen> {
  final String _projectId = 'p1';
  final List<Map<String, dynamic>> _logs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    try {
      final logSnap = await FirebaseFirestore.instance
          .collection('daily_logs')
          .where('project_id', isEqualTo: _projectId)
          .get();
      final phasesSnap = await FirebaseFirestore.instance
          .collection('phases')
          .where('project_id', isEqualTo: _projectId)
          .get();
      final phaseAvg = phasesSnap.docs.isEmpty
          ? 0.0
          : phasesSnap.docs.map((d) => ((d.data()['progress_percent'] ?? 0.0) as num).toDouble()).reduce((a, b) => a + b) / phasesSnap.docs.length;

      final logs = <Map<String, dynamic>>[];
      for (final d in logSnap.docs) {
        final data = d.data();
        final date = data['date']?.toString() ?? '';
        final machineryHours = ((data['machinery_hours'] ?? 0.0) as num).toDouble();

        final attendanceSnap = await FirebaseFirestore.instance
            .collection('daily_attendance')
            .where('project_id', isEqualTo: _projectId)
            .where('date', isEqualTo: date)
            .get();
        int present = 0;
        for (final a in attendanceSnap.docs) {
          if (a.data()['is_present'] == true) present++;
        }

        final usageSnap = await FirebaseFirestore.instance
            .collection('daily_material_usages')
            .where('project_id', isEqualTo: _projectId)
            .where('date', isEqualTo: date)
            .get();
        double spent = 0;
        for (final u in usageSnap.docs) {
          spent += ((u.data()['quantity'] ?? 0.0) as num).toDouble();
        }

        final issueSnap = await FirebaseFirestore.instance
            .collection('site_issues')
            .where('project_id', isEqualTo: _projectId)
            .get();
        final openIssues = issueSnap.docs.where((i) => i.data()['status'] == 'OPEN').length;

        logs.add({
          'log_id': (data['log_id'] ?? d.id).toString(),
          'date': date,
          'notes': (data['notes'] ?? '').toString(),
          'machinery_hours': machineryHours,
          'status': (data['status'] ?? 'SUBMITTED').toString(),
          'progress': '+${(phaseAvg * 100).toStringAsFixed(1)}%',
          'attendance': '$present/${attendanceSnap.docs.length}',
          'spent': '\$${spent.toStringAsFixed(0)}',
          'issues': '$openIssues Critical',
        });
      }

      if (!mounted) return;
      setState(() {
        _logs
          ..clear()
          ..addAll(logs);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Daily reports history load failed: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BuildExAppBar(
        title: 'Daily Reports',
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Filters coming soon!')),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                InfoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                              child: Text('Project',
                                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary))),
                          StatusBadge(label: 'ACTIVE', color: AppColors.primary),
                        ],
                      ),
                      Text('Metro Line Phase 2A',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FilterChips(
                  options: const ['All', 'This Week', 'This Month', 'Draft'],
                  selected: 0,
                  onSelected: (i) {},
                ),
                const SizedBox(height: 12),
                if (_logs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('No daily reports found.'),
                  )
                else
                  ..._logs.map((log) {
                    return ReportHistoryCard(
                      date: log['date'] as String,
                      badge: (log['status'] as String) == 'DRAFT' ? 'DRAFT' : 'SUBMITTED',
                      draft: (log['status'] as String) == 'DRAFT',
                      progress: log['progress'] as String,
                      attendance: log['attendance'] as String,
                      spent: log['spent'] as String,
                      issues: log['issues'] as String,
                      issueAlert: ((log['issues'] as String).split(' ').first) == '1',
                      onTap: () => Navigator.pushNamed(context, DailyReportAuditScreen.route),
                    );
                  }),
              ],
            ),
      bottomNavigationBar: BuildExBottomNav(
        currentIndex: 0,
        onTap: (index) => switchToTab(context, index),
      ),
    );
  }
}
