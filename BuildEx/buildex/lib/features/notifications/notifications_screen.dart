import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../resources/theme/app_colors.dart';
import '../../resources/widgets/app_bar.dart';

// Shared notifications inbox opened by the bell on every app bar.
class NotificationsScreen extends StatefulWidget {
  static const route = '/notifications';
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<Map<String, dynamic>> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      try {
        final snap = await FirebaseFirestore.instance
            .collection('notifications')
            .where('user_id', isEqualTo: uid)
            .get();
        if (snap.docs.isNotEmpty) {
          final list = snap.docs.map((d) {
            final data = d.data();
            return <String, dynamic>{
              'docId': d.id,
              'title': (data['title'] ?? 'Notification').toString(),
              'body': (data['body'] ?? data['message'] ?? '').toString(),
              'type': (data['type'] ?? 'info').toString(),
              'time': _formatTime(data['created_at'] ?? data['timestamp']),
              'read': (data['read'] ?? data['is_read'] ?? false) == true,
            };
          }).toList();
          list.sort((a, b) {
            final aRank = a['read'] != true ? 0 : 1;
            final bRank = b['read'] != true ? 0 : 1;
            return aRank.compareTo(bRank);
          });
          if (!mounted) return;
          setState(() {
            _items
              ..clear()
              ..addAll(list);
            _isLoading = false;
          });
          return;
        }
      } catch (_) {
        // Fall through to the demo feed below.
      }
    }
    if (!mounted) return;
    setState(() {
      _items
        ..clear()
        ..addAll(_demoFeed());
      _isLoading = false;
    });
  }

  List<Map<String, dynamic>> _demoFeed() => [
        {
          'title': 'New task assigned',
          'body': 'Inspect rebar on Level 3 — due today.',
          'type': 'task',
          'time': '5m ago',
          'read': false,
        },
        {
          'title': 'Material delivery logged',
          'body': '50 bags of cement received at Harbor View.',
          'type': 'material',
          'time': '1h ago',
          'read': false,
        },
        {
          'title': 'Issue reported',
          'body': 'Hairline crack reported near stairwell B.',
          'type': 'issue',
          'time': '3h ago',
          'read': true,
        },
        {
          'title': 'Daily report approved',
          'body': 'Your report for 1 Dec was reviewed and approved.',
          'type': 'report',
          'time': '1d ago',
          'read': true,
        },
        {
          'title': 'Team member joined',
          'body': 'Rohan Mehta joined the Harbor View team.',
          'type': 'team',
          'time': '2d ago',
          'read': true,
        },
      ];

  String _formatTime(dynamic value) {
    DateTime? dt;
    if (value is Timestamp) dt = value.toDate();
    if (value is DateTime) dt = value;
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  Future<void> _markRead(Map<String, dynamic> item) async {
    if (item['read'] == true) return;
    setState(() => item['read'] = true);
    final docId = item['docId'];
    if (docId is String) {
      try {
        await FirebaseFirestore.instance
            .collection('notifications')
            .doc(docId)
            .update({'read': true});
      } catch (_) {}
    }
  }

  Future<void> _markAllRead() async {
    if (!_items.any((i) => i['read'] != true)) return;
    setState(() {
      for (final item in _items) {
        item['read'] = true;
      }
    });
    final docIds =
        _items.map((i) => i['docId']).whereType<String>().toList();
    for (final id in docIds) {
      try {
        await FirebaseFirestore.instance
            .collection('notifications')
            .doc(id)
            .update({'read': true});
      } catch (_) {}
    }
  }

  ({IconData icon, Color color}) _styleFor(String type) {
    switch (type.toLowerCase()) {
      case 'task':
        return (icon: Icons.assignment_outlined, color: AppColors.primary);
      case 'material':
        return (icon: Icons.inventory_2_outlined, color: AppColors.warning);
      case 'issue':
        return (icon: Icons.warning_amber_rounded, color: AppColors.danger);
      case 'report':
        return (icon: Icons.description_outlined, color: AppColors.primary);
      case 'team':
        return (icon: Icons.person_add_alt_1_outlined, color: AppColors.success);
      default:
        return (icon: Icons.notifications_none, color: AppColors.textSecondary);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasUnread = _items.any((i) => i['read'] != true);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: BuildExAppBar(
        title: 'Notifications',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        actions: [
          IconButton(
            tooltip: 'Mark all as read',
            icon: const Icon(Icons.done_all),
            onPressed: hasUnread ? _markAllRead : null,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(
                  child: Text(
                    'No notifications yet',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    final unread = item['read'] != true;
                    final style = _styleFor((item['type'] ?? 'info').toString());
                    return Material(
                      color: unread ? const Color(0xFFE8F4F4) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _markRead(item),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor:
                                    style.color.withValues(alpha: 0.12),
                                child: Icon(style.icon,
                                    color: style.color, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      (item['title'] ?? '').toString(),
                                      style: TextStyle(
                                        fontWeight: unread
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      (item['body'] ?? '').toString(),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      (item['time'] ?? '').toString(),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (unread)
                                Container(
                                  margin: const EdgeInsets.only(top: 4, left: 8),
                                  width: 9,
                                  height: 9,
                                  decoration: const BoxDecoration(
                                    color: AppColors.danger,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
