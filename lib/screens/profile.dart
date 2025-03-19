import 'package:flutter/material.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/services/auth_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart' show Placemark, placemarkFromCoordinates;
import 'package:clipboard/clipboard.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sorty/services/storage_service.dart';
import 'package:sorty/services/user_service.dart';
import 'package:sorty/screens/main_navigation.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user});

  final AppUser user;

  @override
  ProfileScreenState createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  String? _city;
  bool _isEditing = false;
  bool _isLoading = false;
  final TextEditingController _nameController = TextEditingController();
  File? _newProfileImage;
  final ImagePicker _picker = ImagePicker();
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.user.name ?? '';
    _getUserLocation();
  }

  Future<void> _getUserLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      );
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (!mounted) return;
      setState(() {
        _city = placemarks.isNotEmpty ? placemarks[0].locality : "Unknown City";
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _city = "Location Unavailable";
      });
    }
  }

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
          _newProfileImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (!mounted) return;
      
      setState(() {
        _errorMessage = 'Failed to select image. Please try again.';
      });
    }
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
      // Reset state when cancelling edit
      if (!_isEditing) {
        _nameController.text = widget.user.name ?? '';
        _newProfileImage = null;
        _errorMessage = null;
      }
    });
  }

  Future<void> _saveChanges() async {
    // Validate name
    if (_nameController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Please enter your name';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw Exception('No user is signed in');
      }

      String? profileImageUrl = widget.user.profileImageUrl;

      // Upload new image if selected
      if (_newProfileImage != null) {
        final uploadedUrl = await StorageService.uploadProfileImage(
          _newProfileImage!,
          currentUser.uid,
        );
        
        if (uploadedUrl == null) {
          throw Exception('Failed to upload profile image');
        }
        
        profileImageUrl = uploadedUrl;
      }

      // Save to Firestore
      final success = await UserService.saveUserProfile(
        uid: currentUser.uid,
        email: widget.user.email,
        name: _nameController.text.trim(),
        profileImageUrl: profileImageUrl,
      );

      if (!success) {
        throw Exception('Failed to save profile changes');
      }

      // Create updated user object
      final updatedUser = AppUser(
        uid: widget.user.uid,
        email: widget.user.email,
        name: _nameController.text.trim(),
        profileImageUrl: profileImageUrl,
      );

      // Clear cache and set new user data
      await UserService.clearUserCache(currentUser.uid);
      await UserService.setUserCache(currentUser.uid, updatedUser);

      // Update UI in MainNavigation
      if (MainNavigation.navigationKey.currentState != null) {
        MainNavigation.navigationKey.currentState!.forceRebuildAllScreens(updatedUser);
      }

      // Exit editing mode
      setState(() {
        _isLoading = false;
        _isEditing = false;
        _newProfileImage = null;
      });

    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error: ${e.toString()}';
      });
    }
  }

  void _copyAppLink() {
    const String appDownloadLink = "https://www.sortyapp.com/download";
    FlutterClipboard.copy(appDownloadLink).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("App link copied to clipboard!")),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(243, 189, 126, 1),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Profile',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D2D2D),
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (_errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _errorMessage!,
                              style: TextStyle(color: Colors.red.shade900),
                            ),
                          ),
                        ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: _isEditing ? _pickImage : null,
                                  child: Stack(
                                    children: [
                                      // Profile image
                                      _newProfileImage != null
                                          ? ClipOval(
                                              child: Image.file(
                                                _newProfileImage!,
                                                width: 70,
                                                height: 70,
                                                fit: BoxFit.cover,
                                              ),
                                            )
                                          : widget.user.profileImageUrl != null
                                              ? ClipOval(
                                                  child: CachedNetworkImage(
                                                    imageUrl: widget.user.profileImageUrl!,
                                                    width: 70,
                                                    height: 70,
                                                    fit: BoxFit.cover,
                                                    placeholder: (context, url) => const SizedBox(
                                                      width: 70,
                                                      height: 70,
                                                      child: Center(child: CircularProgressIndicator()),
                                                    ),
                                                    errorWidget: (context, url, error) => const CircleAvatar(
                                                      radius: 35,
                                                      backgroundColor: Colors.grey,
                                                      child: Icon(Icons.person, color: Colors.white, size: 40),
                                                    ),
                                                  ),
                                                )
                                              : const CircleAvatar(
                                                  radius: 35,
                                                  backgroundColor: Colors.grey,
                                                  child: Icon(Icons.person, color: Colors.white, size: 40),
                                                ),
                                      // Edit icon overlay when in edit mode
                                      if (_isEditing)
                                        Positioned(
                                          right: 0,
                                          bottom: 0,
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: Colors.blue,
                                              shape: BoxShape.circle,
                                              border: Border.all(color: Colors.white, width: 2),
                                            ),
                                            child: const Icon(
                                              Icons.camera_alt,
                                              color: Colors.white,
                                              size: 14,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _isEditing
                                          ? TextField(
                                              controller: _nameController,
                                              decoration: const InputDecoration(
                                                labelText: 'Name',
                                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                border: OutlineInputBorder(),
                                              ),
                                            )
                                          : Text(
                                              widget.user.name ?? widget.user.email,
                                              style: const TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                      const SizedBox(height: 4),
                                      Text(
                                        widget.user.email,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    _isEditing ? Icons.close : Icons.edit,
                                    color: const Color(0xFF2D2D2D),
                                  ),
                                  onPressed: _toggleEdit,
                                ),
                              ],
                            ),
                            if (_isEditing)
                              Padding(
                                padding: const EdgeInsets.only(top: 16.0),
                                child: ElevatedButton(
                                  onPressed: _saveChanges,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    minimumSize: const Size(double.infinity, 50),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: const Text('Save Changes'),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(24),
                        child: Row(
                          children: [
                            const Icon(Icons.location_on, size: 28),
                            const SizedBox(width: 20),
                            Text(
                              _city ?? "Fetching location...",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(24),
                        child: GestureDetector(
                          onTap: _copyAppLink,
                          child: const Row(
                            children: [
                              Icon(Icons.add, size: 28),
                              SizedBox(width: 20),
                              Text(
                                "Invite friends",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                       ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.red,
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            minimumSize: const Size(double.infinity, 56),
                          ),
                          onPressed: AuthService.signOut,
                          child: const Text(
                            "Log out",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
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
