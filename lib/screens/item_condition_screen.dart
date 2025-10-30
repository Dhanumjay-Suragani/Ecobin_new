import 'package:flutter/material.dart';
import 'photo_upload_screen.dart';
import 'scan_item_screen.dart';
import '../widgets/app_header.dart';

class ItemConditionScreen extends StatefulWidget {
  final String itemType;
  const ItemConditionScreen({super.key, required this.itemType});

  @override
  State<ItemConditionScreen> createState() => _ItemConditionScreenState();
}

class _ItemConditionScreenState extends State<ItemConditionScreen> {
  String condition = 'Good';
  bool isWorking = true;
  bool allPartsIncluded = true;
  final List<String> materials = ['Plastic', 'Metal', 'Other'];
  final Set<String> selectedMaterials = {'Plastic'};

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Column(
        children: [
          AppHeader(title: 'Condition & Material'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // CONDITION Section
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'CONDITION',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Condition radio buttons
                  ...['Good', 'Fair', 'Poor'].map((c) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Radio<String>(
                              value: c,
                              groupValue: condition,
                              activeColor: const Color(0xFF4CAF50),
                              onChanged: (val) => setState(() => condition = val!),
                            ),
                            Text(
                              c,
                              style: const TextStyle(fontSize: 16, color: Colors.black),
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: 6),
                  // Extra essential questions
                  Row(
                    children: [
                      Switch(
                        value: isWorking,
                        activeColor: const Color(0xFF4CAF50),
                        onChanged: (val) => setState(() => isWorking = val),
                      ),
                      const SizedBox(width: 8),
                      const Text('Is the item working?', style: TextStyle(fontSize: 15)),
                    ],
                  ),
                  Row(
                    children: [
                      Switch(
                        value: allPartsIncluded,
                        activeColor: const Color(0xFF4CAF50),
                        onChanged: (val) => setState(() => allPartsIncluded = val),
                      ),
                      const SizedBox(width: 8),
                      const Text('Are all parts included?', style: TextStyle(fontSize: 15)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // MATERIAL Section
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'MATERIAL',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Material checkboxes
                  ...materials.map((m) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Checkbox(
                              value: selectedMaterials.contains(m),
                              activeColor: const Color(0xFF4CAF50),
                              onChanged: (val) {
                                setState(() {
                                  if (val == true) {
                                    selectedMaterials.add(m);
                                  } else {
                                    selectedMaterials.remove(m);
                                  }
                                });
                              },
                            ),
                            Text(
                              m,
                              style: const TextStyle(fontSize: 16, color: Colors.black),
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: 32), // Space for button
                ],
              ),
            ),
          ),
          // Next button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                onPressed: () async {
                  // Navigate to photo upload screen before scanning
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PhotoUploadScreen(
                        itemType: widget.itemType,
                        condition: condition,
                        isWorking: isWorking,
                        allPartsIncluded: allPartsIncluded,
                        materials: selectedMaterials.toList(),
                        onPhotosSelected: (imageUrls) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ScanItemScreen(
                                itemType: widget.itemType,
                                condition: condition,
                                isWorking: isWorking,
                                allPartsIncluded: allPartsIncluded,
                                materials: selectedMaterials.toList(),
                                imageUrls: imageUrls,
                              ),
                            ),
                          );
                        },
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