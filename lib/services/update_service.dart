// IN-APP UPDATE HANDLER
// ======================
// Add this file: lib/services/update_service.dart

import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UpdateService {
  static const String _lastUpdateCheckKey = 'last_update_check';
  static const int _minVersionCode = 2; // Force update for versions below this
  
  /// Check for app updates on startup
  static Future<void> checkForUpdate(BuildContext context) async {
    try {
      // Check if we should check for updates (once per day)
      final prefs = await SharedPreferences.getInstance();
      final lastCheck = prefs.getInt(_lastUpdateCheckKey) ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      final dayInMillis = 24 * 60 * 60 * 1000;
      
      // Skip if checked in the last 24 hours (for flexible updates)
      // Immediate updates always check regardless
      
      // Check for update availability
      final updateInfo = await InAppUpdate.checkForUpdate();
      
      debugPrint('📱 Update available: ${updateInfo.updateAvailability}');
      debugPrint('📱 Available version: ${updateInfo.availableVersionCode}');
      debugPrint('📱 Immediate update allowed: ${updateInfo.immediateUpdateAllowed}');
      debugPrint('📱 Flexible update allowed: ${updateInfo.flexibleUpdateAllowed}');
      
      // If update is not available, return
      if (updateInfo.updateAvailability != UpdateAvailability.updateAvailable) {
        debugPrint('✅ App is up to date');
        return;
      }
      
      // FORCE IMMEDIATE UPDATE for critical versions
      // If current version is below minimum required version
      if (updateInfo.availableVersionCode != null && 
          updateInfo.availableVersionCode! >= _minVersionCode) {
        
        debugPrint('🚨 CRITICAL UPDATE REQUIRED - Forcing immediate update');
        await _performImmediateUpdate();
        
      } else if (updateInfo.flexibleUpdateAllowed && 
                 now - lastCheck >= dayInMillis) {
        // Flexible update for non-critical versions
        debugPrint('ℹ️ Optional update available');
        await _performFlexibleUpdate(context);
        
        // Update last check time
        await prefs.setInt(_lastUpdateCheckKey, now);
      }
      
    } catch (e) {
      debugPrint('❌ Update check error: $e');
    }
  }
  
  /// Perform immediate update (BLOCKS the app until updated)
  static Future<void> _performImmediateUpdate() async {
    try {
      debugPrint('🔄 Starting IMMEDIATE update...');
      
      await InAppUpdate.performImmediateUpdate();
      
      debugPrint('✅ Immediate update completed');
      
    } catch (e) {
      debugPrint('❌ Immediate update error: $e');
    }
  }
  
  /// Perform flexible update (user can continue using app)
  static Future<void> _performFlexibleUpdate(BuildContext context) async {
    try {
      debugPrint('🔄 Starting FLEXIBLE update...');
      
      // Show update dialog first
      final shouldUpdate = await _showUpdateDialog(context);
      
      if (!shouldUpdate) {
        debugPrint('⏭️ User skipped update');
        return;
      }
      
      await InAppUpdate.startFlexibleUpdate();
      
      debugPrint('✅ Flexible update started');
      
      // Listen for update completion
      InAppUpdate.completeFlexibleUpdate().then((_) {
        debugPrint('✅ Flexible update completed');
        if (context.mounted) {
          _showUpdateCompletedSnackbar(context);
        }
      });
      
    } catch (e) {
      debugPrint('❌ Flexible update error: $e');
    }
  }
  
  /// Show update dialog for flexible updates
  static Future<bool> _showUpdateDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Row(
          children: [
            Icon(Icons.system_update_rounded, color: Color(0xFF00C9A7), size: 28),
            SizedBox(width: 12),
            Text('Update Available'),
          ],
        ),
        content: const Text(
          'A new version of Breathify is available with improvements and bug fixes. Would you like to update now?',
          style: TextStyle(
            fontSize: 15,
            height: 1.6,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Later',
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00C9A7),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Update Now',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ) ?? false;
  }
  
  /// Show snackbar when update is completed
  static void _showUpdateCompletedSnackbar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Update installed! Restart the app to apply changes.',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF00C9A7),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Restart',
          textColor: Colors.white,
          onPressed: () {
            // The app will restart when user closes it
          },
        ),
      ),
    );
  }
  
  /// Manual update check (for settings screen)
  static Future<void> checkForUpdateManually(BuildContext context) async {
    try {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF00C9A7),
          ),
        ),
      );
      
      final updateInfo = await InAppUpdate.checkForUpdate();
      
      // Close loading
      if (context.mounted) {
        Navigator.pop(context);
      }
      
      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        if (updateInfo.immediateUpdateAllowed) {
          await _performImmediateUpdate();
        } else if (updateInfo.flexibleUpdateAllowed) {
          if (context.mounted) {
            await _performFlexibleUpdate(context);
          }
        }
      } else {
        // Show "up to date" message
        if (context.mounted) {
          _showUpToDateDialog(context);
        }
      }
      
    } catch (e) {
      debugPrint('❌ Manual update check error: $e');
      if (context.mounted) {
        Navigator.pop(context);
        _showUpdateErrorDialog(context);
      }
    }
  }
  
  static void _showUpToDateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Color(0xFF00C9A7), size: 28),
            SizedBox(width: 12),
            Text('You\'re Up to Date!'),
          ],
        ),
        content: const Text(
          'You have the latest version of Breathify installed.',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00C9A7),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Great!',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  static void _showUpdateErrorDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Row(
          children: [
            Icon(Icons.error_outline_rounded, color: Colors.red, size: 28),
            SizedBox(width: 12),
            Text('Update Check Failed'),
          ],
        ),
        content: const Text(
          'Unable to check for updates. Please try again later or check the Play Store manually.',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}