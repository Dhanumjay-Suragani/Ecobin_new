import 'package:flutter/material.dart';
import '../../widgets/app_header.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Not logged in')),
      );
    }
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
      builder: (context, userSnapshot) {
        if (!userSnapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final data = userSnapshot.data?.data() as Map<String, dynamic>?;
        final enabled = data == null || !data.containsKey('notificationsEnabled') ? true : data['notificationsEnabled'] == true;
        if (!enabled) {
          return Scaffold(
            backgroundColor: const Color(0xFFF6FAF6),
            body: Column(
              children: [
                const AppHeader(title: 'Notifications'),
                const Expanded(
                  child: Center(
                    child: Text('Notifications are turned off.', style: TextStyle(fontSize: 16, color: Colors.grey)),
                  ),
                ),
              ],
            ),
          );
        }
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .collection('notifications')
              .orderBy('timestamp', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }
            final notifications = snapshot.data!.docs;
            return Scaffold(
              backgroundColor: const Color(0xFFF6FAF6),
              body: Column(
                children: [
                  const AppHeader(title: 'Notifications'),
                  Expanded(
                    child: notifications.isEmpty
                        ? const Center(
                            child: Text(
                              'No notifications yet.',
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(20),
                            itemCount: notifications.length,
                            separatorBuilder: (context, i) => const SizedBox(height: 12),
                            itemBuilder: (context, i) {
                              final n = notifications[i].data() as Map<String, dynamic>;
                              final icon = n['type'] == 'scan'
                                  ? Icons.notifications_active
                                  : Icons.campaign;
                              final title = n['title'] ?? '';
                              final subtitle = n['type'] == 'scan'
                                  ? 'Type: \\${n['itemType']}  |  Points: \\${n['points'] ?? 0}'
                                  : (n['subtitle'] ?? '');
                              final timestamp = n['timestamp'] != null && n['timestamp'] is Timestamp
                                  ? (n['timestamp'] as Timestamp).toDate()
                                  : null;
                              final time = timestamp != null
                                  ? TimeOfDay.fromDateTime(timestamp).format(context)
                                  : '';
                              return Card(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                elevation: 2,
                                child: ListTile(
                                  leading: Icon(icon, color: const Color(0xFF4CAF50), size: 32),
                                  title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (subtitle.isNotEmpty) Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                      if (time.isNotEmpty) Text(time, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
} 