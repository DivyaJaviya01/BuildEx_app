import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../resources/theme/app_colors.dart';
import '../notifications/notification_bell.dart';
import '../../resources/widgets/app_bar.dart';
import '../../resources/widgets/bottom_nav_bar.dart';
import '../../resources/widgets/search_field.dart';
import '../../data/mock_data.dart';
import '../hub/project_hub_screen.dart';
import '../dashboard/project_dashboard_screen.dart';
import '../navigation/main_tabs.dart';
import 'add_project_screen.dart';
import 'widgets/project_card.dart';
import 'widgets/quick_action_card.dart';

// Owner: Divya. Figma: My Project.png.
// Prototype redirect (system_design/08_page_redirection_flow.md:19): tapping a
// project opens Hub (contractor) or Dashboard (builder) by role. Role check is
// implicit at login in Figma; this demo toggle stands in until TSEE backend.
class MyProjectsScreen extends StatefulWidget {
  static const route = '/projects';
  final String? role;
  const MyProjectsScreen({super.key, this.role});

  @override
  State<MyProjectsScreen> createState() => _MyProjectsScreenState();
}

class _MyProjectsScreenState extends State<MyProjectsScreen> {
  bool _isBuilder = false; // Set from login role (BUILDER) via widget.role.
  List<Map<String, dynamic>> _projects = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _isBuilder = widget.role == 'BUILDER';
    _loadProjects();
    _loadRole();
  }

  Future<void> _loadRole() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? 'u1';
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (!mounted) return;
      setState(() => _isBuilder = (userDoc.data()?['role'] as String?) == 'BUILDER');
    } catch (e) {
      debugPrint('Role load failed: $e');
    }
  }

  Future<void> _loadProjects() async {
    try {
      final snap = await FirebaseFirestore.instance.collection('projects').get();
      if (!mounted) return;
      setState(() {
        _projects = snap.docs.map((d) => <String, dynamic>{
          'id': (d.data()['project_id'] ?? d.id).toString(),
          'docId': d.id,
          'name': (d.data()['name'] ?? '').toString(),
          'location': (d.data()['location'] ?? '').toString(),
          'badge': (d.data()['status'] ?? 'ACTIVE').toString(),
          'report': (d.data()['report'] ?? '').toString(),
          'progress': ((d.data()['overall_progress'] ?? 0) as num).toDouble(),
          'warning': false,
        }).toList();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _projects = List<Map<String, dynamic>>.from(
        MockData.projectProgress.map((p) => Map<String, dynamic>.from(p)),
      ));
    }
  }

  void _goTab(int i) {
    switchToTab(context, i, currentIndex: 0);
  }

  void _openProject(String projectId) {
    Navigator.pushNamed(
        context,
        _isBuilder ? ProjectDashboardScreen.route : ProjectHubScreen.route,
        arguments: {'projectId': projectId});
  }

  // Open the Add Project form, then reload so the new project shows up.
  Future<void> _openAddProject() async {
    await Navigator.pushNamed(context, AddProjectScreen.route);
    if (!mounted) return;
    await _loadProjects();
  }

  // Confirm, then delete the project from Firestore and the local list.
  Future<void> _deleteProject(Map<String, dynamic> project) async {
    final name = (project['name'] ?? 'this project').toString();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete project?'),
        content: Text('Remove "$name" from your project list? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final docId = project['docId']?.toString();
    if (docId != null) {
      try {
        await FirebaseFirestore.instance
            .collection('projects')
            .doc(docId)
            .delete();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete project: $e')),
        );
        return;
      }
    }

    if (!mounted) return;
    setState(() => _projects.removeWhere((p) => p['id'] == project['id']));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"$name" deleted')),
    );

    // Re-sync with Firestore in case other projects changed too.
    await _loadProjects();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchQuery.trim().toLowerCase();
    final visibleProjects = _projects.where((p) {
      final name = (p['name'] ?? '').toString().toLowerCase();
      final location = (p['location'] ?? '').toString().toLowerCase();
      return name.contains(query) || location.contains(query);
    }).toList();
    return Scaffold(
      appBar: BuildExAppBar(
        leading: const Icon(Icons.build_outlined),
        title: 'My Projects',
        actions: [
          IconButton(
            tooltip: _isBuilder ? 'Builder view' : 'Contractor view',
            icon: Icon(_isBuilder ? Icons.business_outlined : Icons.engineering_outlined),
            onPressed: () => setState(() => _isBuilder = !_isBuilder),
          ),
          const NotificationBell(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${_projects.where((p) => (p['badge'] ?? '') == 'ACTIVE').length} Active Projects', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const Text('Q3 Performance Cycle', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 12),
          SearchField(
            hint: 'Search projects...',
            onChanged: (val) => setState(() => _searchQuery = val),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              QuickActionCard(
                label: 'New Project',
                icon: Icons.add_circle,
                highlighted: true,
                onTap: _openAddProject,
              ),
              const SizedBox(width: 12),
              QuickActionCard(
                label: 'Analytics',
                icon: Icons.bar_chart,
                onTap: () => Navigator.pushNamed(context, ProjectDashboardScreen.route),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final p in visibleProjects)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ProjectCard(
                name: p['name']! as String,
                location: p['location']! as String,
                badge: p['badge']! as String,
                report: p['report']! as String,
                progress: (p['progress']! as num).toDouble(),
                warning: p['warning']! as bool,
                onTap: () => _openProject((p['id'] as String?) ?? 'p1'),
                onDelete: () => _deleteProject(p),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.textPrimary,
        onPressed: _openAddProject,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BuildExBottomNav(currentIndex: 0, onTap: _goTab),
    );
  }
}
