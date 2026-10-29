import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sorty/services/storage_service.dart';
import 'package:sorty/services/user_service.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/avatar_setup.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/theme/app_colors.dart';
import 'package:sorty/widgets/local_photo.dart';
import 'package:sorty/data/demo_wishlists.dart';

const Color dreamstillOrange = Color(0xFFD4762C);

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, this.existing});
  /// Prefills the form when editing an existing profile.
  final AppUser? existing;
  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _pronounsController = TextEditingController();
  final _locationController = TextEditingController();
  final _iceCreamController = TextEditingController();
  final _thriftStoreController = TextEditingController();
  XFile? _profileImage;
  final ImagePicker _picker = ImagePicker();
  String? _errorFeedback;
  bool _isLoading = false;
  int _currentStep = 0;
  String _profileType = profileTypes.first;

  @override
  void initState() {
    super.initState();
    final u = widget.existing;
    if (u != null) {
      _nameController.text = u.name ?? '';
      _locationController.text = u.location ?? '';
      if (u.profileType != null && profileTypes.contains(u.profileType)) _profileType = u.profileType!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _pronounsController.dispose();
    _locationController.dispose();
    _iceCreamController.dispose();
    _thriftStoreController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85, maxWidth: 800, maxHeight: 800);
      if (pickedFile != null) setState(() => _profileImage = pickedFile);
    } catch (_) {
      setState(() => _errorFeedback = 'Failed to select image.');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) { setState(() => _errorFeedback = 'Please sign in again.'); return; }

    setState(() { _isLoading = true; _errorFeedback = null; });

    try {
      String? profileImageUrl;
      if (_profileImage != null) {
        profileImageUrl = await StorageService.uploadProfilePhoto(_profileImage!, currentUser.uid);
      }

      await UserService.saveUserProfile(
        uid: currentUser.uid,
        email: currentUser.email ?? '',
        name: _nameController.text.trim(),
        profileImageUrl: profileImageUrl ?? widget.existing?.profileImageUrl ?? '',
        profileType: _profileType,
        location: _locationController.text.trim(),
      );

      if (!mounted) return;

      final updatedUser = AppUser(
        uid: currentUser.uid,
        email: currentUser.email ?? '',
        name: _nameController.text.trim(),
        profileImageUrl: profileImageUrl ?? widget.existing?.profileImageUrl,
        profileType: _profileType,
        location: _locationController.text.trim(),
        wishlist: widget.existing?.wishlist ?? const [],
      );

      await FirebaseAuth.instance.currentUser?.reload();
      await UserService.clearUserCache(currentUser.uid);
      await UserService.setUserCache(currentUser.uid, updatedUser);

      if (MainNavigation.navigationKey.currentState != null) {
        MainNavigation.navigationKey.currentState!.forceRebuildAllScreens(updatedUser);
        if (widget.existing == null) MainNavigation.navigationKey.currentState!.updateIndex(0);
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() { _isLoading = false; _errorFeedback = 'Error: ${e.toString()}'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close, color: AppColors.textPrimary), onPressed: () => Navigator.pop(context)),
        title: Text(widget.existing != null ? 'Edit Profile' : 'Create Profile', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProfilePhoto(),
                const SizedBox(height: 28),
                _buildSection('About You', [
                  _buildTextField(_nameController, 'Full Name', Icons.person_outline, validator: (v) => v == null || v.trim().isEmpty ? 'Please enter your name' : null),
                  _buildTextField(_pronounsController, 'Pronouns (e.g. she/her, he/him, they/them)', Icons.badge_outlined),
                  _buildTextField(_locationController, 'Location (e.g. Vancouver, BC)', Icons.location_on_outlined),
                ]),
                const SizedBox(height: 24),
                _buildSection('Profile type', [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: profileTypes.map((t) => ChoiceChip(
                      label: Text(t),
                      selected: _profileType == t,
                      showCheckmark: false,
                      onSelected: _isLoading ? null : (_) => setState(() => _profileType = t),
                      labelStyle: GoogleFonts.poppins(fontSize: 13, color: AppColors.textPrimary),
                      selectedColor: dreamstillOrange.withValues(alpha: 0.2),
                      backgroundColor: Colors.white,
                      side: BorderSide(color: _profileType == t ? dreamstillOrange : AppColors.divider),
                    )).toList(),
                  ),
                ]),
                const SizedBox(height: 24),
                if (_errorFeedback != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                    child: Text(_errorFeedback!, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.error)),
                  ),
                SizedBox(
                  width: double.infinity, height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(backgroundColor: dreamstillOrange, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), disabledBackgroundColor: dreamstillOrange.withValues(alpha: 0.5)),
                    child: _isLoading
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                        : Text('Save Profile', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Skip for now', style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textTertiary)),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfilePhoto() {
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: _isLoading ? null : _pickImage,
            child: Container(
              width: 110, height: 110,
              decoration: BoxDecoration(
                color: dreamstillOrange.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(color: dreamstillOrange.withValues(alpha: 0.3), width: 3),
                image: _profileImage != null ? DecorationImage(image: localPhoto(_profileImage!), fit: BoxFit.cover) : null,
              ),
              child: _profileImage == null
                  ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.camera_alt_outlined, size: 28, color: dreamstillOrange),
                      const SizedBox(height: 4),
                      Text('Add Photo', style: GoogleFonts.poppins(fontSize: 10, color: dreamstillOrange, fontWeight: FontWeight.w500)),
                    ])
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          Text('Optional', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textTertiary)),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AvatarSetupScreen())),
            child: Text('Or create an avatar →', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        enabled: !_isLoading,
        validator: validator,
        style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(fontSize: 14, color: AppColors.textTertiary),
          prefixIcon: Icon(icon, color: AppColors.textTertiary, size: 20),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppColors.divider)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppColors.divider)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: dreamstillOrange, width: 2)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}
