import 'package:flutter/material.dart';
import 'package:sorty/screens/welcome/welcome.dart';
import 'package:sorty/theme/figma.dart';

/// Landing page (Figma: "Landing page").
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Figma.lavender,
      body: Stack(
        children: [
          Positioned(
            left: -60,
            top: MediaQuery.of(context).size.height * 0.28,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), shape: BoxShape.circle),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 16),
                // Dark text: white is hard to read at this size on lavender.
                Text('Sorty by DreamStill', style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700)),
                const SizedBox(height: 16),
                Text('Hello!', style: Figma.heading(34, color: Figma.ink, weight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Let’s get to sorting', style: Figma.heading(30, color: Figma.ink, weight: FontWeight.w600)),
                const SizedBox(height: 16),
                Expanded(
                  child: Image.asset('assets/img/person.png', fit: BoxFit.contain),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WelcomeScreen())),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Figma.ink,
                        foregroundColor: Colors.white,
                        elevation: 3,
                        shadowColor: Figma.shadow,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('divert your clothes now', style: Figma.heading(18, color: Colors.white)),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
