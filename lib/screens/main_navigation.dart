import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/screens/home.dart';
import 'package:sorty/screens/community.dart';
import 'package:sorty/screens/sort_clothes.dart';
import 'package:sorty/screens/chatbot.dart';
import 'package:sorty/screens/profile_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sorty/services/user_service.dart';
import 'package:sorty/theme/app_colors.dart';

const Color dreamstillOrange = Color(0xFFD4762C);

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key, required this.user});
  final AppUser user;
  static final GlobalKey<MainNavigationState> navigationKey = GlobalKey<MainNavigationState>();
  @override
  State<MainNavigation> createState() => MainNavigationState();
}

class MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  late final List<Widget> _screens;
  AppUser? _currentUser;
  bool _isLoading = true;

  // Tab order: 0=Home, 1=Community, 2=Sort, 3=Ask, 4=Profile
  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _screens = [
      HomeScreen(userData: _currentUser),
      const CommunityScreen(),
      const SortClothesScreen(),
      const ChatbotScreen(),
      ProfilePage(user: _currentUser ?? widget.user),
    ];
    _refreshUserData();
  }

  Future<void> _refreshUserData() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      try {
        await UserService.clearUserCache(currentUser.uid);
        final userData = await UserService.getAppUser(currentUser.uid);
        if (mounted) {
          setState(() {
            if (userData != null) {
              _currentUser = userData;
              _screens[0] = HomeScreen(userData: _currentUser);
              _screens[4] = ProfilePage(user: _currentUser!);
            }
            _isLoading = false;
          });
        }
      } catch (_) {
        if (mounted) setState(() => _isLoading = false);
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onItemTapped(int index) {
    if (index == 4) _refreshUserData();
    setState(() => _selectedIndex = index);
  }

  void updateIndex(int index) => _onItemTapped(index);
  Future<void> refreshUserData() async => await _refreshUserData();

  void forceRefreshHomeScreen(AppUser updatedUser) {
    setState(() {
      _currentUser = updatedUser;
      _screens[0] = HomeScreen(userData: updatedUser);
      _screens[4] = ProfilePage(user: updatedUser);
    });
  }

  void forceRebuildAllScreens(AppUser updatedUser) {
    setState(() {
      _currentUser = updatedUser;
      _screens[0] = HomeScreen(userData: updatedUser);
      _screens[4] = ProfilePage(user: updatedUser);
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, -4))],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
                _buildNavItem(1, Icons.people_outline, Icons.people, 'Community'),
                _buildSortButton(),
                _buildNavItem(3, Icons.chat_bubble_outline, Icons.chat_bubble, 'Ask'),
                _buildNavItem(4, Icons.person_outline, Icons.person, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, IconData activeIcon, String label) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 60,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isSelected ? dreamstillOrange.withValues(alpha: 0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(isSelected ? activeIcon : icon, color: isSelected ? dreamstillOrange : AppColors.textTertiary, size: 24),
          ),
          const SizedBox(height: 2),
          Text(label, style: GoogleFonts.poppins(fontSize: 10, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400, color: isSelected ? dreamstillOrange : AppColors.textTertiary)),
        ]),
      ),
    );
  }

  Widget _buildSortButton() {
    final isSelected = _selectedIndex == 2;
    return GestureDetector(
      onTap: () => _onItemTapped(2),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(
            gradient: isSelected ? const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF9D97FF)]) : null,
            color: isSelected ? null : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(16),
            boxShadow: isSelected ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))] : null,
          ),
          child: Icon(Icons.checkroom, color: isSelected ? Colors.white : AppColors.textTertiary, size: 24),
        ),
        const SizedBox(height: 2),
        Text('Sort', style: GoogleFonts.poppins(fontSize: 10, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400, color: isSelected ? AppColors.primary : AppColors.textTertiary)),
      ]),
    );
  }
}
