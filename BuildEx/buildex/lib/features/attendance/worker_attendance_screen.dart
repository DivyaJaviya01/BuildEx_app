import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../resources/widgets/app_bar.dart';
import '../../resources/widgets/stat_card.dart';
import '../../resources/widgets/search_field.dart';
import '../../resources/widgets/section_header.dart';
import '../../resources/widgets/worker_tile.dart';
import '../../resources/widgets/primary_button.dart';
import '../../resources/theme/app_colors.dart';
import '../notifications/notification_bell.dart';
import '../../data/mock_data.dart';
import 'attendance_history_screen.dart';

// Owner: Jainil. Figma: Worker Attendance.
class WorkerAttendanceScreen extends StatefulWidget {
  static const route = '/attendance';
  const WorkerAttendanceScreen({super.key});

  @override
  State<WorkerAttendanceScreen> createState() => _WorkerAttendanceScreenState();
}

class _WorkerAttendanceScreenState extends State<WorkerAttendanceScreen> {
  final String _projectId = 'p1';
  late List<Map<String, dynamic>> _workers;
  String _searchQuery = '';

  String get _today {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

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
      final loaded = <Map<String, dynamic>>[];
      for (final d in snap.docs) {
        final data = d.data();
        loaded.add({
          'docId': d.id,
          'attendance_id': (data['attendance_id'] ?? d.id).toString(),
          'name': (data['worker_name'] ?? '').toString(),
          'role': _roleFor((data['worker_name'] ?? '').toString()),
          'present': data['is_present'] == true,
        });
      }
      if (!mounted) return;
      setState(() => _workers = loaded);
    } catch (e) {
      debugPrint('Attendance load failed: $e');
    }
  }

  String _roleFor(String name) {
    for (final w in MockData.workers) {
      if (w['name'] == name) {
        return w['role'] as String;
      }
    }
    return 'Worker';
  }

  int get _total => _workers.length;
  int get _present => _workers.where((w) => w['present'] == true).length;
  int get _absent => _total - _present;

  Future<void> _saveAttendance() async {
    try {
      for (final w in _workers) {
        final docId = w['docId'] as String;
        final workerName = w['name'] as String;
        await FirebaseFirestore.instance
            .collection('daily_attendance')
            .doc(docId)
            .set({
              'attendance_id': (w['attendance_id'] ?? docId).toString(),
              'project_id': _projectId,
              'date': _today,
              'worker_name': workerName,
              'is_present': w['present'] == true,
            }, SetOptions(merge: true));
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Attendance saved successfully!'), duration: Duration(seconds: 2)),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save attendance: $e')),
      );
    }
  }

  void _showFilter() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Filter Options', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('All Workers'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.check_circle_outline, color: Colors.green),
              title: const Text('Present Only'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.cancel_outlined, color: Colors.red),
              title: const Text('Absent Only'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: const Text('By Role'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredWorkers = _workers.where((w) {
      final name = (w['name'] as String).toLowerCase();
      final role = (w['role'] as String).toLowerCase();
      final query = _searchQuery.toLowerCase();
      return name.contains(query) || role.contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: BuildExAppBar(
        title: 'Worker Attendance',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Attendance History',
            onPressed: () => Navigator.pushNamed(context, AttendanceHistoryScreen.route),
          ),
          const NotificationBell(),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Text(
              'CURRENT SITE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            const Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                SizedBox(width: 4),
                Text(
                  'Harbor View Residential Plaza',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Shift: 08:00 AM - 05:00 PM (General Shift)',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),

            // Stat Cards
            StatTriple(
              stats: [
                (
                  label: 'TOTAL',
                  value: _total.toString(),
                  color: AppColors.textPrimary,
                ),
                (
                  label: 'PRESENT',
                  value: _present.toString(),
                  color: AppColors.primary,
                ),
                (
                  label: 'ABSENT',
                  value: _absent.toString(),
                  color: AppColors.danger,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Search Field
            SearchField(
              hint: 'Search workers or roles...',
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
            ),
            const SizedBox(height: 24),

            // Roll Call Header
            SectionHeader(
              title: 'Worker Roll Call',
              action: IconButton(
                icon: const Icon(Icons.filter_list, color: AppColors.primary),
                onPressed: _showFilter,
              ),
            ),
            const SizedBox(height: 12),

            // Worker List
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredWorkers.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final w = filteredWorkers[index];
                final origIndex = _workers.indexWhere(
                  (orig) => orig['name'] == w['name'],
                );

                return WorkerTile(
                  name: w['name'] as String,
                  subtitle: w['role'] as String,
                  badge: '',
                  present: w['present'] as bool,
                  onToggle: (val) {
                    setState(() {
                      _workers[origIndex]['present'] = val;
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 32),

            // Save Button
            PrimaryButton(label: 'SAVE ATTENDANCE', onPressed: _saveAttendance),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}