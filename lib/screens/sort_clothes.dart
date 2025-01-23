import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class SortClothesScreen extends StatefulWidget {
  const SortClothesScreen({super.key});

  @override
  State<SortClothesScreen> createState() => _SortClothesScreenState();
}

class _SortClothesScreenState extends State<SortClothesScreen> {
  File? _image;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1800,
        maxHeight: 1800,
      );
      
      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (!mounted) return;
      
      String errorMessage = 'Failed to access image picker';
      if (source == ImageSource.camera) {
        errorMessage = 'Camera is not available on simulator. Please use a real device or try gallery instead.';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          duration: const Duration(seconds: 3),
        ),
      );
      debugPrint('Error picking image: $e');
    }
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('Choose image source',
              style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.white),
                title: const Text('Camera',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.white),
                title: const Text('Gallery',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Let's get to it",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              Center(
                child: GestureDetector(
                  onTap: _showImageSourceDialog,
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCE4EC),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: _image != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.file(
                              _image!,
                              width: 300,
                              height: 300,
                              fit: BoxFit.cover,
                            ),
                          )
                        : const Center(
                            child: Icon(
                              Icons.image_outlined,
                              size: 250,
                              color: Colors.black54,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'Scan now',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Center(
                child: Text(
                  'and we will make a decision for you',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              // Additional Details section
              // const Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //   children: [
              //     Text(
              //       'Additional Details',
              //       style: TextStyle(
              //         color: Colors.white,
              //         fontSize: 18,
              //         fontWeight: FontWeight.w500,
              //       ),
              //     ),
              //     Icon(
              //       Icons.add,
              //       color: Colors.white,
              //       size: 24,
              //     ),
              //   ],
              // ),
              // const SizedBox(height: 15),
              // Material input fields
          //     Container(
          //       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          //       decoration: BoxDecoration(
          //         color: Colors.grey[800],
          //         borderRadius: BorderRadius.circular(8),
          //       ),
          //       child: Row(
          //         children: [
          //           const Expanded(
          //             child: Text(
          //               'Material',
          //               style: TextStyle(color: Colors.white),
          //             ),
          //           ),
          //           Container(
          //             padding: const EdgeInsets.all(4),
          //             decoration: BoxDecoration(
          //               shape: BoxShape.circle,
          //               color: Colors.grey[600],
          //             ),
          //             child: const Icon(
          //               Icons.close,
          //               color: Colors.white,
          //               size: 16,
          //             ),
          //           ),
          //           const SizedBox(width: 20),
          //           const Text(
          //             '%',
          //             style: TextStyle(color: Colors.white),
          //           ),
          //           const SizedBox(width: 10),
          //           Container(
          //             padding: const EdgeInsets.all(4),
          //             decoration: BoxDecoration(
          //               shape: BoxShape.circle,
          //               color: Colors.grey[600],
          //             ),
          //             child: const Icon(
          //               Icons.close,
          //               color: Colors.white,
          //               size: 16,
          //             ),
          //           ),
          //         ],
          //       ),
          //     ),
          //     const SizedBox(height: 8),
          //     const Text(
          //       'check your product label',
          //       style: TextStyle(
          //         color: Colors.grey,
          //         fontSize: 12,
          //       ),
          //     ),
            ],
          ),
        ),
      ),
    );
  }
}
