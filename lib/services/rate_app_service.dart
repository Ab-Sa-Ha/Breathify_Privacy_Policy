// RATE APP SERVICE
// =================
// Add this file: lib/services/rate_app_service.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:in_app_review/in_app_review.dart';

class RateAppService {
  static const String _lastRatePromptKey = 'last_rate_prompt';
  static const String _neverAskAgainKey = 'never_ask_rate';
  static const String _appOpenCountKey = 'app_open_count';
  static const String _ratedKey = 'has_rated';
  
  static const int _minAppOpensBeforePrompt = 3; // Show after 3 app opens
  static const int _daysBetweenPrompts = 1; // Show once per day
  
  final InAppReview _inAppReview = InAppReview.instance;
  
  /// Check if we should show the rate dialog
  Future<bool> shouldShowRateDialog() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Check if user never wants to see this again
      final neverAskAgain = prefs.getBool(_neverAskAgainKey) ?? false;
      if (neverAskAgain) {
        debugPrint('⏭️ User chose "never ask again"');
        return false;
      }
      
      // Check if user already rated
      final hasRated = prefs.getBool(_ratedKey) ?? false;
      if (hasRated) {
        debugPrint('⏭️ User already rated the app');
        return false;
      }
      
      // Check app open count
      final appOpenCount = prefs.getInt(_appOpenCountKey) ?? 0;
      if (appOpenCount < _minAppOpensBeforePrompt) {
        debugPrint('⏭️ Not enough app opens (${appOpenCount}/${_minAppOpensBeforePrompt})');
        return false;
      }
      
      // Check last prompt time
      final lastPrompt = prefs.getInt(_lastRatePromptKey) ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      final daysSinceLastPrompt = (now - lastPrompt) / (24 * 60 * 60 * 1000);
      
      if (daysSinceLastPrompt < _daysBetweenPrompts) {
        debugPrint('⏭️ Too soon since last prompt (${daysSinceLastPrompt.toStringAsFixed(1)} days)');
        return false;
      }
      
      debugPrint('✅ Should show rate dialog');
      return true;
      
    } catch (e) {
      debugPrint('❌ Error checking rate dialog: $e');
      return false;
    }
  }
  
  /// Increment app open count
  Future<void> incrementAppOpenCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final count = prefs.getInt(_appOpenCountKey) ?? 0;
      await prefs.setInt(_appOpenCountKey, count + 1);
      debugPrint('📱 App open count: ${count + 1}');
    } catch (e) {
      debugPrint('❌ Error incrementing app open count: $e');
    }
  }
  
  /// Show rate dialog
  Future<void> showRateDialog(BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Update last prompt time
      final now = DateTime.now().millisecondsSinceEpoch;
      await prefs.setInt(_lastRatePromptKey, now);
      
      if (!context.mounted) return;
      
      // Show custom dialog
      final result = await showDialog<RateDialogResult>(
        context: context,
        barrierDismissible: false,
        builder: (context) => const RateAppDialog(),
      );
      
      // Handle result
      if (result == RateDialogResult.rate) {
        await _openAppStore();
        await prefs.setBool(_ratedKey, true);
      } else if (result == RateDialogResult.neverAskAgain) {
        await prefs.setBool(_neverAskAgainKey, true);
      }
      
    } catch (e) {
      debugPrint('❌ Error showing rate dialog: $e');
    }
  }
  
  /// Open app store for rating
  Future<void> _openAppStore() async {
    try {
      final available = await _inAppReview.isAvailable();
      
      if (available) {
        // Use in-app review (preferred)
        await _inAppReview.requestReview();
        debugPrint('✅ Opened in-app review');
      } else {
        // Fallback to store listing
        await _inAppReview.openStoreListing(
          appStoreId: 'your_app_store_id', // Replace with your iOS app ID
        );
        debugPrint('✅ Opened store listing');
      }
    } catch (e) {
      debugPrint('❌ Error opening app store: $e');
    }
  }
  
  /// Trigger rate dialog check (call this on app start)
  Future<void> checkAndShowRateDialog(BuildContext context) async {
    // Increment open count
    await incrementAppOpenCount();
    
    // Wait a bit before showing (let the app load first)
    await Future.delayed(const Duration(seconds: 3));
    
    // Check if we should show
    final shouldShow = await shouldShowRateDialog();
    
    if (shouldShow && context.mounted) {
      await showRateDialog(context);
    }
  }
}

enum RateDialogResult {
  rate,
  later,
  neverAskAgain,
}

class RateAppDialog extends StatelessWidget {
  const RateAppDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      contentPadding: const EdgeInsets.all(24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF00C9A7).withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.star_rounded,
              size: 48,
              color: Color(0xFFFFB800),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Title
          const Text(
            'Enjoying Breathify?',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1D29),
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 12),
          
          // Message
          const Text(
            'Your feedback helps us improve and reach more people who need calm in their lives. Would you mind rating us?',
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Color(0xFF6B7280),
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 24),
          
          // Star rating visual
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (index) => const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  Icons.star_rounded,
                  color: Color(0xFFFFB800),
                  size: 32,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Buttons
          Column(
            children: [
              // Rate Now button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, RateDialogResult.rate),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C9A7),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Rate on Play Store',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Later button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: TextButton(
                  onPressed: () => Navigator.pop(context, RateDialogResult.later),
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(
                        color: Color(0xFFE5E8ED),
                        width: 1,
                      ),
                    ),
                  ),
                  child: const Text(
                    'Maybe Later',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 8),
              
              // Never ask again button
              TextButton(
                onPressed: () => Navigator.pop(context, RateDialogResult.neverAskAgain),
                child: const Text(
                  'Don\'t ask again',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}