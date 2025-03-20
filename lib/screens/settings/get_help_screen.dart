import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class GetHelpScreen extends StatelessWidget {
  const GetHelpScreen({super.key});

  Future<void> _launchEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'info@dreamstill.ca',
      queryParameters: {
        'subject': 'Help Request from Sorty App',
      },
    );
    
    try {
      if (!await launchUrl(emailLaunchUri, mode: LaunchMode.externalApplication)) {
        throw Exception('Could not launch email');
      }
    } catch (e) {
      debugPrint('Error launching email: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(255, 243, 224, 1),
      appBar: AppBar(
        title: const Text(
          'Get Help',
          style: TextStyle(color: Color(0xFF2D2D2D)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF2D2D2D)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Contact Us',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D2D2D),
              ),
            ),
            const SizedBox(height: 24),
            _buildContactInfo(
              'Company Name',
              'dreamstill',
              Icons.business,
              Colors.pink.shade200,
            ),
            const SizedBox(height: 16),
            _buildContactInfo(
              'Address',
              '228 5th Ave W, Vancouver, BC',
              Icons.location_on,
              const Color.fromRGBO(243, 189, 126, 1),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _launchEmail,
              borderRadius: BorderRadius.circular(12),
              child: _buildContactInfo(
                'Email',
                'info@dreamstill.ca',
                Icons.email,
                Colors.pink.shade200,
                isClickable: true,
              ),
            ),
            const SizedBox(height: 16),
            _buildContactInfo(
              'Phone',
              '+1 778 888 8541',
              Icons.phone,
              const Color.fromRGBO(243, 189, 126, 1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfo(String label, String value, IconData icon, Color backgroundColor, {bool isClickable = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: const Color(0xFF2D2D2D),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF2D2D2D),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF2D2D2D),
                        decoration: isClickable ? TextDecoration.underline : null,
                      ),
                    ),
                  ],
                ),
              ),
              if (isClickable)
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Color(0xFF2D2D2D),
                ),
            ],
          ),
        ),
      ),
    );
  }
} 