import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../resources/theme/app_colors.dart';
import '../../resources/widgets/alert_banner.dart';
import '../../resources/widgets/app_bar.dart';
import '../../resources/widgets/hero_image_card.dart';
import '../../resources/widgets/info_card.dart';
import '../../resources/widgets/primary_button.dart';
import '../../resources/widgets/secondary_button.dart';

// Owner: Divya. Figma: Issue Detail.png.
class IssueDetailScreen extends StatefulWidget {
  static const route = '/issues/detail';
  final String? issueId;
  const IssueDetailScreen({super.key, this.issueId});

  @override
  State<IssueDetailScreen> createState() => _IssueDetailScreenState();
}

class _IssueDetailScreenState extends State<IssueDetailScreen> {
  Map<String, dynamic>? _issue;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadIssue();
  }

  Future<void> _loadIssue() async {
    if (widget.issueId == null) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance.collection('site_issues').doc(widget.issueId).get();
      if (!mounted) return;
      setState(() {
        _issue = doc.data();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Issue load failed: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  String _formatDate(dynamic createdAt) {
    if (createdAt is Timestamp) {
      final dt = createdAt.toDate();
      return '${dt.month}/${dt.day}/${dt.year}';
    }
    return 'Recently';
  }

  Future<void> _resolveIssue() async {
    if (widget.issueId == null) return;
    try {
      await FirebaseFirestore.instance.collection('site_issues').doc(widget.issueId).update({
        'status': 'RESOLVED',
      });
      if (!mounted) return;
      setState(() => _issue = {...?_issue, 'status': 'RESOLVED'});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Issue marked as resolved!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to resolve issue: $e')),
      );
    }
  }

  Future<void> _reassignOrUpdateSeverity() async {
    final severities = ['LOW', 'MEDIUM', 'HIGH', 'CRITICAL'];
    final currentSeverity = (_issue?['severity'] as String? ?? 'MEDIUM').toUpperCase();
    int? picked = severities.indexOf(currentSeverity);
    if (picked == -1) picked = 1;
    final chosen = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Update Severity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            for (int i = 0; i < severities.length; i++)
              ListTile(
                title: Text(severities[i]),
                leading: Icon(
                  currentSeverity == severities[i] ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: currentSeverity == severities[i] ? AppColors.primary : AppColors.textSecondary,
                ),
                onTap: () => Navigator.pop(context, i),
              ),
          ],
        ),
      ),
    );
    if (chosen == null) return;
    try {
      await FirebaseFirestore.instance.collection('site_issues').doc(widget.issueId).update({
        'severity': severities[chosen],
      });
      if (!mounted) return;
      setState(() => _issue = {...?_issue, 'severity': severities[chosen]});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update severity: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: const BuildExAppBar(title: 'Issue Detail'),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final issue = _issue;
    final severity = (issue?['severity'] as String? ?? 'MEDIUM').toUpperCase();
    final status = (issue?['status'] as String? ?? 'OPEN').toUpperCase();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const BuildExAppBar(title: 'Issue Detail'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AlertBanner(
            title: severity == 'CRITICAL' ? 'CRITICAL BLOCKER' : '$severity ISSUE',
            body: (issue?['description'] as String? ?? ''),
            color: severity == 'CRITICAL' ? AppColors.danger : AppColors.accent,
            icon: Icons.warning_amber_outlined,
          ),
          const SizedBox(height: 12),
          const HeroImageCard(
            imageAsset: 'assets/images/issue_site.jpg',
            eyebrow: '',
            title: '',
          ),
          const SizedBox(height: 12),
          InfoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.person_outline, size: 16, color: AppColors.textSecondary),
                  SizedBox(width: 6),
                  Text('Reported By: ${issue?['reporter'] ?? 'Unknown'}', style: TextStyle(fontSize: 13)),
                ]),
                SizedBox(height: 4),
                Row(children: [
                  Icon(Icons.access_time, size: 16, color: AppColors.textSecondary),
                  SizedBox(width: 6),
                  Text(_formatDate(issue?['created_at']), style: TextStyle(fontSize: 13)),
                ]),
                Divider(height: 20),
                Text('Description', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                Text((issue?['description'] as String? ?? ''), style: TextStyle(fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Row(children: [
            Icon(Icons.forum_outlined, size: 20),
            SizedBox(width: 6),
            Text('Timeline & Comments', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ]),
          const SizedBox(height: 8),
          const _Comment(
            name: 'Jainil Trivedi',
            time: 'July 21, 11:30 AM',
            text: 'hollow sound detected.',
            tinted: false,
          ),
          const SizedBox(height: 8),
          const _Comment(
            name: 'Site Builder',
            time: 'July 21, 2:15 PM',
            text: 'Engineer dispatched for tomorrow.',
            tinted: true,
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: status == 'RESOLVED' ? 'ISSUE RESOLVED' : 'RESOLVE ISSUE',
            icon: Icons.check_circle,
            background: const Color(0xFF388E3C),
            foreground: Colors.white,
            onPressed: _resolveIssue,
          ),
          const SizedBox(height: 10),
          SecondaryButton(label: 'REASSIGN / UPDATE SEVERITY', icon: Icons.sync, onPressed: _reassignOrUpdateSeverity),
        ],
      ),
    );
  }
}

class _Comment extends StatelessWidget {
  final String name;
  final String time;
  final String text;
  final bool tinted;
  const _Comment({required this.name, required this.time, required this.text, this.tinted = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tinted ? AppColors.primary.withValues(alpha: 0.08) : AppColors.card,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                  child: Text(name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.primary))),
              Text(time, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 4),
          Text(text, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
