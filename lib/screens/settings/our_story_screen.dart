import 'package:flutter/material.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

class OurStoryScreen extends StatelessWidget {
  const OurStoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Figma.page,
      appBar: pageAppBar(),
      body: Container(
        width: double.infinity,
        color: Figma.page,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main content
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 32),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const PageHeader('Our story', subtitle: 'The story of DreamStill'),
                        _buildStoryCard(
                          'In the heart of Vancouver, two kindred spirits, Mars and Khushi, found themselves bound by a shared passion for fashion and a deep-rooted commitment to environmental stewardship. Their friendship blossomed amidst conversations about the beauty of sustainable living and the desire to create a positive impact in the world. As they explored the streets of their city, they couldn\'t help but notice the paradoxical nature of the fashion industry – a realm of creativity and self-expression, yet plagued by environmental degradation and waste. Determined to be the change they wished to see, Mars, an Environmental Economist with a penchant for project coordination, and Khushi, a stylist and content creator with a knack for storytelling, embarked on a journey to revolutionize the fashion landscape.',
                        ),
                        const SizedBox(height: 16),
                        _buildStoryCard(
                          'Their vision was simple yet profound: to transform the way people perceive and interact with fashion, shifting the paradigm from fast and disposable to sustainable and meaningful. Inspired by their own experiences navigating immigration barriers and financial insecurities, Mars and Khushi recognized the power of secondhand clothing not only as a practical solution but also as a form of self-expression and empowerment. With this in mind, they envisioned DreamStill – an organization dedicated to breathing new life into old textiles, fostering a community of conscious consumers, and championing the beauty of sustainable fashion.',
                        ),
                        const SizedBox(height: 16),
                        _buildStoryCard(
                          'As Mars and Khushi poured their hearts and souls into DreamStill, they were fueled by a shared sense of purpose and a belief in the transformative power of collective action. Together, they embarked on a mission to redefine beauty, challenge industry norms, and inspire others to embrace a more sustainable way of living. With every step they took, they knew they were not just creating a brand – they were igniting a movement, one rooted in hope, compassion, and the unwavering belief that a better world is possible.',
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStoryCard(String content) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: softShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Text(
          content,
          style: Figma.body(16, color: Figma.ink).copyWith(height: 1.6),
        ),
      ),
    );
  }
}
