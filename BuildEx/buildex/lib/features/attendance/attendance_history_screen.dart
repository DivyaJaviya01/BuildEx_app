import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../resources/widgets/app_bar.dart';
import '../../resources/widgets/stat_card.dart';
import '../../resources/widgets/section_header.dart';
import '../../resources/widgets/worker_tile.dart';
import '../../resources/theme/app_colors.dart';
import 'worker_attendance_screen.dart';
// Owner: Jainil. Figma: Attendance History.
class AttendanceHistoryScreen extends StatefulWidget {
  static const route = '/attendance/history';
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() => _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  final String _projectId = 'p1';
  final List<Map<String, dynamic>> _crew = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAttendance();
  }

  Future<void> _loadAttendance() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('daily_attendance')
          .where('project_id', isEqualTo: _projectId)
          .get();
      if (!mounted) return;
      final crew = <Map<String, dynamic>>[];
      for (final d in snap.docs) {
        final data = d.data();
        crew.add({
          'name': (data['worker_name'] ?? '').toString(),
          'role': (data['worker_name'] ?? '').toString(),
          'present': data['is_present'] == true,
        });
      }
      if (!mounted) return;
      setState(() {
        _crew
          ..clear()
          ..addAll(crew);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Attendance history load failed: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: BuildExAppBar(
        title: 'Attendance History',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Date picker coming soon!')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Project & Date Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Project', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                      Text('Metro Line Phase 2A',
                          style: TextStyle(
                              color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 14)),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Date', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                      Text('Thursday, July 23, 2026',
                          style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Date Picker Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildDateBox('Mon', '20', false),
                _buildDateBox('Tue', '21', false),
                _buildDateBox('Wed', '22', false),
                _buildDateBox('Thu', '23', true), // Active
                _buildDateBox('Fri', '24', false),
                _buildDateBox('Sat', '25', false),
              ],
            ),
            const SizedBox(height: 24),

            // Stats
            const StatTriple(
              stats: [
                (label: 'Total Crew', value: '12', color: AppColors.textPrimary),
                (label: 'Present', value: '10', color: AppColors.success),
                (label: 'Absent', value: '2', color: AppColors.danger),
              ],
            ),
            const SizedBox(height: 24),

            // Section Header
            const SectionHeader(
              title: 'Crew Attendance',
              action: Text('4 Records', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            ),
            const SizedBox(height: 12),

            // Worker List
            if (_isLoading)
              const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
            else if (_crew.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text('No attendance records found.'),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _crew.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final worker = _crew[index];
                  final present = worker['present'] as bool;
                  return WorkerTile(
                    name: worker['name'] as String,
                    subtitle: worker['role'] as String,
                    badge: present ? 'PRESENT' : 'ABSENT',
                    badgeColor: present ? AppColors.success : AppColors.danger,
                    present: present,
                  );
                },
              ),
            const SizedBox(height: 32),

            // Edit Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.textPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () =>
                    Navigator.pushNamed(context, WorkerAttendanceScreen.route),
                icon: const Icon(Icons.edit),
                label: const Text("EDIT TODAY'S ATTENDANCE",
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildDateBox(String day, String date, bool isActive) {
    return Container(
      width: 50,
      height: 60,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isActive ? AppColors.primary : AppColors.textSecondary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(day,
              style: TextStyle(
                  fontSize: 12, color: isActive ? Colors.white : AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(date,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.white : AppColors.textPrimary)),
        ],
      ),
    );
  }
}
