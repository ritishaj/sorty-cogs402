import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OurStoryScreen extends StatelessWidget {
  const OurStoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFAEAFF7),
              Color(0xFF8E7FFF),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button and title
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Our Story',
                      style: GoogleFonts.poppins(
                        textStyle: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Main content
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'The story of DreamStill',
                          style: GoogleFonts.poppins(
                            textStyle: const TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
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
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Text(
          content,
          style: GoogleFonts.poppins(
            textStyle: const TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Color(0xFF2D2D2D),
            ),
          ),
        ),
      ),
    );
  }
} 