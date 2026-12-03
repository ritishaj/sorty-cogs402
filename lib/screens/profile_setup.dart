import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sorty/services/storage_service.dart';
import 'package:sorty/services/user_service.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/avatar_setup.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';
import 'package:sorty/widgets/local_photo.dart';
import 'package:sorty/data/demo_wishlists.dart';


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
      backgroundColor: Figma.page,
      appBar: AppBar(
        backgroundColor: Figma.page,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(tooltip: 'Close', icon: const Icon(Icons.close, color: Figma.ink), onPressed: () => Navigator.pop(context)),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PageHeader(widget.existing != null ? 'Edit profile' : 'Create profile', subtitle: 'Tell us a little about you'),
                _buildProfilePhoto(),
                const SizedBox(height: 24),
                _buildSection('About you', [
                  _buildTextField(_nameController, 'Full name', Icons.person_outline, validator: (v) => v == null || v.trim().isEmpty ? 'Please enter your name' : null),
                  _buildTextField(_pronounsController, 'Pronouns (e.g. she/her, he/him, they/them)', Icons.badge_outlined),
                  _buildTextField(_locationController, 'Location (e.g. Vancouver, BC)', Icons.location_on_outlined),
                ]),
                const SizedBox(height: 16),
                _buildSection('Profile type', [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: profileTypes.map((t) => ChoiceChip(
                      label: Text(t),
                      selected: _profileType == t,
                      showCheckmark: false,
                      onSelected: _isLoading ? null : (_) => setState(() => _profileType = t),
                      labelStyle: Figma.body(14, color: _profileType == t ? Colors.white : Figma.ink, weight: FontWeight.w600),
                      selectedColor: Figma.lavenderDark,
                      backgroundColor: Colors.white,
                      side: BorderSide(color: _profileType == t ? Figma.lavenderDark : Figma.outline),
                    )).toList(),
                  ),
                ]),
                const SizedBox(height: 24),
                if (_errorFeedback != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(color: const Color(0xFFFCE8E6), borderRadius: BorderRadius.circular(12)),
                    child: Text(_errorFeedback!, style: Figma.body(14, color: const Color(0xFFB3261E), weight: FontWeight.w600)),
                  ),
                SizedBox(
                  width: double.infinity, height: 56,
                  child: FilledButton(
                    onPressed: _isLoading ? null : _submit,
                    style: primaryButton(),
                    child: _isLoading
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                        : Text('Save profile', style: Figma.body(17, color: Colors.white, weight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Skip for now', style: Figma.body(15, color: Figma.inkSoft)),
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
          Semantics(
            button: true,
            label: _profileImage == null ? 'Add a profile photo' : 'Change your profile photo',
            excludeSemantics: true,
            // Same action, so screen readers can use it (excludeSemantics drops the child's).
            onTap: _isLoading ? null : _pickImage,
            child: GestureDetector(
              onTap: _isLoading ? null : _pickImage,
              child: Container(
                width: 110, height: 110,
                decoration: BoxDecoration(
                  color: Figma.lilac,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Figma.lavender, width: 3),
                  image: _profileImage != null ? DecorationImage(image: localPhoto(_profileImage!), fit: BoxFit.cover) : null,
                ),
                child: _profileImage == null
                    ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Icon(Icons.camera_alt_outlined, size: 28, color: Figma.lavenderDark),
                        const SizedBox(height: 4),
                        Text('Add photo', style: Figma.body(13, color: Figma.lavenderDark, weight: FontWeight.w700)),
                      ])
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('Optional', style: Figma.body(13, color: Figma.muted)),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AvatarSetupScreen())),
            child: Text('Or create an avatar →', style: Figma.body(15, color: Figma.lavenderDark, weight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GroupLabel(title),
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
        style: Figma.body(16, color: Figma.ink),
        decoration: softInput(hint, icon: icon).copyWith(fillColor: Colors.white),
      ),
    );
  }
}
