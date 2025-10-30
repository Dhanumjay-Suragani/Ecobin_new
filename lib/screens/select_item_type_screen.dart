import 'package:flutter/material.dart';
import 'item_condition_screen.dart';
import '../widgets/app_header.dart';

class SelectItemTypeScreen extends StatefulWidget {
  const SelectItemTypeScreen({super.key});

  @override
  State<SelectItemTypeScreen> createState() => _SelectItemTypeScreenState();
}

class _SelectItemTypeScreenState extends State<SelectItemTypeScreen> {
  final List<_ItemType> itemTypes = [
    _ItemType('Mobile Phone', Icons.smartphone_outlined),
    _ItemType('Laptop', Icons.laptop_outlined),
    _ItemType('Monitor', Icons.desktop_windows_outlined),
    _ItemType('Printer', Icons.print_outlined),
    _ItemType('Cables/Wires', Icons.cable_outlined),
    _ItemType('Batteries', Icons.battery_charging_full_outlined),
    _ItemType('TV', Icons.tv_outlined),
    _ItemType('Others', Icons.miscellaneous_services_outlined),
  ];

  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Column(
        children: [
          AppHeader(title: 'Select Item Type'),
          const SizedBox(height: 16),
          // Large selected icon
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF6FAF6),
              borderRadius: BorderRadius.circular(18),
            ),
            padding: const EdgeInsets.all(18),
            child: Icon(
              itemTypes[selectedIndex].icon,
              size: 48,
              color: const Color(0xFF4CAF50),
            ),
          ),
          const SizedBox(height: 16),
          // Grid of item types
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.3,
              ),
              itemCount: itemTypes.length,
              itemBuilder: (context, i) {
                final selected = i == selectedIndex;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedIndex = i;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: selected ? Colors.white : const Color(0xFFF6FAF6),
                      border: Border.all(
                        color: selected ? const Color(0xFF4CAF50) : Colors.transparent,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    child: Row(
                      children: [
                        Icon(
                          itemTypes[i].icon,
                          color: const Color(0xFF4CAF50),
                          size: 28,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            itemTypes[i].name,
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Next button
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ItemConditionScreen(
                        itemType: itemTypes[selectedIndex].name,
                      ),
                    ),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Text('Next'),
                    SizedBox(width: 12),
                    Icon(Icons.arrow_forward, size: 26),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemType {
  final String name;
  final IconData icon;
  const _ItemType(this.name, this.icon);
} 