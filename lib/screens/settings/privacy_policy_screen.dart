import 'package:flutter/material.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
                        const PageHeader('Privacy policy'),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: softShadow,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildTitle('Privacy Policy for Sorty by Dreamstill Technologies'),
                                _buildSubtitle('Effective Date: March 20, 2025'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('Introduction'),
                                _buildSectionContent(
                                    'Dreamstill Technologies ("we," "us," or "our") is committed to protecting your privacy. This Privacy Policy explains how we collect, use, and safeguard your information when you use the Sorty application ("the App"). By using the App, you agree to the terms outlined in this policy.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('Information We Collect'),
                                _buildSectionContent('We may collect the following types of information:'),
                                const SizedBox(height: 12),
                                _buildSectionTitle('1. Personal Information:'),
                                _buildSectionContent(
                                    'Name, email address, and phone number (when provided by you during account registration or support inquiries).'),
                                const SizedBox(height: 12),
                                _buildSectionTitle('2. Usage Data:'),
                                _buildSectionContent('Details about how you interact with the App, such as features accessed, time spent, and preferences.'),
                                const SizedBox(height: 12),
                                _buildSectionTitle('3. Device Information:'),
                                _buildSectionContent('Device type, operating system, unique device identifiers, and IP address.'),
                                const SizedBox(height: 12),
                                _buildSectionTitle('4. Location Data (Optional):'),
                                _buildSectionContent('GPS location if you enable location services for specific features.'),
                                const SizedBox(height: 12),
                                _buildSectionTitle('5. Uploaded Data:'),
                                _buildSectionContent('Photos and descriptions of items uploaded into the App for inventory management purposes.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('How We Use Your Information'),
                                _buildSectionContent('We use your data to:\n'
                                    '• Provide and enhance the App\'s functionality.\n'
                                    '• Personalize your experience based on your preferences.\n'
                                    '• Communicate updates, new features, or service-related messages.\n'
                                    '• Generate reports and analytics to improve user experience.\n'
                                    '• Ensure compliance with legal obligations.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('Data Sharing and Third Parties'),
                                _buildSectionContent('We do not sell your personal data. However, we may share your information with:\n'
                                    '• Service Providers: Trusted third-party vendors who assist in operating the App (e.g., cloud storage providers).\n'
                                    '• Legal Authorities: When required by law or to protect our rights and users.\n'
                                    '• Analytics Partners: To analyze usage trends and improve performance.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('Data Storage and Security'),
                                _buildSectionContent(
                                    'Your data is securely stored using encryption and other industry-standard measures. While we strive to protect your data, no method of transmission over the internet is 100% secure. You are responsible for maintaining the confidentiality of your account credentials.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('User Rights'),
                                _buildSectionContent('As a user of Sorty, you have the right to:\n'
                                    '• Access Your Data: Request a copy of your personal information.\n'
                                    '• Correct Your Data: Update any incorrect or outdated information.\n'
                                    '• Delete Your Data: Request deletion of your account and associated data.\n'
                                    '• Withdraw Consent: Opt-out of optional data collection features (e.g., location tracking).\n\n'
                                    'To exercise these rights, contact us at support@dreamstill.ca.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('Cookies and Tracking Technologies'),
                                _buildSectionContent(
                                    'The App may use cookies or similar technologies to enhance functionality and track usage patterns. You can manage cookie preferences through your device settings.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('Children\'s Privacy'),
                                _buildSectionContent(
                                    'Sorty is not intended for children under 13 years old. We do not knowingly collect personal information from children.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('Changes to This Policy'),
                                _buildSectionContent(
                                    'We may update this Privacy Policy periodically. Any changes will be communicated through the App or via email prior to taking effect.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('Contact Us'),
                                _buildSectionContent(
                                    'If you have questions or concerns about this Privacy Policy, please contact us at support@dreamstill.ca.'),
                                const SizedBox(height: 16),
                                _buildFooter('This Privacy Policy was last updated on March 20, 2025.')
                              ],
                            ),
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

  Widget _buildTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: Figma.body(20, color: Figma.ink, weight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSubtitle(String subtitle) {
    return Text(
      subtitle,
      style: Figma.body(16, color: Figma.muted).copyWith(fontStyle: FontStyle.italic),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: Figma.body(18, color: Figma.ink, weight: FontWeight.w600),
      ),
    );
  }

  Widget _buildSectionContent(String content) {
    return Text(
      content,
      style: Figma.body(16, color: Figma.ink).copyWith(height: 1.6),
    );
  }

  Widget _buildFooter(String text) {
    return Text(
      text,
      style: Figma.body(14, color: Figma.muted).copyWith(fontStyle: FontStyle.italic),
    );
  }
}
