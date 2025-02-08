import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();
  String? _errorFeedback;

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 800,
        maxHeight: 800,
      );
      
      if (pickedFile != null) {
        setState(() {
          _profileImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (!mounted) return;
      
      setState(() {
        _errorFeedback = 'Failed to select image. Please try again.';
      });
      debugPrint('Error picking image: $e');
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      if (_profileImage == null) {
        setState(() {
          _errorFeedback = 'Please select a profile image';
        });
        return;
      }
      
      // For now, just print the values
      print('Name: ${_nameController.text}');
      print('Image path: ${_profileImage!.path}');
      
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(243, 189, 126, 1),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Form(
          key: _formKey,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [              
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(75),
                    border: Border.all(color: Color.fromRGBO(55, 27, 52, 1), width: 2),
                  ),
                  child: _profileImage == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo, size: 30, color: Color.fromRGBO(55, 27, 52, 1)),
                            Text('Upload Photo', style: 
                            TextStyle(fontSize: 12,
                             color:Color.fromRGBO(55, 27, 52, 1))),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(75),
                          child: Image.file(_profileImage!, fit: BoxFit.cover),
                          
                        ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 300,
                child: TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'First Name', 
                    labelStyle: TextStyle(color: Color.fromRGBO(55, 27, 52, 1)), 
                    fillColor: Colors.white,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(color: Color.fromRGBO(55, 27, 52, 1), width: 2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(color: Color.fromRGBO(55, 27, 52, 1), width: 2),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(color: Color.fromRGBO(55, 27, 52, 1), width: 2),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(color: Colors.red, width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(color: Color.fromRGBO(55, 27, 52, 1), width: 2),
                    ),
                    ),
                  style: const TextStyle(color: Color.fromRGBO(55, 27, 52, 1)),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your first name';
                  }
                  return null;
                },
              ),
              ),
              
              if (_errorFeedback != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    _errorFeedback!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submit,
                child: Text('Done', style: TextStyle(color: Color.fromRGBO(55, 27, 52, 1))),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                    side: BorderSide(color: Color.fromRGBO(55, 27, 52, 1), width: 2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
} 