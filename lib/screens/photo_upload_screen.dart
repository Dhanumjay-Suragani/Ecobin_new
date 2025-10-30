import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:typed_data';

class PhotoUploadScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final Function(List<String>) onPhotosSelected; // Changed to String list for URLs
  final String itemType;
  final String condition;
  final bool isWorking;
  final bool allPartsIncluded;
  final List<String> materials;
  const PhotoUploadScreen({
    super.key, 
    this.onBack, 
    required this.onPhotosSelected,
    required this.itemType,
    required this.condition,
    required this.isWorking,
    required this.allPartsIncluded,
    required this.materials,
  });

  @override
  State<PhotoUploadScreen> createState() => _PhotoUploadScreenState();
}

class _PhotoUploadScreenState extends State<PhotoUploadScreen> {
  final ImagePicker _picker = ImagePicker();
  final List<XFile> _images = [];
  bool _isLoading = false;
  bool _isUploading = false;

  Future<void> _pickImage() async {
    if (_images.length >= 3) return;
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _images.add(image);
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  Future<void> _uploadImages() async {
    if (_images.length < 2) return;
    
    setState(() {
      _isUploading = true;
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final storage = FirebaseStorage.instance;
      final List<String> imageUrls = [];

      for (int i = 0; i < _images.length; i++) {
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final fileName = '${user.uid}/scans/${timestamp}_$i.jpg';
        final ref = storage.ref().child(fileName);
        
        // Read image bytes (works on both web and mobile)
        final Uint8List imageBytes = await _images[i].readAsBytes();
        
        // Upload using uploadBytes for cross-platform compatibility
        await ref.putData(imageBytes);
        final url = await ref.getDownloadURL();
        imageUrls.add(url);
      }

      widget.onPhotosSelected(imageUrls);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading images: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        leading: IconButton(
          icon: const Text('←', style: TextStyle(color: Colors.white, fontSize: 24)),
          onPressed: widget.onBack ?? () => Navigator.pop(context),
        ),
        title: const Text('Upload Item Photos', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Please upload 2-3 clear photos of your item (front, back, and a close-up if possible).',
              style: const TextStyle(fontSize: 16, color: Colors.black),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double maxWidth = constraints.maxWidth;
                  final double itemSize = (maxWidth - 32) / 3; // 3 items, 16px total margin
                  final double size = itemSize.clamp(56, 80);
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (index) {
                      if (index < _images.length) {
                        return Flexible(
                          child: FutureBuilder<Uint8List>(
                            future: _images[index].readAsBytes(),
                            builder: (context, snapshot) {
                              if (snapshot.hasData) {
                                return Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  width: size,
                                  height: size,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    image: DecorationImage(
                                      image: MemoryImage(snapshot.data!),
                                      fit: BoxFit.cover,
                                    ),
                                    border: Border.all(color: const Color(0xFF4CAF50), width: 2),
                                  ),
                                  child: Stack(
                                    children: [
                                      Positioned(
                                        top: 0,
                                        right: 0,
                                        child: GestureDetector(
                                          onTap: () => _removeImage(index),
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.black54,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: const Text('✕', style: TextStyle(color: Colors.white, fontSize: 18)),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              } else {
                                return Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  width: size,
                                  height: size,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFF4CAF50), width: 2),
                                  ),
                                  child: const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }
                            },
                          ),
                        );
                      } else {
                        return Flexible(
                          child: GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: size,
                              height: size,
                              decoration: BoxDecoration(
                                color: const Color(0xFF4CAF50).withOpacity(0.08),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFF4CAF50), width: 2),
                              ),
                              child: const Text('📷', style: TextStyle(fontSize: 24)),
                            ),
                          ),
                        );
                      }
                    }),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _images.length >= 2 && !_isLoading && !_isUploading
                    ? _uploadImages
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
                ),
                child: _isLoading || _isUploading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('Next'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
