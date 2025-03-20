import 'package:flutter/material.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/screens/profile.dart';
import 'package:sorty/screens/home.dart';
import 'package:sorty/screens/sort_clothes.dart';
import 'package:sorty/screens/settings/settings_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sorty/services/user_service.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key, required this.user});

  final AppUser user;

  // Add a static GlobalKey to access the state
  static final GlobalKey<_MainNavigationState> navigationKey = GlobalKey<_MainNavigationState>();

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  late final List<Widget> _screens;
  AppUser? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _screens = [
      HomeScreen(userData: _currentUser),  // Pass user data to HomeScreen
      const SortClothesScreen(),
      ProfileScreen(user: _currentUser ?? widget.user),
      const SettingsScreen(),
    ];
    // Fetch the latest user data
    _refreshUserData();
  }

  Future<void> _refreshUserData() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      try {
        // Clear any cached data first
        await UserService.clearUserCache(currentUser.uid);
        final userData = await UserService.getAppUser(currentUser.uid);
        
        if (mounted) {
          setState(() {
            if (userData != null) {
              _currentUser = userData;
              // Rebuild all screens with fresh data
              _screens[0] = HomeScreen(userData: _currentUser);
              _screens[2] = ProfileScreen(user: _currentUser!);
            }
            _isLoading = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } else {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onItemTapped(int index) {
    // If tapping on profile tab, refresh user data first
    if (index == 2) {
      _refreshUserData();
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  // Add a method to update the index
  void updateIndex(int index) {
    _onItemTapped(index);
  }
  
  // Public method to refresh user data that can be called from outside
  Future<void> refreshUserData() async {
    await _refreshUserData();
  }
  
  // Force refresh the home screen specifically
  void forceRefreshHomeScreen(AppUser updatedUser) {
    setState(() {
      _currentUser = updatedUser;
      // Recreate all screens with updated user data
      _screens[0] = HomeScreen(userData: updatedUser);  // Pass user data directly to home screen
      _screens[2] = ProfileScreen(user: updatedUser);
    });
  }
  
  // Force rebuild ALL screens with completely fresh instances
  void forceRebuildAllScreens(AppUser updatedUser) {
    setState(() {
      _currentUser = updatedUser;
      
      // Update existing screens rather than creating a new list
      _screens[0] = HomeScreen(userData: updatedUser);
      _screens[2] = ProfileScreen(user: updatedUser);
      
      // Make sure we're not loading
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        backgroundColor: _selectedIndex != 1 ? Colors.white : Colors.black,
        items: [
          BottomNavigationBarItem(
            icon: Icon(
              Icons.home,
              color: _selectedIndex == 0 
                  ? Colors.blue 
                  : (_selectedIndex != 1 ? Colors.black : Colors.white),
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.camera_alt,
              color: _selectedIndex == 1 
                  ? Colors.blue 
                  : (_selectedIndex != 1 ? Colors.black : Colors.white),
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.person,
              color: _selectedIndex == 2 
                  ? Colors.blue 
                  : (_selectedIndex != 1 ? Colors.black : Colors.white),
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.settings,
              color: _selectedIndex == 3 
                  ? Colors.blue 
                  : (_selectedIndex != 1 ? Colors.black : Colors.white),
            ),
            label: '',
          ),
        ],
      ),
    );
  }
}
