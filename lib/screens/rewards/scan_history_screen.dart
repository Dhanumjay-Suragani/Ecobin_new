import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class ScanHistoryScreen extends StatelessWidget {
  const ScanHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF6),
      body: Column(
        children: [
          // Green header
          Container(
            width: double.infinity,
            color: colorScheme.primary,
            padding: const EdgeInsets.only(top: 48, left: 8, right: 24, bottom: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Scan History',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 32),
              ],
            ),
          ),
          // History List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('scans')
                  .where('userId', isEqualTo: user?.uid)
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final scans = snapshot.data!.docs;
                if (scans.isEmpty) {
                  return const Center(child: Text('No scan history found.'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: scans.length,
                  separatorBuilder: (context, i) => const Divider(height: 1, thickness: 0, color: Colors.transparent),
                  itemBuilder: (context, i) {
                    final scan = scans[i].data() as Map<String, dynamic>;
                    final name = scan['itemName'] ?? scan['item'] ?? scan['itemType'] ?? 'Item';
                    final points = scan['points'] ?? 0;
                    final timestamp = scan['timestamp'] != null
                        ? (scan['timestamp'] as Timestamp).toDate()
                        : null;
                    final color = _getColorForReward(name);
                    // Date formatting logic
                    String dateString = '';
                    if (timestamp != null) {
                      final now = DateTime.now();
                      if (now.year == timestamp.year &&
                          now.month == timestamp.month &&
                          now.day == timestamp.day) {
                        dateString = DateFormat('hh:mm a').format(timestamp);
                      } else {
                        dateString = DateFormat("d MMM ''yy").format(timestamp);
                      }
                    }
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: color,
                            radius: 16,
                            child: Text(
                              name.isNotEmpty ? name[0].toUpperCase() : '',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                                ),
                                Text(
                                  dateString,
                                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '$points pts',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF444444)),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

Color _getColorForReward(String name) {
  if (name.toLowerCase().contains('laptop')) return Colors.orange;
  if (name.toLowerCase().contains('mobile')) return Colors.indigo;
  if (name.toLowerCase().contains('battery')) return Colors.green;
  if (name.toLowerCase().contains('bulb')) return Colors.amber;
  if (name.toLowerCase().contains('cable')) return Colors.teal;
  if (name.toLowerCase().contains('pc')) return Colors.blueGrey;
  if (name.toLowerCase().contains('cd')) return Colors.purple;
  return Colors.blueGrey;
} 