import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user's points
  Future<int> getUserPoints() async {
    final user = _auth.currentUser;
    if (user == null) return 0;

    final doc = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();

    return doc.data()?['points'] ?? 0;
  }

  // Add points to user
  Future<void> addPoints(int points) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final userRef = _firestore.collection('users').doc(user.uid);
    final leaderboardRef = _firestore.collection('leaderboard').doc(user.uid);

    // Update user document with both points and totalPoints
    await userRef.set({
      'points': FieldValue.increment(points),
      'totalPoints': FieldValue.increment(points),
      'email': user.email,
      'name': user.displayName ?? 'Anonymous',
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Update leaderboard document
    await leaderboardRef.set({
      'points': FieldValue.increment(points),
      'totalPoints': FieldValue.increment(points),
      'email': user.email,
      'name': user.displayName ?? 'Anonymous',
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Get user's total points
  Future<int> getUserTotalPoints() async {
    final user = _auth.currentUser;
    if (user == null) return 0;

    final doc = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();

    return doc.data()?['totalPoints'] ?? 0;
  }

  // Get leaderboard stream
  Stream<QuerySnapshot> getLeaderboardStream() {
    return _firestore
        .collection('leaderboard')
        .orderBy('points', descending: true)
        .limit(10)
        .snapshots();
  }
} 