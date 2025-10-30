import 'package:flutter/material.dart';
import '../../widgets/app_header.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF6),
      body: Column(
        children: [
          const AppHeader(title: 'Privacy'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text(
                  'Your Privacy Matters',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'We are committed to protecting your data and privacy. Here is how we handle your information:',
                  style: TextStyle(fontSize: 15, color: Colors.black87),
                ),
                const SizedBox(height: 24),
                const ListTile(
                  leading: Icon(Icons.lock, color: Color(0xFF4CAF50)),
                  title: Text('Your data is encrypted and stored securely.'),
                ),
                const ListTile(
                  leading: Icon(Icons.privacy_tip, color: Color(0xFF4CAF50)),
                  title: Text('We never share your personal information with third parties.'),
                ),
                const ListTile(
                  leading: Icon(Icons.delete_forever, color: Color(0xFF4CAF50)),
                  title: Text('You can delete your account and data at any time.'),
                ),
                const ListTile(
                  leading: Icon(Icons.email, color: Color(0xFF4CAF50)),
                  title: Text('Contact us at support@ecobin.com for privacy questions.'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
} 