import 'package:flutter/material.dart';
import 'package:sorty/models/fake_sort_data.dart';
import 'package:sorty/screens/map.dart';
import 'package:sorty/screens/ml_connect.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/result_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back, Sarina!',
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
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.grey,
                    // Add user profile image here if available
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
              Center(
                child: SizedBox(
                  width: 120,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ResultScreen(sortData: sortData,),
                        ),
                      );
                    },
                    child: const Text('ML'),
                  ),
                ),
              ),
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
    return GestureDetector(
      onTap: () {
        if (title == 'Sort my clothes!') {
          // Use the MainNavigation's updateIndex method
          MainNavigation.navigationKey.currentState?.updateIndex(1);
        } else if (title == 'Show me the map') {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const MapScreen(),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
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
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Icon(icon, size: 24),
          ],
        ),
      ),
    );
  }
} 