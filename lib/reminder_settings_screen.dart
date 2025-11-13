import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

// High Contrast Color Palette
class AppColors {
  static const purple = Color(0xFF6B4CE6);
  static const mintGreen = Color(0xFF00C9A7);
  static const darkPurple = Color(0xFF5035B8);
  static const teal = Color(0xFF00B8A0);
  static const accent = Color(0xFFFF6B9D);
  static const softBlue = Color(0xFF7DD3FC);
  static const paleBlue = Color(0xFFBAE6FD);
  static const lavender = Color(0xFFA78BFA);
  static const white = Color(0xFFFFFFFF);
  static const lightGray = Color(0xFFF5F7FA);
  static const cardBg = Color(0xFFFFFFFF);
  static const border = Color(0xFFE5E8ED);
  static const textPrimary = Color(0xFF1A1D29);
  static const textSecondary = Color(0xFF6B7280);
  static const textTertiary = Color(0xFF9CA3AF);
}

class ReminderSettingsScreen extends StatefulWidget {
  final bool isDarkMode;

  const ReminderSettingsScreen({super.key, required this.isDarkMode});

  @override
  State<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends State<ReminderSettingsScreen> {
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  
  bool _remindersEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  Set<int> _selectedDays = {1, 2, 3, 4, 5, 6, 7}; // Monday to Sunday
  
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _remindersEnabled = prefs.getBool('reminders_enabled') ?? false;
      
      final hour = prefs.getInt('reminder_hour') ?? 9;
      final minute = prefs.getInt('reminder_minute') ?? 0;
      _reminderTime = TimeOfDay(hour: hour, minute: minute);
      
      final daysString = prefs.getString('reminder_days') ?? '1,2,3,4,5,6,7';
      _selectedDays = daysString.split(',').map((e) => int.parse(e)).toSet();
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reminders_enabled', _remindersEnabled);
    await prefs.setInt('reminder_hour', _reminderTime.hour);
    await prefs.setInt('reminder_minute', _reminderTime.minute);
    await prefs.setString('reminder_days', _selectedDays.join(','));
    
    if (_remindersEnabled) {
      await _scheduleReminders();
    } else {
      await _cancelReminders();
    }
  }

  Future<void> _scheduleReminders() async {
    // Cancel existing reminders first
    await _cancelReminders();
    
    // Schedule for each selected day
    for (final day in _selectedDays) {
      await _scheduleReminderForDay(day);
    }
    
    debugPrint('✅ Reminders scheduled for days: $_selectedDays at ${_reminderTime.format(context)}');
  }

  Future<void> _scheduleReminderForDay(int weekday) async {
    final now = tz.TZDateTime.now(tz.local);
    
    // Calculate next occurrence of this weekday at the specified time
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      _reminderTime.hour,
      _reminderTime.minute,
    );
    
    // Adjust to the target weekday
    while (scheduledDate.weekday != weekday || scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    
    const androidDetails = AndroidNotificationDetails(
      'breathing_reminders',
      'Breathing Reminders',
      channelDescription: 'Daily reminders to practice breathing exercises',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _notifications.zonedSchedule(
      weekday, // Use weekday as notification ID
      'Time to Breathe 🌬️',
      'Take a moment for yourself. Start your breathing session now.',
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  Future<void> _cancelReminders() async {
    // Cancel all 7 possible day reminders
    for (int i = 1; i <= 7; i++) {
      await _notifications.cancel(i);
    }
    debugPrint('🔕 All reminders cancelled');
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.mintGreen,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null && picked != _reminderTime) {
      setState(() {
        _reminderTime = picked;
      });
      await _saveSettings();
    }
  }

  void _toggleDay(int day) {
    setState(() {
      if (_selectedDays.contains(day)) {
        if (_selectedDays.length > 1) {
          _selectedDays.remove(day);
        }
      } else {
        _selectedDays.add(day);
      }
    });
    _saveSettings();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = widget.isDarkMode ? const Color(0xFF1A1625) : AppColors.lightGray;
    final cardColor = widget.isDarkMode ? const Color(0xFF2A2438) : AppColors.cardBg;
    final textColor = widget.isDarkMode ? Colors.white : AppColors.textPrimary;
    final subtitleColor = widget.isDarkMode ? Colors.white70 : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Reminder Settings',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Enable/Disable Switch
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: widget.isDarkMode 
                    ? Colors.white.withValues(alpha: 0.1)
                    : AppColors.border,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: widget.isDarkMode ? 0.3 : 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.mintGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.notifications_active_rounded,
                    color: AppColors.mintGreen,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Reminders',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Get reminded to breathe',
                        style: TextStyle(
                          fontSize: 14,
                          color: subtitleColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _remindersEnabled,
                  activeThumbColor: AppColors.mintGreen,
                  onChanged: (value) {
                    setState(() {
                      _remindersEnabled = value;
                    });
                    _saveSettings();
                  },
                ),
              ],
            ),
          ),
          
          if (_remindersEnabled) ...[
            const SizedBox(height: 24),
            
            // Time Picker
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: widget.isDarkMode 
                      ? Colors.white.withValues(alpha: 0.1)
                      : AppColors.border,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: widget.isDarkMode ? 0.3 : 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        color: AppColors.purple,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Reminder Time',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _selectTime,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      decoration: BoxDecoration(
                        color: widget.isDarkMode 
                            ? Colors.white.withValues(alpha: 0.05)
                            : AppColors.lightGray,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _reminderTime.format(context),
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: AppColors.mintGreen,
                            ),
                          ),
                          Icon(
                            Icons.edit_rounded,
                            color: AppColors.mintGreen,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Days Selection
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: widget.isDarkMode 
                      ? Colors.white.withValues(alpha: 0.1)
                      : AppColors.border,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: widget.isDarkMode ? 0.3 : 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        color: AppColors.accent,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Reminder Days',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _DayButton(
                        label: 'Mon',
                        isSelected: _selectedDays.contains(1),
                        onTap: () => _toggleDay(1),
                        isDarkMode: widget.isDarkMode,
                      ),
                      _DayButton(
                        label: 'Tue',
                        isSelected: _selectedDays.contains(2),
                        onTap: () => _toggleDay(2),
                        isDarkMode: widget.isDarkMode,
                      ),
                      _DayButton(
                        label: 'Wed',
                        isSelected: _selectedDays.contains(3),
                        onTap: () => _toggleDay(3),
                        isDarkMode: widget.isDarkMode,
                      ),
                      _DayButton(
                        label: 'Thu',
                        isSelected: _selectedDays.contains(4),
                        onTap: () => _toggleDay(4),
                        isDarkMode: widget.isDarkMode,
                      ),
                      _DayButton(
                        label: 'Fri',
                        isSelected: _selectedDays.contains(5),
                        onTap: () => _toggleDay(5),
                        isDarkMode: widget.isDarkMode,
                      ),
                      _DayButton(
                        label: 'Sat',
                        isSelected: _selectedDays.contains(6),
                        onTap: () => _toggleDay(6),
                        isDarkMode: widget.isDarkMode,
                      ),
                      _DayButton(
                        label: 'Sun',
                        isSelected: _selectedDays.contains(7),
                        onTap: () => _toggleDay(7),
                        isDarkMode: widget.isDarkMode,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select at least one day',
                    style: TextStyle(
                      fontSize: 13,
                      color: subtitleColor,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Info Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.softBlue.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.softBlue.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.softBlue,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'You\'ll receive a notification at the selected time on the chosen days to remind you to practice breathing.',
                      style: TextStyle(
                        fontSize: 14,
                        color: widget.isDarkMode ? Colors.white70 : AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DayButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDarkMode;

  const _DayButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: isSelected 
              ? AppColors.mintGreen 
              : (isDarkMode ? Colors.white.withValues(alpha: 0.05) : AppColors.lightGray),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected 
                ? AppColors.mintGreen 
                : (isDarkMode ? Colors.white.withValues(alpha: 0.1) : AppColors.border),
            width: 2,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isSelected 
                  ? Colors.white 
                  : (isDarkMode ? Colors.white : AppColors.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}