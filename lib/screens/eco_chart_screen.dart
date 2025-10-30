import 'package:flutter/material.dart';
import '../widgets/app_header.dart';

class EcoChartScreen extends StatelessWidget {
  const EcoChartScreen({super.key});

  static final List<_EcoChartItem> items = [
    _EcoChartItem(
      icon: Icons.smartphone_outlined,
      name: 'Mobile Phones & Tablets',
      points: '50-80 pts',
      details: 'Points depend on device type and condition.',
    ),
    _EcoChartItem(
      icon: Icons.laptop_outlined,
      name: 'Laptops & Computers',
      points: '80-120 pts',
      details: 'Points depend on device type and condition.',
    ),
    _EcoChartItem(
      icon: Icons.battery_charging_full_outlined,
      name: 'Batteries',
      points: '20-40 pts',
      subtext: '(per battery)',
      details: 'Recycle batteries safely to earn points.',
    ),
    _EcoChartItem(
      icon: Icons.lightbulb_outline,
      name: 'Light Bulbs & CFLs',
      points: '10-20 pts',
      subtext: '(per item)',
      details: 'Handle bulbs with care. Earn points per item.',
    ),
    _EcoChartItem(
      icon: Icons.cable_outlined,
      name: 'Cables & Wires',
      points: '15-25 pts',
      subtext: '(per kg)',
      details: 'Points based on weight of cables/wires.',
    ),
    _EcoChartItem(
      icon: Icons.memory_outlined,
      name: 'PC Components',
      points: '30-70 pts',
      subtext: '(based on type)',
      details: 'Points depend on the type of PC component.',
    ),
    _EcoChartItem(
      icon: Icons.album_outlined,
      name: 'CDs/DVDs',
      points: '5-10 pts',
      subtext: '(per disc)',
      details: 'Recycle old CDs and DVDs for points.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Column(
        children: [
          AppHeader(title: 'EcoChart'),
          // Chart List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              itemCount: items.length,
              separatorBuilder: (context, i) => const SizedBox(height: 16),
              itemBuilder: (context, i) {
                final item = items[i];
                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                  color: Theme.of(context).cardColor,
                  child: ListTile(
                    leading: Icon(item.icon, color: colorScheme.primary, size: 32),
                    title: Text(
                      item.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    trailing: Text(
                      item.points,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EcoChartItem {
  final IconData icon;
  final String name;
  final String points;
  final String? subtext;
  final String details;
  const _EcoChartItem({
    required this.icon,
    required this.name,
    required this.points,
    this.subtext,
    required this.details,
  });
} 