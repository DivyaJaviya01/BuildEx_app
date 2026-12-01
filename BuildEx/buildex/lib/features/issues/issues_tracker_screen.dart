import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../resources/theme/app_colors.dart';
import '../../resources/widgets/app_bar.dart';
import '../../resources/widgets/filter_chips.dart';
import '../../resources/widgets/info_card.dart';
import '../../resources/widgets/primary_button.dart';
import '../issues/report_issue_screen.dart';
import 'issue_detail_screen.dart';
import 'widgets/issue_card.dart';

// Owner: Divya. Figma: Issues & Defects Tracker.png.
class IssuesTrackerScreen extends StatefulWidget {
  static const route = '/issues';
  const IssuesTrackerScreen({super.key});

  @override
  State<IssuesTrackerScreen> createState() => _IssuesTrackerScreenState();
}

class _IssuesTrackerScreenState extends State<IssuesTrackerScreen> {
  int _filter = 2; // Open
  bool _searching = false;
  final TextEditingController _searchController = TextEditingController();
  final List<Map<String, dynamic>> _issues = [];

  int get _openCount => _issues.where((i) => i['status'] == 'OPEN').length;

  int get _criticalOpen => _issues
      .where((i) => i['status'] == 'OPEN' && (i['severity'] as String) == 'CRITICAL')
      .length;

  @override
  void initState() {
    super.initState();
    _loadIssues();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadIssues() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('site_issues')
          .where('project_id', isEqualTo: 'p1')
          .get();
      if (!mounted) return;
      final issues = <Map<String, dynamic>>[];
      for (final d in snap.docs) {
        final data = d.data();
        issues.add({
          'issue_id': (data['issue_id'] ?? d.id).toString(),
          'title': (data['title'] ?? '').toString(),
          'description': (data['description'] ?? '').toString(),
          'severity': (data['severity'] ?? 'MEDIUM').toString(),
          'status': (data['status'] ?? 'OPEN').toString(),
          'reporter': (data['reporter'] ?? 'Unknown').toString(),
          'created_at': data['created_at'],
        });
      }
      if (!mounted) return;
      setState(() => _issues
        ..clear()
        ..addAll(issues));
    } catch (e) {
      debugPrint('Issues load failed: $e');
    }
  }

  String _formatDate(dynamic createdAt) {
    if (createdAt is Timestamp) {
      final dt = createdAt.toDate();
      return '${dt.month}/${dt.day}/${dt.year}';
    }
    return 'Recently';
  }

  List<Map<String, dynamic>> get _visibleIssues {
    var list = List<Map<String, dynamic>>.from(_issues);
    final q = _searchController.text.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list
          .where((i) => (i['title'] as String).toLowerCase().contains(q) ||
              (i['description'] as String).toLowerCase().contains(q))
          .toList();
    }
    switch (_filter) {
      case 0:
        return list;
      case 1:
        return list.where((i) => (i['severity'] as String) == 'CRITICAL').toList();
      case 2:
        return list.where((i) => i['status'] == 'OPEN').toList();
      default:
        return list.where((i) => i['status'] == 'RESOLVED').toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visibleIssues;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: BuildExAppBar(
        title: 'Issues & Defects',
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => setState(() => _searching = !_searching),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_searching) Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search issues...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.textSecondary.withValues(alpha: 0.4)),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                InfoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('PROJECT', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      Row(
                        children: [
                          Expanded(
                            child: Text('Metro Line Phase 2A',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                          ),
                          Icon(Icons.warning_amber_outlined, size: 16, color: AppColors.danger),
                          SizedBox(width: 4),
                          Text('$_openCount Open ($_criticalOpen Critical)',
                              style: TextStyle(fontSize: 12, color: AppColors.danger, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FilterChips(
                  options: const ['All', 'Critical', 'Open', 'Resolved'],
                  selected: _filter,
                  onSelected: (i) => setState(() => _filter = i),
                ),
                const SizedBox(height: 12),
                if (visible.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('No issues found.'),
                  )
                else
                  ...visible.map((issue) {
                    final severity = (issue['severity'] as String).toUpperCase();
                    final status = (issue['status'] as String).toUpperCase();
                    return IssueCard(
                      severity: severity,
                      severityColor: _severityColor(severity),
                      status: status,
                      title: (issue['title'] as String).toString(),
                      reported: 'Reported: ${_formatDate(issue['created_at'])} by ${issue['reporter']}',
                      description: (issue['description'] as String).toString(),
                      resolved: status == 'RESOLVED',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => IssueDetailScreen(issueId: (issue['issue_id'] as String)),
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'REPORT NEW ISSUE',
                  icon: Icons.add_circle,
                  onPressed: () => Navigator.pushNamed(context, ReportIssueScreen.route),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _severityColor(String severity) {
    switch (severity) {
      case 'CRITICAL':
        return const Color(0xFFD32F2F);
      case 'HIGH':
        return const Color(0xFFF57C00);
      case 'MEDIUM':
        return const Color(0xFFFBC02D);
      default:
        return const Color(0xFF388E3C);
    }
  }
}
