import 'package:flutter/material.dart';
import 'package:sorty/screens/welcome/welcome.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

/// Landing page, laid out like `main`'s: full purple gradient, logo, what
/// the app does, and one white button.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget feature(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(text, style: Figma.body(17, color: Colors.white, weight: FontWeight.w500))),
          ]),
        );
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(gradient: Figma.heroGradient),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: IntrinsicHeight(
                  child: Column(children: [
                    const Spacer(flex: 2),
                    Reveal(
                      child: Column(children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(24)),
                          child: const Icon(Icons.checkroom, color: Colors.white, size: 42),
                        ),
                        const SizedBox(height: 20),
                        Semantics(header: true, child: Text('Sorty', style: Figma.heading(48, color: Colors.white, weight: FontWeight.w700))),
                        Text('by DreamStill', style: Figma.body(16, color: Colors.white, weight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        Text('Hello! Let’s get to sorting.', style: Figma.heading(24, color: Colors.white)),
                      ]),
                    ),
                    const Spacer(flex: 2),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 36),
                      child: Reveal(
                        delay: const Duration(milliseconds: 200),
                        child: Column(children: [
                          feature(Icons.photo_camera_outlined, 'Photograph an item you’re done with'),
                          feature(Icons.lightbulb_outline_rounded, 'Get a suggestion: resell, donate, recycle or repair'),
                          feature(Icons.map_outlined, 'Find drop-off spots and plan one trip'),
                        ]),
                      ),
                    ),
                    const Spacer(flex: 2),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: FilledButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WelcomeScreen())),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Figma.lavenderDark,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: Text('Divert your clothes now', style: Figma.body(18, color: Figma.lavenderDark, weight: FontWeight.w700)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text('Join the circular fashion movement', style: Figma.body(14, color: Colors.white)),
                    const SizedBox(height: 28),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
