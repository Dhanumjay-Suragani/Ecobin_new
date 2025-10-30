import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  String? _error;
  bool _isChecking = true;
  int _totalScans = 0;
  int _totalUsers = 0;
  int _totalShops = 0;
  int _totalPointsDistributed = 0;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _enforceRole();
    _loadAnalytics();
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
      if (role != 'Admin') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unauthorized access. Admin only.'),
              backgroundColor: Colors.red,
            ),
          );
          Navigator.pushReplacementNamed(context, '/login');
        }
        return;
      }
      
      // Additional security: Check if user came from PIN screen
      // In a production app, you'd use a more secure method like JWT tokens
      // For now, we rely on Firebase Auth and role check
      
      setState(() => _isChecking = false);
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isChecking = false;
      });
    }
  }

  Future<void> _loadAnalytics() async {
    try {
      // Get total scans
      final scansSnapshot = await FirebaseFirestore.instance
          .collection('scans')
          .get();
      int totalPoints = 0;
      scansSnapshot.docs.forEach((doc) {
        totalPoints += (doc.data()['points'] as int? ?? 0);
      });

      // Get total users
      final usersSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .get();
      
      int shopCount = 0;
      usersSnapshot.docs.forEach((doc) {
        final role = doc.data()['role'] ?? doc.data()['userType'];
        if (role == 'Shop') shopCount++;
      });

      if (mounted) {
        setState(() {
          _totalScans = scansSnapshot.size;
          _totalUsers = usersSnapshot.size;
          _totalShops = shopCount;
          _totalPointsDistributed = totalPoints;
        });
      }
    } catch (e) {
      print('Error loading analytics: $e');
    }
  }

  void _signOut() {
    FirebaseAuth.instance.signOut();
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    if (_isChecking) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Verifying admin access...',
                style: TextStyle(color: colorScheme.primary),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Admin Dashboard'),
          backgroundColor: colorScheme.primary,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $_error'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _signOut,
                child: const Text('Sign Out'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF6),
      body: Column(
        children: [
          // Match user header style - outside scroll area
          Container(
            width: double.infinity,
            decoration: BoxDecoration(color: colorScheme.primary),
            padding: const EdgeInsets.only(top: 48, left: 24, right: 24, bottom: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Admin Dashboard',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                InkWell(
                  onTap: _signOut,
                  borderRadius: BorderRadius.circular(24),
                  child: const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Icon(Icons.logout, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          // Scrollable content area
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadAnalytics,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Analytics Cards Grid
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      // Slightly higher aspect to reduce height for a tighter layout
                      childAspectRatio: 1.6,
                      children: [
                        _buildStatCard(
                          icon: Icons.qr_code_scanner,
                          title: 'Total Scans',
                          value: _totalScans.toString(),
                          color: Colors.blue,
                          subtitle: 'System-wide',
                        ),
                        _buildStatCard(
                          icon: Icons.people,
                          title: 'Total Users',
                          value: _totalUsers.toString(),
                          color: Colors.green,
                          subtitle: 'Registered',
                        ),
                        _buildStatCard(
                          icon: Icons.store,
                          title: 'Shops',
                          value: _totalShops.toString(),
                          color: Colors.orange,
                          subtitle: 'Active',
                        ),
                        _buildStatCard(
                          icon: Icons.stars,
                          title: 'Points Distributed',
                          value: _totalPointsDistributed.toString(),
                          color: Colors.purple,
                          subtitle: 'All time',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Recent Activity Section
                    const Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.qr_code_scanner, color: Colors.blue),
                            title: const Text('View All Scans'),
                            subtitle: StreamBuilder<QuerySnapshot>(
                              stream: FirebaseFirestore.instance
                                  .collection('scans')
                                  .orderBy('timestamp', descending: true)
                                  .limit(5)
                                  .snapshots(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) return const Text('Loading...');
                                return Text('${snapshot.data!.size} recent scans');
                              },
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () {
                              // Navigate to full scans list
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('All Scans'),
                                  content: StreamBuilder<QuerySnapshot>(
                                    stream: FirebaseFirestore.instance
                                        .collection('scans')
                                        .orderBy('timestamp', descending: true)
                                        .snapshots(),
                                    builder: (context, snapshot) {
                                      if (!snapshot.hasData) {
                                        return const Center(child: CircularProgressIndicator());
                                      }
                                      return SizedBox(
                                        width: double.maxFinite,
                                        child: ListView.builder(
                                          shrinkWrap: true,
                                          itemCount: snapshot.data!.docs.length,
                                          itemBuilder: (context, index) {
                                            final doc = snapshot.data!.docs[index];
                                            final data = doc.data() as Map<String, dynamic>;
                                            return ListTile(
                                              title: Text(data['userName'] ?? 'Unknown'),
                                              subtitle: Text('Points: ${data['points'] ?? 0}'),
                                              trailing: Text(
                                                (data['timestamp'] as Timestamp?)
                                                        ?.toDate()
                                                        .toString()
                                                        .split('.')[0] ?? '',
                                                style: const TextStyle(fontSize: 12),
                                              ),
                                            );
                                          },
                                        ),
                                      );
                                    },
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Close'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.store, color: Colors.orange),
                            title: const Text('Shop Management'),
                            subtitle: StreamBuilder<QuerySnapshot>(
                              stream: FirebaseFirestore.instance
                                  .collection('users')
                                  .where('role', isEqualTo: 'Shop')
                                  .snapshots(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) return const Text('Loading...');
                                return Text('${snapshot.data!.size} shops registered');
                              },
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Shop Management'),
                                  content: StreamBuilder<QuerySnapshot>(
                                    stream: FirebaseFirestore.instance
                                        .collection('users')
                                        .where('role', isEqualTo: 'Shop')
                                        .snapshots(),
                                    builder: (context, snapshot) {
                                      if (!snapshot.hasData) {
                                        return const Center(child: CircularProgressIndicator());
                                      }
                                      return SizedBox(
                                        width: double.maxFinite,
                                        child: ListView.builder(
                                          shrinkWrap: true,
                                          itemCount: snapshot.data!.docs.length,
                                          itemBuilder: (context, index) {
                                            final doc = snapshot.data!.docs[index];
                                            final data = doc.data() as Map<String, dynamic>;
                                            return ListTile(
                                              title: Text(data['name'] ?? 'Unknown Shop'),
                                              subtitle: Text(data['email'] ?? ''),
                                              trailing: IconButton(
                                                icon: const Icon(Icons.delete, color: Colors.red),
                                                onPressed: () {
                                                  doc.reference.delete();
                                                },
                                              ),
                                            );
                                          },
                                        ),
                                      );
                                    },
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Close'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.people, color: Colors.green),
                            title: const Text('User Management'),
                            subtitle: StreamBuilder<QuerySnapshot>(
                              stream: FirebaseFirestore.instance
                                  .collection('users')
                                  .where('role', isEqualTo: 'User')
                                  .snapshots(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) return const Text('Loading...');
                                return Text('${snapshot.data!.size} users registered');
                              },
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('User Management'),
                                  content: StreamBuilder<QuerySnapshot>(
                                    stream: FirebaseFirestore.instance
                                        .collection('users')
                                        .where('role', isEqualTo: 'User')
                                        .snapshots(),
                                    builder: (context, snapshot) {
                                      if (!snapshot.hasData) {
                                        return const Center(child: CircularProgressIndicator());
                                      }
                                      return SizedBox(
                                        width: double.maxFinite,
                                        height: 300,
                                        child: ListView.builder(
                                          itemCount: snapshot.data!.docs.length,
                                          itemBuilder: (context, index) {
                                            final doc = snapshot.data!.docs[index];
                                            final data = doc.data() as Map<String, dynamic>;
                                            return ListTile(
                                              title: Text(data['name'] ?? 'Unknown User'),
                                              subtitle: Text(
                                                  'Points: ${data['totalPoints'] ?? data['points'] ?? 0}'),
                                              trailing: IconButton(
                                                icon: const Icon(Icons.delete, color: Colors.red),
                                                onPressed: () {
                                                  doc.reference.delete();
                                                },
                                              ),
                                            );
                                          },
                                        ),
                                      );
                                    },
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Close'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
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
              child: Center(child: Icon(Icons.dashboard, size: 26)),
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.only(top: 12),
              child: Center(child: Icon(Icons.analytics, size: 26)),
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.only(top: 12),
              child: Center(child: Icon(Icons.manage_accounts, size: 26)),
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
              // Already on admin dashboard
              break;
            case 1:
              // Analytics - could navigate to detailed analytics screen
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
        borderRadius: BorderRadius.circular(14),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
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
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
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
