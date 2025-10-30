import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math';
import 'package:permission_handler/permission_handler.dart';
import '../widgets/app_header.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScanItemScreen extends StatefulWidget {
  final String? itemType;
  final String? condition;
  final bool? isWorking;
  final bool? allPartsIncluded;
  final List<String>? materials;
  final List<String>? imageUrls;
  
  const ScanItemScreen({
    super.key,
    this.itemType,
    this.condition,
    this.isWorking,
    this.allPartsIncluded,
    this.materials,
    this.imageUrls,
  });

  @override
  State<ScanItemScreen> createState() => _ScanItemScreenState();
}

class _ScanItemScreenState extends State<ScanItemScreen> with SingleTickerProviderStateMixin {
  bool _scanning = false;
  bool _isProcessing = false;
  String? _scanResult;
  final _random = Random();
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _audioPlayer = AudioPlayer();
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  bool _cameraGranted = false;
  bool _loadingPermission = true;
  String? _permissionError;

  @override
  void initState() {
    super.initState();
    _checkCameraPermission();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _checkCameraPermission() async {
    setState(() {
      _loadingPermission = true;
      _permissionError = null;
    });
    try {
      final status = await Permission.camera.request();
      if (status.isGranted) {
        setState(() {
          _cameraGranted = true;
          _loadingPermission = false;
        });
      } else if (status.isPermanentlyDenied) {
        setState(() {
          _permissionError = 'Camera permission permanently denied. Please enable it in settings.';
          _loadingPermission = false;
        });
      } else {
        setState(() {
          _permissionError = 'Camera permission denied.';
          _loadingPermission = false;
        });
      }
    } catch (e) {
      setState(() {
        _permissionError = 'Error requesting camera permission: $e';
        _loadingPermission = false;
      });
    }
  }

  // Generate random points between 10 and 150
  int _generatePoints() {
    return _random.nextInt(141) + 10; // Random number between 10 and 150
  }

  Future<void> _playSound(String soundType) async {
    try {
      final soundFile = soundType == 'success' ? 'success.mp3' : 'error.mp3';
      await _audioPlayer.play(AssetSource('sounds/$soundFile'));
    } catch (e) {
      // Silently ignore sound errors, do not show error SnackBar
      print('Could not play sound: $e');
    }
  }

  String _formatTimestamp(Timestamp timestamp) {
    final date = timestamp.toDate();
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'just now';
    }
  }

  Future<bool> _isItemAlreadyScanned(String scannedValue) async {
    try {
      print('Current user: \\${_auth.currentUser}');
      final doc = await _firestore.collection('scans').doc(scannedValue).get();
      if (doc.exists) {
        final data = doc.data()!;
        final scannedBy = data['userName'] as String? ?? 'Another user';
        final scannedById = data['userId'] as String? ?? '';
        final timestamp = data['timestamp'] as Timestamp?;
        final timeAgo = timestamp != null ? _formatTimestamp(timestamp) : 'previously';
        final currentUser = _auth.currentUser;

        String message;
        if (currentUser != null && scannedById == currentUser.uid) {
          message = 'You have already scanned this item $timeAgo!';
        } else {
          message = 'This item was already scanned by $scannedBy $timeAgo!';
        }

        setState(() {
          _scanResult = message;
        });
        await _playSound('error');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 2),
            ),
          );
        }
        return true;
      }
      return false;
    } catch (e) {
      print('Error checking scan status: $e');
      setState(() {
        _scanResult = 'Error: $e';
      });
      await _playSound('error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
      return true;
    }
  }

  void _startScan() async {
    if (!_isProcessing) {
      // Check for 3-minute cooldown
      final prefs = await SharedPreferences.getInstance();
      final lastScanMillis = prefs.getInt('lastScanTimeMillis') ?? 0;
      final nowMillis = DateTime.now().millisecondsSinceEpoch;
      const cooldownMillis = 3 * 60 * 1000; // 3 minutes
      if (nowMillis - lastScanMillis < cooldownMillis) {
        final remaining = cooldownMillis - (nowMillis - lastScanMillis);
        final minutes = (remaining ~/ 60000);
        final seconds = ((remaining % 60000) ~/ 1000);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Please wait ${minutes > 0 ? '$minutes min ' : ''}$seconds sec before scanning again.'),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 3),
            ),
          );
        }
        return;
      }
      setState(() {
        _scanning = true;
        _scanResult = null;
      });
    }
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    _isProcessing = true;
    try {
      final barcodes = capture.barcodes;
      if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
        final scannedValue = barcodes.first.rawValue;
        final sanitizedValue = scannedValue!.replaceAll('/', '_');
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          setState(() {
            _scanResult = 'You must be logged in to scan items.';
            _scanning = false;
          });
          await _playSound('error');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('You must be logged in to scan items.'),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 2),
              ),
            );
          }
          _isProcessing = false;
          return;
        }
        // 1. Check if item is already scanned by anyone
        final alreadyScanned = await _isItemAlreadyScanned(sanitizedValue);
        if (alreadyScanned) {
          // Error message is handled in _isItemAlreadyScanned
          setState(() {
            _scanning = false;
          });
          return;
        }

        // 2. If not, proceed to award points and write to Firestore with comprehensive details
        final points = _generatePoints();
        
        // Get comprehensive user data
        final userDoc = await _firestore.collection('users').doc(user.uid).get();
        final userData = userDoc.data() ?? {};
        
        await _firestore.collection('scans').doc(sanitizedValue).set({
          // User Details
          'userId': user.uid,
          'userEmail': user.email,
          'userName': user.displayName ?? userData['name'] ?? 'Unknown User',
          'userType': userData['userType'] ?? 'User',
          'userPhotoURL': user.photoURL ?? userData['photoURL'],
          
          // QR/Item Details
          'scannedValue': scannedValue, // Original QR value
          'sanitizedValue': sanitizedValue,
          'itemId': sanitizedValue,
          'qrCode': scannedValue,
          'barcodeType': barcodes.first.type?.name ?? 'unknown',
          
          // Item Type
          'itemType': widget.itemType ?? 'Unknown',
          
          // Item Condition Details
          'condition': widget.condition ?? 'Unknown',
          'isWorking': widget.isWorking ?? false,
          'allPartsIncluded': widget.allPartsIncluded ?? false,
          'materials': widget.materials ?? [],
          
          // Points
          'points': points,
          'pointsEarned': points,
          
          // Image Details
          'imageUrls': widget.imageUrls ?? [],
          'imageCount': (widget.imageUrls ?? []).length,
          
          // Metadata
          'timestamp': FieldValue.serverTimestamp(),
          'scannedAt': DateTime.now().toIso8601String(),
          'isFirstScan': true,
          'status': 'completed',
        }, SetOptions(merge: false));

        // Update user's total points
        await _firestore.collection('users').doc(user.uid).set({
          'points': FieldValue.increment(points),
          'totalPoints': FieldValue.increment(points),
          'lastUpdated': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        // Add scan notification if enabled (do not block success on error)
        bool notificationError = false;
        try {
          final userDocForNotif = await _firestore.collection('users').doc(user.uid).get();
          if (userDocForNotif.data()?['notificationsEnabled'] != false) {
            await _firestore.collection('users').doc(user.uid).collection('notifications').add({
              'type': 'scan',
              'title': 'Item scanned successfully! +$points points',
              'itemType': widget.itemType ?? 'Unknown',
              'points': points,
              'timestamp': FieldValue.serverTimestamp(),
            });
          }
        } catch (e) {
          notificationError = true;
          print('Notification write failed: $e');
        }

        await _playSound('success');
        _animationController.forward(from: 0.0);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Success! You earned $points points.'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
        setState(() {
          _scanResult = 'Scanned successfully! +$points points';
          _scanning = false;
        });
        // Store last scan time for cooldown
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('lastScanTimeMillis', DateTime.now().millisecondsSinceEpoch);
      }
    } catch (e) {
      setState(() {
        _scanResult = 'Error scanning item. Please try again.';
        _scanning = false;
      });
      await _playSound('error');
    } finally {
      _isProcessing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Column(
        children: [
          AppHeader(title: 'Item Scanning'),
          Expanded(
            child: _loadingPermission
                ? const Center(child: CircularProgressIndicator())
                : _permissionError != null
                    ? Center(child: Text(_permissionError!, style: TextStyle(color: colorScheme.error)))
                    : _scanning
                        ? Stack(
                            children: [
                              MobileScanner(
                                onDetect: _onDetect,
                                errorBuilder: (context, error) => Center(
                                  child: Text('Camera error: $error', style: TextStyle(color: colorScheme.error)),
                                ),
                              ),
                              if (_scanResult == null)
                                Align(
                                  alignment: Alignment.topCenter,
                                  child: Container(
                                    margin: const EdgeInsets.only(top: 32),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text(
                                      'Point camera at QR or barcode',
                                      style: TextStyle(color: Colors.white, fontSize: 16),
                                    ),
                                  ),
                                ),
                            ],
                          )
                        : Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: _cameraGranted ? _startScan : null,
                                  child: Container(
                                    width: 180,
                                    height: 180,
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(32),
                                      border: Border.all(color: colorScheme.primary, width: 2),
                                    ),
                                    child: const Center(
                                      child: Icon(Icons.qr_code, size: 100, color: Color(0xFF4CAF50)),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                const Text(
                                  'Scan Electronic Item Barcode',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                                ),
                                if (_scanResult != null) ...[
                                  const SizedBox(height: 24),
                                  ScaleTransition(
                                    scale: _scaleAnimation,
                                    child: FadeTransition(
                                      opacity: _fadeAnimation,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: _scanResult!.contains('already') 
                                              ? Colors.red.withOpacity(0.1)
                                              : Colors.green.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(12),
                                          boxShadow: [
                                            BoxShadow(
                                              color: _scanResult!.contains('already')
                                                  ? Colors.red.withOpacity(0.2)
                                                  : Colors.green.withOpacity(0.2),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          _scanResult!,
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: _scanResult!.contains('already') 
                                                ? Colors.red
                                                : Colors.green,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ]
                              ],
                            ),
                          ),
          ),
        ],
      ),
    );
  }
} 