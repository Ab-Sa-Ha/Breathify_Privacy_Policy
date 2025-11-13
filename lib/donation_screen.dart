import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class AppColors {
  static const purple = Color(0xFF6B4CE6);
  static const mintGreen = Color(0xFF00C9A7);
  static const darkPurple = Color(0xFF5035B8);
  static const teal = Color(0xFF00B8A0);
  static const accent = Color(0xFFFF6B9D);
  static const softBlue = Color(0xFF7DD3FC); // Light blue
  static const white = Color(0xFFFFFFFF);
  static const lightGray = Color(0xFFF5F7FA);
  static const cardBg = Color(0xFFFFFFFF);
  static const border = Color(0xFFE5E8ED);
  static const textPrimary = Color(0xFF1A1D29);
  static const textSecondary = Color(0xFF6B7280);
  static const textTertiary = Color(0xFF9CA3AF);
}

class DonationScreen extends StatelessWidget {
  final bool isDarkMode;
  
  const DonationScreen({
    super.key,
    this.isDarkMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isDarkMode ? const Color(0xFF1A1625) : AppColors.lightGray;
    final cardColor = isDarkMode ? const Color(0xFF2A2438) : Colors.white;
    final textPrimaryColor = isDarkMode ? Colors.white : AppColors.textPrimary;
    final textSecondaryColor = isDarkMode ? Colors.white70 : AppColors.textSecondary;
    final borderColor = isDarkMode 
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
                  'Support Breathify',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Heart Icon
              Center(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: cardColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.3),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.favorite_rounded,
                    size: 64,
                    color: AppColors.accent,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Message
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
                      color: Colors.black.withValues(alpha: isDarkMode ? 0.3 : 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Thank you for using Breathify! 🌬️',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: textPrimaryColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'This app was built with love, patience, and countless late nights to bring you calm and clarity. Your donation helps us keep Breathify free, ad-free, and continuously improving — so everyone can breathe a little easier.',
                      style: TextStyle(
                        height: 1.6,
                        fontSize: 15,
                        color: textSecondaryColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Donation Options Header
              Text(
                'Choose a donation amount',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: textPrimaryColor,
                ),
              ),

              const SizedBox(height: 16),

              // Donation Options
              _buildDonationOption(
                context,
                '☕ Buy me a coffee',
                '\$2.99',
                'donation_coffee',
                AppColors.softBlue,
                'Perfect for a quick boost',
                textPrimaryColor,
              ),

              const SizedBox(height: 12),

              _buildDonationOption(
                context,
                '🍕 Buy me a pizza',
                '\$4.99',
                'donation_pizza',
                AppColors.mintGreen,
                'Fuel for more features',
                textPrimaryColor,
              ),

              const SizedBox(height: 12),

              _buildDonationOption(
                context,
                '❤️ Generous supporter',
                '\$9.99',
                'donation_generous',
                AppColors.purple,
                'You\'re amazing!',
                textPrimaryColor,
              ),

              const SizedBox(height: 32),

              // Footer Note
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: borderColor,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        color: AppColors.mintGreen, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '100% of donations go towards app development and maintenance.',
                        style: TextStyle(
                          fontSize: 13,
                          color: textSecondaryColor,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDonationOption(
    BuildContext context,
    String title,
    String price,
    String productId,
    Color color,
    String subtitle,
    Color textPrimaryColor, // ✅ Added parameter
  ) {
    final cardColor = isDarkMode ? const Color(0xFF2A2438) : Colors.white;
    final textSecondaryColor = isDarkMode ? Colors.white70 : AppColors.textSecondary;
    
    return InkWell(
      onTap: () => _purchaseDonation(context, productId),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withValues(alpha: isDarkMode ? 0.4 : 0.5),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: isDarkMode ? 0.2 : 0.15),
              blurRadius: 15,
              offset: const Offset(0, 4),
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
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: textSecondaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // ✅ FIXED: Changed from Colors.white to textPrimaryColor
                  Text(
                    price,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: textPrimaryColor, // ✅ Now uses theme-aware color
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: color,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _purchaseDonation(BuildContext context, String productId) async {
    final InAppPurchase inAppPurchase = InAppPurchase.instance;
    final bool available = await inAppPurchase.isAvailable();
    
    if (!available) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('In-app purchases are not available on this device'),
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
      return;
    }

    const Set<String> productIds = {
      'donation_coffee',
      'donation_pizza',
      'donation_generous'
    };
    final ProductDetailsResponse response =
        await inAppPurchase.queryProductDetails(productIds);

    if (response.notFoundIDs.isNotEmpty) {
      debugPrint('Products not found: ${response.notFoundIDs}');
    }

    final ProductDetails? product = response.productDetails
        .cast<ProductDetails?>()
        .firstWhere((p) => p?.id == productId, orElse: () => null);

    if (product == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Donation product not found'),
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
      return;
    }

    final PurchaseParam purchaseParam = PurchaseParam(productDetails: product);
    await inAppPurchase.buyConsumable(purchaseParam: purchaseParam);

    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              Icon(Icons.favorite_rounded, color: AppColors.purple),
              const SizedBox(width: 12),
              const Text('Thank You! ❤️'),
            ],
          ),
          content: const Text(
            'Your support means the world to us! Thank you for helping keep Breathify free and ad-free for everyone.',
            style: TextStyle(
              height: 1.6,
              fontSize: 15,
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
                'You\'re Welcome! 😊',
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
}