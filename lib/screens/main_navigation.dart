import 'package:flutter/material.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/screens/home.dart';
import 'package:sorty/screens/community.dart';
import 'package:sorty/screens/sort_clothes.dart';
import 'package:sorty/screens/profile_page.dart';
import 'package:sorty/screens/my_sorts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sorty/services/user_service.dart';
import 'package:sorty/theme/figma.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key, required this.user});
  final AppUser user;
  static final GlobalKey<MainNavigationState> navigationKey = GlobalKey<MainNavigationState>();
  @override
  State<MainNavigation> createState() => MainNavigationState();
}

class MainNavigationState extends State<MainNavigation> {
  // Tab order: 0=Home, 1=Sort, 2=My clothes, 3=Community, 4=Profile
  static const int homeTab = 0, sortTab = 1, closetTab = 2, communityTab = 3, profileTab = 4;

  int _selectedIndex = homeTab;
  late AppUser _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _refreshUserData();
  }

  AppUser get currentUser => _currentUser;

  Future<void> _refreshUserData() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) return;
    try {
      await UserService.clearUserCache(firebaseUser.uid);
      final userData = await UserService.getAppUser(firebaseUser.uid);
      if (userData != null && mounted) setState(() => _currentUser = userData);
    } catch (_) {}
  }

  void _onItemTapped(int index) {
    if (index == profileTab || index == communityTab) _refreshUserData();
    setState(() => _selectedIndex = index);
  }

  void updateIndex(int index) => _onItemTapped(index);
  Future<void> refreshUserData() async => await _refreshUserData();

  void forceRefreshHomeScreen(AppUser updatedUser) => setState(() => _currentUser = updatedUser);
  void forceRebuildAllScreens(AppUser updatedUser) => setState(() => _currentUser = updatedUser);

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(userData: _currentUser),
      const SortClothesScreen(),
      const MySortsScreen(),
      CommunityScreen(user: _currentUser),
      ProfilePage(user: _currentUser),
    ];
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Figma.outline)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(homeTab, Icons.home_outlined, Icons.home_rounded, 'Home'),
                _navItem(sortTab, Icons.donut_large_outlined, Icons.donut_large_rounded, 'Sort'),
                _navItem(closetTab, Icons.checkroom_outlined, Icons.checkroom, 'My clothes'),
                _navItem(communityTab, Icons.people_outline, Icons.people_rounded, 'Community'),
                _navItem(profileTab, Icons.person_outline, Icons.person_rounded, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, IconData activeIcon, String label) {
    final selected = _selectedIndex == index;
    const idle = Figma.muted;
    const active = Figma.ink;
    // Equal widths, so five labels fit on a narrow phone.
    return Expanded(
      child: Semantics(
        label: label,
        button: true,
        selected: selected,
        child: InkResponse(
          onTap: () => _onItemTapped(index),
          radius: 32,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // U4: a pill behind the current tab marks where you are.
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                decoration: BoxDecoration(
                  color: selected ? Figma.lavender.withValues(alpha: 0.45) : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(selected ? activeIcon : icon, size: 26, color: selected ? active : idle),
              ),
              const SizedBox(height: 2),
              // Screen readers already get the name from the label above.
              ExcludeSemantics(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    // Darker than the idle icon so small text stays readable.
                    style: Figma.body(12, color: selected ? active : Figma.inkSoft, weight: selected ? FontWeight.w700 : FontWeight.w500),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
