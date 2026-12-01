import 'package:flutter/material.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';
import 'package:flutter/services.dart';

class GetHelpScreen extends StatelessWidget {
  const GetHelpScreen({super.key});

  void _showToast(BuildContext context) {
    final overlay = Overlay.of(context);
    final toast = OverlayEntry(
      builder: (context) => Positioned(
        bottom: 50,
        left: 0,
        right: 0,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Text(
              'Email address Copied!',
              style: Figma.body(14, color: Colors.white).copyWith(decoration: TextDecoration.none),
            ),
          ),
        ),
      ),
    );

    overlay.insert(toast);

    Future.delayed(const Duration(seconds: 2), () {
      toast.remove();
    });
  }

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
                        const PageHeader('Get help', subtitle: 'We’re here to help with any questions'),
                        _buildContactInfo(
                          'Company Name',
                          'Dreamstill',
                          Icons.business,
                          Colors.white,
                        ),
                        const SizedBox(height: 16),
                        _buildContactInfo(
                          'Address',
                          '228 5th Ave W, Vancouver, BC',
                          Icons.location_on,
                          Colors.white,
                        ),
                        const SizedBox(height: 16),
                        InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () async {
                            await Clipboard.setData(const ClipboardData(text: 'info@dreamstill.ca'));
                            if (context.mounted) {
                              _showToast(context);
                            }
                          },
                          child: _buildContactInfo(
                            'Email',
                            'info@dreamstill.ca',
                            Icons.email,
                            Colors.white,
                            showCopyIcon: true,
                          ),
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

  Widget _buildContactInfo(String label, String value, IconData icon, Color backgroundColor, {bool isClickable = false, bool showCopyIcon = false}) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: softShadow,
      ),
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Figma.lavenderDark.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: Figma.lavenderDark,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Figma.body(14, color: Figma.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: Figma.body(16, color: Figma.ink, weight: FontWeight.w500).copyWith(decoration: isClickable ? TextDecoration.underline : null),
                    ),
                  ],
                ),
              ),
              if (showCopyIcon)
                const Icon(
                  Icons.copy,
                  size: 20,
                  color: Figma.lavenderDark,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
