import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class SortClothesScreen extends StatefulWidget {
  const SortClothesScreen({super.key});

  @override
  State<SortClothesScreen> createState() => _SortClothesScreenState();
}

class _SortClothesScreenState extends State<SortClothesScreen> {
  List<File?> _images = [null, null, null]; // [front, back, tag]
  int _currentStep = 0;
  final ImagePicker _picker = ImagePicker();
  final List<String> _stepLabels = ['FRONT', 'BACK', 'BRAND TAG'];

  Future<void> _pickImage(int step) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1800,
        maxHeight: 1800,
      );
      
      if (pickedFile != null) {
        setState(() {
          _images[step] = File(pickedFile.path);
          if (_currentStep < 2) {
            _currentStep++;
          }
        });
      }
    } catch (e) {
      if (!mounted) return;
      
      String errorMessage = 'Failed to access image picker';
      if (ImageSource.gallery == ImageSource.gallery) {
        errorMessage = 'Gallery is not available on simulator. Please use a real device or try camera instead.';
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

  void _showImageSourceDialog(int step) {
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
                  _pickImage(step);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.white),
                title: const Text('Gallery',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(step);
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
    final allImagesUploaded = _images.every((image) => image != null);
    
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
              if (!allImagesUploaded)
                _buildUploadStep(),
              if (allImagesUploaded)
                Center(
                  child: _buildTrianglePreview(),
                ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  allImagesUploaded ? 'Scan Now' : 'Step ${_currentStep + 1}/3',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Center(
                child: Text(
                  allImagesUploaded 
                    ? 'and we will make a decision for you'
                    : 'Take photo of clothing ${_stepLabels[_currentStep].toLowerCase()}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUploadStep() {
    return GestureDetector(
      onTap: () => _showImageSourceDialog(_currentStep),
      child: Center(
        child: Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
          color: const Color.fromRGBO(247, 222, 235, 1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: _images[_currentStep] == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_a_photo, size: 40, color: Colors.black),
                  const SizedBox(height: 16),
                  Text(
                    _stepLabels[_currentStep],
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                    ),
                  ),
                ],
              )
            : ClipOval(
                child: Image.file(
                  _images[_currentStep]!,
                  fit: BoxFit.cover,
                ),
              ),
      ),
      ),
    );

  }

  Widget _buildTrianglePreview() {
    return SizedBox(
      width: 400,
      height: 300,
      child: Stack(
        children: [
          // Top position - centered
          Positioned(
            top: 0,  // Adjusted from 0 to 50 for better vertical centering
            left: 100,
            child: _buildPreviewCircle(_images[0]!, 0),
          ),
          // Bottom left
          Positioned(
            bottom: 0,  // Adjusted from top:150 to bottom:50
            left: 10,
            child: _buildPreviewCircle(_images[1]!, 1),
          ),
          // Bottom right
          Positioned(
            bottom: 0,  // Adjusted from top:150 to bottom:50
            right: 10,
            child: _buildPreviewCircle(_images[2]!, 2),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCircle(File image, int index) {
    return GestureDetector(
      onTap: () => _showImageSourceDialog(index),
      child: Container(
        width: 150,
        height: 150,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: ClipOval(
              child: Image.file(
                image,
                fit: BoxFit.cover,
              ),
            ),
      ),
    );
  }
}
