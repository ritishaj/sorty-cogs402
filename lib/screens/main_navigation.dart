import 'package:flutter/material.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/screens/profile.dart';
import 'package:sorty/screens/home.dart';
import 'package:sorty/screens/sort_clothes.dart';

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

  @override
  void initState() {
    super.initState();
    _screens = [
      const HomeScreen(),
      const SortClothesScreen(),
      ProfileScreen(user: widget.user),
      const Center(child: Text('Settings')),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Add a method to update the index
  void updateIndex(int index) {
    _onItemTapped(index);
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
