import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'user_service.dart';

class ScanService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserService _userService = UserService();

  // Points for different item types
  static const Map<String, int> itemPoints = {
    'plastic': 5,
    'paper': 3,
    'glass': 4,
    'metal': 6,
    'organic': 2,
  };

  // Process scanned item
  Future<void> processScannedItem(String itemId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      // Get item details from Firestore
      final itemDoc = await _firestore.collection('items').doc(itemId).get();
      if (!itemDoc.exists) {
        throw Exception('Item not found');
      }

      final itemData = itemDoc.data()!;
      final itemType = itemData['type'] as String;
      final points = itemPoints[itemType] ?? 1;

      // Record the scan
      await _firestore.collection('scans').add({
        'userId': user.uid,
        'itemId': itemId,
        'itemType': itemType,
        'points': points,
        'timestamp': FieldValue.serverTimestamp(),
      });

      // Add points to user
      await _userService.addPoints(points);

    } catch (e) {
      throw Exception('Failed to process item: $e');
    }
  }

  // Get user's scan history
  Stream<QuerySnapshot> getUserScanHistory() {
    final user = _auth.currentUser;
    if (user == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('scans')
        .where('userId', isEqualTo: user.uid)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
} 