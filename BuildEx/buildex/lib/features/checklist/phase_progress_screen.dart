import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/phase.dart';
import '../../resources/theme/app_colors.dart';
import '../../resources/widgets/app_bar.dart';
import '../../resources/widgets/bottom_nav_bar.dart';
import '../../resources/widgets/info_card.dart';
import '../../resources/widgets/progress_ring.dart';
import 'widgets/phase_progress_row.dart';

// Owner: Divya. Figma: Phase Progress.png (-1 variant is identical + tab bar).
class PhaseProgressScreen extends StatefulWidget {
  static const route = '/phase-progress';
  const PhaseProgressScreen({super.key});

  @override
  State<PhaseProgressScreen> createState() => _PhaseProgressScreenState();
}

class _PhaseProgressScreenState extends State<PhaseProgressScreen> {
  final String _projectId = 'p1';
  final List<PhaseModel> _phases = [];
  double _overallProgress = 0.0;
  bool _isLoading = true;
  PhaseModel? _selectedPhase;

  @override
  void initState() {
    super.initState();
    _loadPhases();
  }

  Future<void> _loadPhases() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('phases')
          .where('project_id', isEqualTo: _projectId)
          .get();
      if (!mounted) return;
      final phases = snap.docs.map((d) => PhaseModel.fromJson(d.data())).toList();
      phases.sort((a, b) => a.phaseId.compareTo(b.phaseId));
      final avg = phases.isEmpty
          ? 0.0
          : phases.map((ph) => ph.progressPercent).reduce((a, b) => a + b) / phases.length;
      if (!mounted) return;
      setState(() {
        _phases
          ..clear()
          ..addAll(phases);
        _overallProgress = avg;
        _isLoading = false;
        _selectedPhase = phases.isEmpty
            ? null
            : phases.reduce((a, b) => a.progressPercent >= b.progressPercent ? a : b);
      });
    } catch (e) {
      debugPrint('Phase progress load failed: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  String _statusFor(double progress) {
    if (progress >= 1.0) return 'Completed';
    if (progress > 0) return 'In Progress';
    return 'Not Started';
  }

  Color _colorFor(double progress) {
    if (progress >= 1.0) return const Color(0xFF388E3C);
    if (progress > 0) return const Color(0xFFF57C00);
    return const Color(0xFF9E9E9E);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: BuildExAppBar(
        title: 'Phase Progress',
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notifications coming soon!')),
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
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Overall Progress', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            Text('${(_overallProgress * 100).round()}%', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.primary)),
                            SizedBox(height: 8),
                            Text('Est. Completion:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            Chip(label: Text('Oct 25, 2026', style: TextStyle(fontSize: 12))),
                          ],
                        ),
                      ),
                      ProgressRing(progress: _overallProgress, color: AppColors.accent),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Detailed Phases', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                if (_phases.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('No phases found for this project.'),
                  )
                else
                  for (final phase in _phases)
                    PhaseProgressRow(
                      name: phase.name,
                      progress: phase.progressPercent,
                      status: _statusFor(phase.progressPercent),
                      color: _colorFor(phase.progressPercent),
                      selected: identical(phase, _selectedPhase),
                    ),
              ],
            ),
      bottomNavigationBar: const BuildExBottomNav(currentIndex: 0),
    );
  }
}
