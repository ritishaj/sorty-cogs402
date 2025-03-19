import 'package:flutter/material.dart';
import 'package:sorty/models/fake_sort_data.dart';
import 'package:sorty/screens/map.dart';
import 'package:sorty/screens/ml_connect.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/result_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sorty/services/user_service.dart';
import 'package:sorty/models/app_user.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.userData});

  final AppUser? userData;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AppUser? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // If user data was passed directly, use it immediately
    if (widget.userData != null) {
      setState(() {
        _user = widget.userData;
        _isLoading = false;
      });
    } else {
      // Otherwise load from Firebase
      _loadUserData();
    }
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Always force a reload when the screen becomes visible again
    if (!_isLoading && widget.userData == null) {
      _reloadUserData();
    } else if (widget.userData != null && (_user == null || _user?.profileImageUrl != widget.userData!.profileImageUrl)) {
      // Update if we have new userData that's different from the current user
      setState(() {
        _user = widget.userData;
        _isLoading = false;
      });
    }
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Check if new user data was passed
    if (widget.userData != null && widget.userData != oldWidget.userData) {
      setState(() {
        _user = widget.userData;
        _isLoading = false;
      });
    }
  }

  Future<void> _reloadUserData() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      try {
        final userData = await UserService.getAppUser(currentUser.uid);
        if (mounted) {
          setState(() {
            _user = userData;
          });
        }
      } catch (e) {
        // Handle error
      }
    }
  }

  Future<void> _loadUserData() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      try {
        final userData = await UserService.getAppUser(currentUser.uid);
        if (mounted) {
          setState(() {
            _user = userData;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isLoading 
                            ? 'Loading...' 
                            : _user?.name != null 
                              ? 'Welcome back, ${_user!.name}!' 
                              : 'Welcome back!',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'How can we help you today?',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  _isLoading
                      ? const CircularProgressIndicator()
                      : Material(
                          color: Colors.transparent,
                          shape: const CircleBorder(),
                          clipBehavior: Clip.hardEdge,
                          child: InkWell(
                            onTap: () {
                              // Navigate to profile tab (index 2)
                              MainNavigation.navigationKey.currentState?.updateIndex(2);
                            },
                            child: Ink(
                              child: _user?.profileImageUrl != null
                                  ? ClipOval(
                                      child: CachedNetworkImage(
                                        imageUrl: _user!.profileImageUrl!,
                                        width: 60,
                                        height: 60,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => const SizedBox(
                                          width: 60,
                                          height: 60,
                                          child: Center(child: CircularProgressIndicator()),
                                        ),
                                        errorWidget: (context, url, error) => const CircleAvatar(
                                          radius: 30,
                                          backgroundColor: Colors.grey,
                                          child: Icon(Icons.person, color: Colors.white, size: 30),
                                        ),
                                      ),
                                    )
                                  : const CircleAvatar(
                                      radius: 30,
                                      backgroundColor: Colors.grey,
                                      child: Icon(Icons.person, color: Colors.white, size: 30),
                                    ),
                            ),
                          ),
                        ),
                ],
              ),
              const SizedBox(height: 30),
              _buildOptionCard(
                title: 'Sort my clothes!',
                description:
                    'We will assess the condition of your old clothing and suggest what you can do with it.',
                icon: Icons.sync,
                color: Colors.pink.shade100,
                context: context,
              ),
              const SizedBox(height: 16),
              _buildOptionCard(
                title: 'Show me the map',
                description:
                    'Thrift stores, consignment stores, recycling facilities in your neighborhood.',
                icon: Icons.map_outlined,
                color: Colors.orange.shade100,
                context: context,
              ),
              const SizedBox(height: 16),
              // Temporary ML Connect button
              // Center(
              //   child: SizedBox(
              //     width: 120,
              //     height: 50,
              //     child: ElevatedButton(
              //       style: ElevatedButton.styleFrom(
              //         backgroundColor: Colors.blue,
              //         foregroundColor: Colors.white,
              //       ),
              //       onPressed: () {
              //         Navigator.of(context).push(
              //           MaterialPageRoute(
              //             builder: (context) => ResultScreen(sortData: sortData,),
              //           ),
              //         );
              //       },
              //       child: const Text('ML'),
              //     ),
              //   ),
              // ),
              const Spacer(),
              Center(
                child: Image.asset(
                  'assets/img/home.png',
                  height: 200,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required BuildContext context,
  }) {
    return ElevatedButton(
      onPressed: () {
        if (title == 'Sort my clothes!') {
          MainNavigation.navigationKey.currentState?.updateIndex(1);
        } else if (title == 'Show me the map') {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const MapScreen(),
            ),
          );
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.black,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(16),
        minimumSize: const Size(double.infinity, 80),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Icon(icon, size: 24),
        ],
      ),
    );
  }
} 