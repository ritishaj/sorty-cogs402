import 'package:flutter/material.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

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
                        const PageHeader('Terms & conditions'),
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
                                _buildSectionTitle('1. Acceptance of Terms'),
                                _buildSectionContent(
                                    'By downloading, installing, or using Sorty ("the app"), you agree to be bound by these Terms and Conditions. If you do not agree to these terms, please do not use the app.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('2. License to Use'),
                                _buildSectionContent(
                                    'Dreamstill Technologies grants you a limited, non-exclusive, non-transferable, revocable license to use Sorty for personal, non-commercial purposes in accordance with these Terms.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('3. User Account'),
                                _buildSectionContent(
                                    'You may be required to create an account to use certain features of Sorty. You are responsible for maintaining the confidentiality of your account information and for all activities that occur under your account.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('4. Privacy and Data Collection'),
                                _buildSectionContent(
                                    'Sorty collects and uses personal information as described in our Privacy Policy. By using the app, you consent to our data practices as described in the Privacy Policy.'),
                                const SizedBox(height: 12),
                                _buildSectionTitle('4.1 Camera Access'),
                                _buildSectionContent(
                                    'Sorty requires access to your device\'s camera. By using this feature, you grant Dreamstill Technologies permission to access and use your camera for the following purposes:\n\n'
                                    '• Scanning and identifying clothing items\n'
                                    '• Capturing images for inventory management\n'
                                    '• Assisting in sustainable fashion practices\n\n'
                                    'You can revoke camera access at any time through your device settings. Please note that revoking access may limit certain app functionalities.'),
                                const SizedBox(height: 12),
                                _buildSectionTitle('4.2 Location Data'),
                                _buildSectionContent(
                                    'Sorty collects and uses your location data to provide location-based services related to sustainable fashion practices. You can disable location services through your device settings, but this may affect the app\'s functionality.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('5. Prohibited Conduct'),
                                _buildSectionContent('You agree not to:\n\n'
                                    '• Use Sorty for any unlawful purpose\n'
                                    '• Harass, abuse, or harm other users\n'
                                    '• Impersonate others or use the app fraudulently\n'
                                    '• Attempt to gain unauthorized access to Sorty or its systems\n'
                                    '• Reverse engineer or modify the app'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('6. Intellectual Property'),
                                _buildSectionContent(
                                    'All content and materials available in Sorty, including but not limited to text, graphics, logos, and software, are the property of Dreamstill Technologies or our licensors and are protected by copyright and other intellectual property laws.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('7. User-Generated Content'),
                                _buildSectionContent(
                                    'You retain ownership of any content you submit to Sorty. However, by submitting content, you grant Dreamstill Technologies a worldwide, non-exclusive, royalty-free license to use, reproduce, and distribute your content in connection with the app and our sustainable fashion initiatives. The data from this app will be used to build a robust dataset to train the algorithm further.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('8. Termination'),
                                _buildSectionContent(
                                    'Dreamstill Technologies reserves the right to suspend or terminate your account and access to Sorty at our sole discretion, without notice, for conduct that we believe violates these Terms or is harmful to other users, us, or third parties, or for any other reason.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('9. Disclaimers and Limitations of Liability'),
                                _buildSectionContent(
                                    'Sorty is provided "as is" without any warranties. Dreamstill Technologies is not liable for any indirect, incidental, special, or consequential damages arising from your use of the app.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('10. Governing Law'),
                                _buildSectionContent(
                                    'These Terms shall be governed by and construed in accordance with the laws of British Columbia, Canada, without regard to its conflict of law provisions.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('11. Changes to Terms'),
                                _buildSectionContent(
                                    'Dreamstill Technologies reserves the right to modify these Terms at any time. We will notify you of any material changes by posting the new Terms on Sorty.'),
                                const SizedBox(height: 16),
                                _buildSectionTitle('12. Contact Information'),
                                _buildSectionContent('If you have any questions about these Terms, please contact us at: info@dreamstill.ca'),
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
}
