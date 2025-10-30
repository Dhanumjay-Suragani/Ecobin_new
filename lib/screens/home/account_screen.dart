import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF6),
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
                const Text(
                  'Account',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // Account body
          Expanded(
            child: user == null
                ? const Center(child: Text('Not logged in'))
                : StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(child: Text('Error: \\${snapshot.error}'));
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final data = snapshot.data!.data() as Map<String, dynamic>?;
                      final displayName = data?['firstName'] != null && data?['lastName'] != null
                          ? "${data?['firstName']} ${data?['lastName']}"
                          : user.displayName ?? 'Anonymous';
                      final email = data?['email'] ?? user.email ?? '';
                      final phone = data?['phone'] ?? 'Not set';
                      return Center(
                        child: Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          elevation: 4,
                          margin: const EdgeInsets.all(24),
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Center(
                                  child: CircleAvatar(
                                    radius: 40,
                                    backgroundColor: colorScheme.primary.withOpacity(0.1),
                                    child: user.photoURL != null
                                        ? ClipOval(
                                            child: Image.network(
                                              user.photoURL!,
                                              width: 72,
                                              height: 72,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        : Icon(Icons.person, size: 48, color: colorScheme.primary),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Center(
                                  child: Text(
                                    displayName,
                                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 24),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  email,
                                  style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey[700], fontWeight: FontWeight.w500),
                                  textAlign: TextAlign.left,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  phone,
                                  style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey[700], fontWeight: FontWeight.w500),
                                  textAlign: TextAlign.left,
                                ),
                                const SizedBox(height: 24),
                                Center(
                                  child: ElevatedButton.icon(
                                    icon: const Icon(Icons.edit),
                                    label: const Text('Edit Account'),
                                    onPressed: () {
                                      Navigator.pushNamed(context, '/edit-account');
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: colorScheme.primary,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Center(
                                  child: OutlinedButton.icon(
                                    icon: const Icon(Icons.delete_forever, color: Colors.red),
                                    label: const Text('Delete Account', style: TextStyle(color: Colors.red)),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: Colors.red),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () async {
                                      final providerId = user.providerData.isNotEmpty ? user.providerData[0].providerId : null;
                                      if (providerId == 'password') {
                                        // Password user: show password dialog
                                        final passwordController = TextEditingController();
                                        final confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: const Text('Delete Account'),
                                            content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Text('Enter your password to confirm account deletion. This cannot be undone.'),
                                                const SizedBox(height: 16),
                                                TextField(
                                                  controller: passwordController,
                                                  obscureText: true,
                                                  decoration: const InputDecoration(
                                                    labelText: 'Password',
                                                    border: OutlineInputBorder(),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(context, false),
                                                child: const Text('Cancel'),
                                              ),
                                              TextButton(
                                                onPressed: () => Navigator.pop(context, true),
                                                child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirm == true) {
                                          try {
                                            final password = passwordController.text.trim();
                                            if (password.isEmpty) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('Password is required.')),
                                              );
                                              return;
                                            }
                                            // Re-authenticate user
                                            final cred = EmailAuthProvider.credential(
                                              email: user.email!,
                                              password: password,
                                            );
                                            await user.reauthenticateWithCredential(cred);
                                            // Delete user document from Firestore
                                            await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
                                            // Delete user from Firebase Auth
                                            await user.delete();
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('Account deleted successfully.')),
                                              );
                                              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                                            }
                                          } catch (e) {
                                            String errorMsg = 'Error deleting account: $e';
                                            if (e is FirebaseAuthException && e.code == 'wrong-password') {
                                              errorMsg = 'Incorrect password. Please try again.';
                                            }
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(content: Text(errorMsg)),
                                              );
                                            }
                                          }
                                        }
                                      } else if (providerId == 'google.com') {
                                        // Google user: show Google re-auth dialog
                                        final confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: const Text('Delete Account'),
                                            content: const Text('Please re-authenticate with Google to confirm account deletion. This cannot be undone.'),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(context, false),
                                                child: const Text('Cancel'),
                                              ),
                                              TextButton(
                                                onPressed: () => Navigator.pop(context, true),
                                                child: const Text('Continue with Google', style: TextStyle(color: Colors.red)),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirm == true) {
                                          try {
                                            final googleUser = await GoogleSignIn().signIn();
                                            if (googleUser == null) throw Exception('Google sign-in aborted');
                                            final googleAuth = await googleUser.authentication;
                                            final credential = GoogleAuthProvider.credential(
                                              accessToken: googleAuth.accessToken,
                                              idToken: googleAuth.idToken,
                                            );
                                            await user.reauthenticateWithCredential(credential);
                                            // Delete user document from Firestore
                                            await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
                                            // Delete user from Firebase Auth
                                            await user.delete();
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('Account deleted successfully.')),
                                              );
                                              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                                            }
                                          } catch (e) {
                                            String errorMsg = 'Error deleting account: $e';
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(content: Text(errorMsg)),
                                              );
                                            }
                                          }
                                        }
                                      } else {
                                        // Other providers: fallback
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Unsupported sign-in method for account deletion.')),
                                        );
                                      }
                                    },
                                  ),
                                ),
                              ],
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