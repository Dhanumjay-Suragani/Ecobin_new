import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../main.dart';
import 'notifications_screen.dart';
import 'privacy_screen.dart';
import 'help_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.themeMode == ThemeMode.dark;
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Column(
        children: [
          // Green header like Dashboard
          Container(
            width: double.infinity,
            color: colorScheme.primary,
            padding: const EdgeInsets.only(top: 48, left: 8, right: 24, bottom: 24),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 8),
                Text(
                  'Settings',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // Settings body
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                // Theme toggle
                ListTile(
                  leading: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: colorScheme.primary),
                  title: const Text('Dark Mode'),
                  trailing: Switch(
                    value: isDark,
                    onChanged: (value) {
                      themeProvider.toggleTheme(value);
                    },
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  tileColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: Icon(Icons.person, color: colorScheme.primary),
                  title: const Text('Account'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                  onTap: () {
                    Navigator.pushNamed(context, '/account');
                  },
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  tileColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: Icon(Icons.notifications, color: colorScheme.primary),
                  title: const Text('Notifications'),
                  trailing: StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser?.uid).snapshots(),
                    builder: (context, snapshot) {
                      final data = snapshot.data?.data() as Map<String, dynamic>?;
                      final enabled = data == null || !data.containsKey('notificationsEnabled') ? true : data['notificationsEnabled'] == true;
                      return Switch(
                        value: enabled,
                        onChanged: (value) async {
                          final uid = FirebaseAuth.instance.currentUser?.uid;
                          if (uid != null) {
                            await FirebaseFirestore.instance.collection('users').doc(uid).set({
                              'notificationsEnabled': value,
                            }, SetOptions(merge: true));
                          }
                        },
                      );
                    },
                  ),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
                  },
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  tileColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: Icon(Icons.lock, color: colorScheme.primary),
                  title: const Text('Privacy'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyScreen()));
                  },
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  tileColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: Icon(Icons.help_outline, color: colorScheme.primary),
                  title: const Text('Help & Support'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpScreen()));
                  },
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  tileColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                ),
                const SizedBox(height: 24),
                ListTile(
                  leading: Icon(Icons.logout, color: Colors.red[400]),
                  title: const Text('Logout', style: TextStyle(color: Colors.red)),
                  onTap: () async {
                    await FirebaseAuth.instance.signOut();
                    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                  },
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  tileColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
} 