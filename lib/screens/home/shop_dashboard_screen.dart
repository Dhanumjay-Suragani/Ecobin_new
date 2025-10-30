import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ShopDashboardScreen extends StatefulWidget {
  const ShopDashboardScreen({super.key});

  @override
  State<ShopDashboardScreen> createState() => _ShopDashboardScreenState();
}

class _ShopDashboardScreenState extends State<ShopDashboardScreen> {
  String? _error;
  bool _isChecking = true;
  int _totalOffers = 0;
  int _totalRedemptions = 0;
  int _totalDiscountPaid = 0;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _enforceRole();
    _loadStats();
  }

  Future<void> _enforceRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) Navigator.pushReplacementNamed(context, '/login');
      return;
    }
    try {
      final snap = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final role = snap.data()?['role'] ?? snap.data()?['userType'];
      if (role != 'Shop') {
        if (mounted) Navigator.pushReplacementNamed(context, '/login');
        return;
      }
      setState(() => _isChecking = false);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  Future<void> _loadStats() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      // Offers count
      final offersSnap = await FirebaseFirestore.instance
          .collection('shops')
          .doc(uid)
          .collection('offers')
          .get();

      // Redemptions and discount paid (assumes collection exists)
      final redemptionsSnap = await FirebaseFirestore.instance
          .collection('redemptions')
          .where('shopId', isEqualTo: uid)
          .get();

      int discountPaid = 0;
      for (final d in redemptionsSnap.docs) {
        discountPaid += (d.data()['amount'] as int? ?? 0);
      }

      if (mounted) {
        setState(() {
          _totalOffers = offersSnap.size;
          _totalRedemptions = redemptionsSnap.size;
          _totalDiscountPaid = discountPaid;
        });
      }
    } catch (e) {
      // silent fail, stats remain 0
    }
  }

  void _openCreateOfferDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final amountCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Discount'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Discount Amount'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final uid = FirebaseAuth.instance.currentUser?.uid;
              if (uid == null) return;
              await FirebaseFirestore.instance
                  .collection('shops')
                  .doc(uid)
                  .collection('offers')
                  .add({
                'title': titleCtrl.text.trim(),
                'description': descCtrl.text.trim(),
                'amount': int.tryParse(amountCtrl.text.trim()) ?? 0,
                'createdAt': FieldValue.serverTimestamp(),
              });
              if (mounted) Navigator.pop(context);
              _loadStats();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (_isChecking) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Preparing shop dashboard...'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop Dashboard'),
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _openCreateOfferDialog,
            tooltip: 'Create Discount',
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF6FAF6),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.store, color: Colors.orange, size: 32),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Discounts & Redemptions',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
                        Text('Grow your customer rewards',
                            style: TextStyle(fontSize: 14, color: Colors.grey)),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: 24),

              // Stats grid (consistent dimensions with admin)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
                children: [
                  _buildStatCard(
                    icon: Icons.local_offer,
                    title: 'Offers',
                    value: _totalOffers.toString(),
                    color: Colors.blue,
                    subtitle: 'Active',
                  ),
                  _buildStatCard(
                    icon: Icons.people,
                    title: 'Redemptions',
                    value: _totalRedemptions.toString(),
                    color: Colors.green,
                    subtitle: 'All time',
                  ),
                  _buildStatCard(
                    icon: Icons.payments,
                    title: 'Paid (₹)',
                    value: _totalDiscountPaid.toString(),
                    color: Colors.purple,
                    subtitle: 'All time',
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Recent offers list
              const Text(
                'Your Offers',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 12),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('shops')
                      .doc(FirebaseAuth.instance.currentUser!.uid)
                      .collection('offers')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final docs = snapshot.data!.docs;
                    if (docs.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Center(child: Text('No offers yet. Create one using + button.')),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.all(8),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: docs.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final data = docs[index].data() as Map<String, dynamic>;
                        return ListTile(
                          leading: const Icon(Icons.local_offer, color: Colors.blue),
                          title: Text(data['title'] ?? 'Untitled'),
                          subtitle: Text(data['description'] ?? ''),
                          trailing: Text('₹${data['amount'] ?? 0}'),
                          onLongPress: () => docs[index].reference.delete(),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF4CAF50),
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.only(top: 12),
              child: Center(child: Icon(Icons.store, size: 26)),
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.only(top: 12),
              child: Center(child: Icon(Icons.local_offer, size: 26)),
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.only(top: 12),
              child: Center(child: Icon(Icons.account_circle, size: 26)),
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.only(top: 18),
              child: Center(child: Icon(Icons.settings, size: 26)),
            ),
            label: '',
          ),
        ],
        onTap: (index) {
          setState(() => _selectedIndex = index);
          switch (index) {
            case 0:
              // Already on shop dashboard
              break;
            case 1:
              // Offers - already showing on dashboard, could navigate to detailed view
              break;
            case 2:
              // Account - navigate to account screen
              Navigator.pushNamed(context, '/account');
              setState(() => _selectedIndex = 0); // Reset to dashboard
              break;
            case 3:
              Navigator.pushNamed(context, '/settings');
              setState(() => _selectedIndex = 0); // Reset to dashboard
              break;
          }
        },
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required String subtitle,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.1),
              color.withOpacity(0.05),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


