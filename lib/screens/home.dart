import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/map.dart';
import 'package:sorty/theme/figma.dart';

/// Home (Figma: "Home"): two actions, sort or open the map.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.userData});
  final AppUser? userData;

  @override
  Widget build(BuildContext context) {
    final name = userData?.name;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(alignment: Alignment.centerRight, child: ProfileAvatar(user: userData)),
                        const SizedBox(height: 24),
                        Text.rich(
                          TextSpan(children: [
                            const TextSpan(text: 'Welcome back'),
                            if (name != null && name.isNotEmpty) ...[
                              const TextSpan(text: ', '),
                              TextSpan(text: name, style: const TextStyle(fontWeight: FontWeight.w700)),
                            ],
                            const TextSpan(text: '!'),
                          ]),
                          style: Figma.heading(28),
                        ),
                        const SizedBox(height: 20),
                        Text('How can we help you today?', style: Figma.body(17, color: Figma.ink)),
                        const SizedBox(height: 16),
                        _ActionCard(
                          color: Figma.pink,
                          title: 'Sort my clothes!',
                          body: 'We will assess the condition of your old clothing and suggest what you can do with it.',
                          icon: Icons.sync_rounded,
                          onTap: () => MainNavigation.navigationKey.currentState?.updateIndex(MainNavigationState.sortTab),
                        ),
                        const SizedBox(height: 14),
                        _ActionCard(
                          color: Figma.peach,
                          title: 'Show me the map',
                          body: 'Thrift stores, consignment stores, recycling facilities in your neighborhood.',
                          icon: Icons.map_outlined,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MapScreen())),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Image.asset('assets/img/home.png', width: double.infinity, fit: BoxFit.fitWidth),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.color, required this.title, required this.body, required this.icon, required this.onTap});
  final Color color;
  final String title;
  final String body;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Figma.heading(22)),
                    const SizedBox(height: 6),
                    Text(body, style: Figma.body(14)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(icon, size: 48, color: Figma.ink),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small round avatar in the top-right corner; opens the Profile tab.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.user});
  final AppUser? user;

  @override
  Widget build(BuildContext context) {
    final url = user?.profileImageUrl;
    return GestureDetector(
      onTap: () => MainNavigation.navigationKey.currentState?.updateIndex(MainNavigationState.profileTab),
      child: CircleAvatar(
        radius: 18,
        backgroundColor: Figma.pink,
        backgroundImage: url != null && url.isNotEmpty ? CachedNetworkImageProvider(url) : null,
        child: url == null || url.isEmpty ? const Icon(Icons.person, size: 20, color: Figma.ink) : null,
      ),
    );
  }
}
