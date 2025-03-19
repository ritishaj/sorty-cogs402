import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sorty/services/storage_service.dart';
import 'package:sorty/services/user_service.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/models/app_user.dart';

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
  bool _isLoading = false;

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

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      if (_profileImage == null) {
        setState(() {
          _errorFeedback = 'Please select a profile image';
        });
        return;
      }
      
      // Get current user
      final User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        setState(() {
          _errorFeedback = 'No user is signed in. Please sign in again.';
        });
        return;
      }
      
      // Show loading state
      setState(() {
        _isLoading = true;
        _errorFeedback = null;
      });
      
      try {
        // Upload image to Firebase Storage
        final String? profileImageUrl = await StorageService.uploadProfileImage(
          _profileImage!,
          currentUser.uid,
        );
        
        if (profileImageUrl == null) {
          throw Exception('Failed to upload profile image');
        }
        
        // Save user data to Firestore
        final bool success = await UserService.saveUserProfile(
          uid: currentUser.uid,
          email: currentUser.email ?? '',
          name: _nameController.text.trim(),
          profileImageUrl: profileImageUrl,
        );
        
        if (!success) {
          throw Exception('Failed to save user profile');
        }
        
        if (!mounted) return;
        
        // Create the new user object with updated information
        final AppUser updatedUser = AppUser(
          uid: currentUser.uid,
          email: currentUser.email ?? '',
          name: _nameController.text.trim(),
          profileImageUrl: profileImageUrl,
        );
        
        // Try a radically different approach:
        // 1. Force Firebase Auth refresh
        await FirebaseAuth.instance.currentUser?.reload();
        
        // 2. Clear all caches
        await UserService.clearUserCache(currentUser.uid);
        
        // 3. Pre-populate the cache with our fresh data to avoid Firestore delays
        await UserService.setUserCache(currentUser.uid, updatedUser);
        
        if (MainNavigation.navigationKey.currentState != null) {
          // 4. Force recreation of all screens with our new data
          MainNavigation.navigationKey.currentState!.forceRebuildAllScreens(updatedUser);
          
          // 5. Set the app to the home tab
          MainNavigation.navigationKey.currentState!.updateIndex(0);
        }
        
        if (!mounted) return;
        
        // Navigate away - successful profile setup  
        Navigator.pop(context);
        
      } catch (e) {
        if (!mounted) return;
        
        setState(() {
          _isLoading = false;
          _errorFeedback = 'Error: ${e.toString()}';
        });
        debugPrint('Error during profile setup: $e');
      }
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
                onTap: _isLoading ? null : _pickImage,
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
                  enabled: !_isLoading,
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
              _isLoading
                ? const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color.fromRGBO(55, 27, 52, 1)),
                  )
                : ElevatedButton(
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