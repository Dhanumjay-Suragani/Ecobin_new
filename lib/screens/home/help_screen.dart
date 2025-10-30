import 'package:flutter/material.dart';
import '../../widgets/app_header.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF6),
      body: Column(
        children: [
          const AppHeader(title: 'Help & Support'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text(
                  'Frequently Asked Questions',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const ListTile(
                  leading: Icon(Icons.qr_code, color: Color(0xFF4CAF50)),
                  title: Text('How do I scan an item?'),
                  subtitle: Text('Tap the scan button and point your camera at the barcode or QR code on your item.'),
                ),
                const ListTile(
                  leading: Icon(Icons.card_giftcard, color: Color(0xFF4CAF50)),
                  title: Text('How do I redeem rewards?'),
                  subtitle: Text('Go to the Rewards section and tap Redeem to use your points.'),
                ),
                const ListTile(
                  leading: Icon(Icons.lock, color: Color(0xFF4CAF50)),
                  title: Text('Is my data safe?'),
                  subtitle: Text('Yes, your data is encrypted and never shared with third parties.'),
                ),
                const ListTile(
                  leading: Icon(Icons.email, color: Color(0xFF4CAF50)),
                  title: Text('Need more help?'),
                  subtitle: Text('Contact us at support@ecobin.com'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
} 