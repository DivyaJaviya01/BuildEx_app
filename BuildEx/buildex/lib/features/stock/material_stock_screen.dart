import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../resources/theme/app_colors.dart';
import '../../resources/widgets/app_bar.dart';
import '../../resources/widgets/info_card.dart';
import '../../resources/widgets/primary_button.dart';
import 'record_delivery_screen.dart';
import 'widgets/stock_card.dart';

// Owner: Divya. Figma: Material Stock Panel.png.
class MaterialStockScreen extends StatefulWidget {
  static const route = '/stock';
  const MaterialStockScreen({super.key});

  @override
  State<MaterialStockScreen> createState() => _MaterialStockScreenState();
}

class _MaterialStockScreenState extends State<MaterialStockScreen> {
  final String _projectId = 'p1';
  final List<Map<String, dynamic>> _stocks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStock();
  }

  Future<void> _loadStock() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('material_stock')
          .where('project_id', isEqualTo: _projectId)
          .get();
      if (!mounted) return;
      final stocks = <Map<String, dynamic>>[];
      for (final d in snap.docs) {
        final data = d.data();
        final remaining = ((data['remaining_quantity'] ?? 0.0) as num).toDouble();
        stocks.add({
          'stock_id': (data['stock_id'] ?? d.id).toString(),
          'material_name': (data['material_name'] ?? '').toString(),
          'remaining_quantity': remaining,
          'unit': (data['unit'] ?? 'Bags').toString(),
        });
      }
      if (!mounted) return;
      setState(() {
        _stocks
          ..clear()
          ..addAll(stocks);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Material stock load failed: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BuildExAppBar(
        title: 'Material Stock Panel',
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
                      Icon(Icons.inventory_2_outlined, size: 32, color: AppColors.primary),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${_stocks.length} Materials Tracked', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          Text('Active Site Inventory',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        ],
                      ),
                    ],
                  ),
                ),
                if (_stocks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('No stock records found.'),
                  )
                else
                  ..._stocks.map((s) {
                    final material = (s['material_name'] as String).toString();
                    final remaining = ((s['remaining_quantity'] ?? 0.0) as num).toDouble();
                    final unit = (s['unit'] as String?) ?? 'Bags';
                    final low = remaining < 100;
                    return StockCard(
                      name: material,
                      qty: '${remaining.toStringAsFixed(0)} / ${(remaining * 2).toStringAsFixed(0)} $unit remaining',
                      threshold: 'Threshold: 100',
                      badge: low ? 'LOW STOCK' : 'ON TRACK',
                      badgeColor: low ? AppColors.danger : const Color(0xFF388E3C),
                      level: remaining > 0 ? (remaining / 100).clamp(0.0, 1.0) : 0.0,
                      barColor: low ? AppColors.danger : AppColors.primary,
                    );
                  }),
              ],
            ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: PrimaryButton(
          label: '+  Record Stock Delivery',
          onPressed: () => Navigator.pushNamed(context, RecordDeliveryScreen.route),
        ),
      ),
    );
  }
}
