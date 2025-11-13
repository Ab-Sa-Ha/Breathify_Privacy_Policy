import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppColors {
  static const purple = Color(0xFF6B4CE6);
  static const mintGreen = Color(0xFF00C9A7);
  static const darkPurple = Color(0xFF5035B8);
  static const teal = Color(0xFF00B8A0);
  static const accent = Color(0xFFFF6B9D);
  static const softBlue = Color(0xFF7DD3FC); // Light blue
  static const lavender = Color(0xFFA78BFA); // Light purple
  static const white = Color(0xFFFFFFFF);
  static const lightGray = Color(0xFFF5F7FA);
  static const cardBg = Color(0xFFFFFFFF);
  static const border = Color(0xFFE5E8ED);
  static const textPrimary = Color(0xFF1A1D29);
  static const textSecondary = Color(0xFF6B7280);
  static const textTertiary = Color(0xFF9CA3AF);
}

class AboutScreen extends StatefulWidget {
  final bool isDarkMode;
  
  const AboutScreen({
    super.key,
    this.isDarkMode = false,
  });

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String _version = '';
  String _buildNumber = '';

  @override
  void initState() {
    super.initState();
    _loadVersionInfo();
  }

  Future<void> _loadVersionInfo() async {
    try {
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _version = packageInfo.version;
        _buildNumber = packageInfo.buildNumber;
      });
    } catch (e) {
      setState(() {
        _version = '1.0.0';
        _buildNumber = '1';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = widget.isDarkMode ? const Color(0xFF1A1625) : AppColors.lightGray;
    final cardColor = widget.isDarkMode ? const Color(0xFF2A2438) : Colors.white;
    final textPrimaryColor = widget.isDarkMode ? Colors.white : AppColors.textPrimary;
    final textSecondaryColor = widget.isDarkMode ? Colors.white70 : AppColors.textSecondary;
    final borderColor = widget.isDarkMode 
        ? Colors.white.withValues(alpha: 0.1) 
        : AppColors.border;
    
    return Container(
      color: backgroundColor,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: [AppColors.purple, AppColors.mintGreen],
                ).createShader(bounds),
                child: const Text(
                  'About',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // App Logo/Icon Section
              Center(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: cardColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.mintGreen.withValues(alpha: 0.3),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.mintGreen.withValues(alpha: 0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [AppColors.purple, AppColors.mintGreen],
                    ).createShader(bounds),
                    child: const Icon(
                      Icons.air_rounded,
                      size: 80,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // App Name
              Center(
                child: ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [AppColors.purple, AppColors.mintGreen],
                  ).createShader(bounds),
                  child: const Text(
                    'Breathify',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Version Info
              Center(
                child: Text(
                  'Version $_version (Build $_buildNumber)',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Description Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: borderColor,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: widget.isDarkMode ? 0.3 : 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline_rounded,
                            color: AppColors.mintGreen),
                        const SizedBox(width: 12),
                        Text(
                          'About Breathify',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: textPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Breathify is your personal breathing coach, designed to help you reduce stress, improve focus, and enhance your overall wellbeing through guided breathing exercises.',
                      style: TextStyle(
                        fontSize: 15,
                        color: textSecondaryColor,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Whether you\'re looking to calm your mind before sleep, energize yourself for a big presentation, or simply find a moment of peace in your busy day, Breathify has a program tailored for you.',
                      style: TextStyle(
                        fontSize: 15,
                        color: textSecondaryColor,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Features List
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: borderColor,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: widget.isDarkMode ? 0.3 : 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.star_rounded, color: AppColors.purple),
                        const SizedBox(width: 12),
                        Text(
                          'Features',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: textPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildFeatureItem(
                      Icons.self_improvement_rounded,
                      '5 Guided Programs',
                      'Stress Relief, Focus, Performance, Pregnancy, and Sleep',
                    ),
                    _buildFeatureItem(
                      Icons.tune_rounded,
                      'Customizable Patterns',
                      'Adjust breathing timings to suit your needs',
                    ),
                    _buildFeatureItem(
                      Icons.bar_chart_rounded,
                      'Progress Tracking',
                      'Monitor your breathing journey over time',
                    ),
                    _buildFeatureItem(
                      Icons.music_note_rounded,
                      'Ambient Sounds',
                      'Choose from calming background sounds',
                    ),
                    _buildFeatureItem(
                      Icons.vibration_rounded,
                      'Haptic Feedback',
                      'Gentle vibrations guide your breathing',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Developer Info
              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: borderColor,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: widget.isDarkMode ? 0.3 : 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.code_rounded,
                          size: 32, color: AppColors.mintGreen),
                      const SizedBox(height: 12),
                      Text(
                        'Made with 💜 for mindful breathing',
                        style: TextStyle(
                          fontSize: 15,
                          color: textSecondaryColor,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '©2025 Breathify',
                        style: TextStyle(
                          fontSize: 13,
                          color: textSecondaryColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Legal Links
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => _showPrivacyPolicy(context),
                    child: Text(
                      'Privacy Policy',
                      style: TextStyle(
                        color: AppColors.mintGreen,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Text(' • ',
                      style: TextStyle(color: AppColors.textTertiary)),
                  TextButton(
                    onPressed: () => _showTermsOfService(context),
                    child: Text(
                      'Terms of Service',
                      style: TextStyle(
                        color: AppColors.mintGreen,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String description) {
    final textPrimaryColor = widget.isDarkMode ? Colors.white : AppColors.textPrimary;
    final textSecondaryColor = widget.isDarkMode ? Colors.white70 : AppColors.textSecondary;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.mintGreen.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: AppColors.mintGreen,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: textPrimaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: textSecondaryColor,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Icon(Icons.privacy_tip_rounded, color: AppColors.mintGreen),
            const SizedBox(width: 12),
            const Text('Privacy Policy'),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(
            'Breathify respects your privacy. We do not collect, store, or share any personal information. All your breathing session data is stored locally on your device.\n\nThe app uses only the permissions necessary for its core functionality:\n\n• Storage: To save your preferences and progress\n• Vibration: For haptic feedback during breathing exercises\n• Camera/Flashlight: For optional visual breathing cues in sleep mode\n\nYour data never leaves your device.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mintGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Got it',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Icon(Icons.description_rounded, color: AppColors.purple),
            const SizedBox(width: 12),
            const Text('Terms of Service'),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(
            'By using Breathify, you agree to the following terms:\n\n1. Breathify is provided for wellness and relaxation purposes only.\n\n2. This app is not a substitute for professional medical advice, diagnosis, or treatment.\n\n3. If you have any medical conditions, especially respiratory or cardiovascular issues, consult your healthcare provider before using breathing exercises.\n\n4. Use of this app is at your own risk.\n\n5. The developers are not liable for any adverse effects from using this app.\n\n6. All app content is protected by copyright.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.purple,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Understood',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}