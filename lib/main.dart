import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:flutter/services.dart';
import 'package:torch_light/torch_light.dart';
import 'package:file_picker/file_picker.dart';
import 'package:vibration/vibration.dart';
// import 'package:in_app_purchase/in_app_purchase.dart';
import 'progress_screen.dart';
import 'donation_screen.dart';
import 'about_screen.dart';
import 'dart:convert';
import 'reminder_settings_screen.dart';

import 'services/update_service.dart';
import 'services/rate_app_service.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();
  
  // ✅ Hide error overlay flashes
  ErrorWidget.builder = (details) => Container(
    color: Colors.white,
    child: const SizedBox.shrink(),
  );

  WidgetsFlutterBinding.ensureInitialized();
  
  tzdata.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
  
  final FlutterLocalNotificationsPlugin notifications = FlutterLocalNotificationsPlugin();
  const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );
  const InitializationSettings initSettings = InitializationSettings(
    android: androidSettings,
    iOS: iosSettings,
  );
  await notifications.initialize(initSettings);
  
  runApp(const BreathifyApp());








}
















// High Contrast Color Palette with White Background
class AppColors {
  // Primary colors - vibrant and contrasting
  static const purple = Color(0xFF6B4CE6); // Deep vibrant purple for left lung
  static const mintGreen = Color(0xFF00C9A7); // Bright mint green for right lung
  
  // Supporting colors - bold and clear
  static const darkPurple = Color(0xFF5035B8);
  static const teal = Color(0xFF00B8A0);
  static const accent = Color(0xFFFF6B9D); // Pink accent for highlights
  static const softBlue = Color(0xFF7DD3FC); // Light blue for charts
  static const paleBlue = Color(0xFFBAE6FD); // Very light blue
  static const lavender = Color(0xFFA78BFA); // Light purple for charts
  
  // Backgrounds
  static const white = Color(0xFFFFFFFF);
  static const lightGray = Color(0xFFF5F7FA);
  static const cardBg = Color(0xFFFFFFFF);
  static const border = Color(0xFFE5E8ED);
  
  // Text
  static const textPrimary = Color(0xFF1A1D29);
  static const textSecondary = Color(0xFF6B7280);
  static const textTertiary = Color(0xFF9CA3AF);
}

// Breathing Program Model
class BreathingProgram {
  final String id;
  final String name;
  final String description;
  final String benefits;
  final IconData icon;
  final List<Color> gradient;
  final String imagePath;
  int inhale;
  int hold;
  int exhale;
  int rest;

  BreathingProgram({
    required this.id,
    required this.name,
    required this.description,
    required this.benefits,
    required this.icon,
    required this.gradient,
    required this.imagePath,
    required this.inhale,
    required this.hold,
    required this.exhale,
    required this.rest,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'inhale': inhale,
    'hold': hold,
    'exhale': exhale,
    'rest': rest,
  };

  factory BreathingProgram.fromJson(Map<String, dynamic> json, BreathingProgram template) {
    return BreathingProgram(
      id: template.id,
      name: template.name,
      description: template.description,
      benefits: template.benefits,
      icon: template.icon,
      gradient: template.gradient,
      imagePath: template.imagePath,
      inhale: json['inhale'] ?? template.inhale,
      hold: json['hold'] ?? template.hold,
      exhale: json['exhale'] ?? template.exhale,
      rest: json['rest'] ?? template.rest,
    );
  }
}

// Updated Programs with new color scheme
final List<BreathingProgram> defaultPrograms = [
  BreathingProgram(
    id: 'stress',
    name: 'Stress Relief',
    description: 'Box breathing to reduce anxiety',
    benefits: 'Also known as "Box Breathing" or "Square Breathing," this technique is used by Navy SEALs and athletes to stay calm under pressure. The equal 4-second intervals create a meditative rhythm that balances your nervous system, reduces cortisol levels, and brings immediate clarity during stressful moments.',
    icon: Icons.self_improvement,
    gradient: [AppColors.lavender, AppColors.purple],
    imagePath: 'assets/stress.jpg',
    inhale: 4,
    hold: 4,
    exhale: 4,
    rest: 2,
  ),
  BreathingProgram(
    id: 'focus',
    name: 'Focus',
    description: 'Energize your mind for concentration',
    benefits: 'This balanced breathing pattern increases oxygen flow to your brain, enhancing mental clarity and cognitive performance. With minimal holds, it maintains a steady rhythm that keeps you alert without overstimulation. Ideal before important meetings, studying, or creative work when you need sustained mental energy.',
    icon: Icons.center_focus_strong,
    gradient: [AppColors.softBlue, AppColors.paleBlue],
    imagePath: 'assets/focus.jpg',
    inhale: 4,
    hold: 0,
    exhale: 5,
    rest: 1,
  ),
  BreathingProgram(
    id: 'performance',
    name: 'Performance',
    description: 'Power breathing for peak states',
    benefits: 'Extended breathing cycles with 6-second holds increase lung capacity, improve oxygen utilization, and build respiratory endurance. This advanced technique is perfect for athletes, public speakers, or anyone preparing for high-performance situations. Regular practice strengthens your diaphragm and enhances overall cardiovascular efficiency.',
    icon: Icons.fitness_center,
    gradient: [AppColors.mintGreen, AppColors.softBlue],
    imagePath: 'assets/performance.jpg',
    inhale: 6,
    hold: 6,
    exhale: 6,
    rest: 2,
  ),
  BreathingProgram(
    id: 'pregnancy',
    name: 'Pregnancy',
    description: 'Gentle breathing for expectant mothers',
    benefits: 'Specially designed gentle breathing that is safe and effective during pregnancy. Short, comfortable cycles with minimal holds reduce stress on the body while promoting relaxation for both mother and baby. The slightly longer exhale helps manage discomfort and anxiety. Always consult your healthcare provider before starting any breathing practice.',
    icon: Icons.pregnant_woman,
    gradient: [AppColors.paleBlue, AppColors.lavender],
    imagePath: 'assets/pregnancy.jpg',
    inhale: 3,
    hold: 1,
    exhale: 4,
    rest: 2,
  ),
  BreathingProgram(
    id: 'sleep',
    name: 'Sleep',
    description: 'Calm your mind for restful sleep',
    benefits: 'This slow-paced breathing pattern activates your parasympathetic nervous system, reducing heart rate and promoting deep relaxation. The extended exhale (6 seconds) triggers the relaxation response, helping you transition smoothly into sleep. Perfect for bedtime or whenever you need to unwind after a stressful day.',
    icon: Icons.nightlight_round,
    gradient: [AppColors.purple, AppColors.softBlue],
    imagePath: 'assets/sleep.jpg',
    inhale: 4,
    hold: 2,
    exhale: 6,
    rest: 2,
  ),
];

class BreathifyApp extends StatelessWidget {
  const BreathifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Breathify',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.light(
          primary: AppColors.mintGreen,
          secondary: AppColors.purple,
          surface: AppColors.cardBg,
          background: AppColors.white,
        ),
        scaffoldBackgroundColor: AppColors.white,
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: 1.2,
          ),
          headlineMedium: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
            height: 1.5,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.textTertiary,
          ),
        ),
      ),
      home: const MainNavigationScreen(),
    );
  }
}

// Main Navigation Screen with Bottom Tabs
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  final AudioPlayer _tabSoundPlayer = AudioPlayer();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  bool _isDarkMode = false;

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _fadeController.forward();


   _checkForUpdates();
  _checkRateDialog();
  }
Future<void> _checkForUpdates() async {
  // Wait for UI to load first
  await Future.delayed(const Duration(seconds: 2));
  
  if (mounted) {
    await UpdateService.checkForUpdate(context);
  }
}

Future<void> _checkRateDialog() async {
  final rateService = RateAppService();
  
  if (mounted) {
    await rateService.checkAndShowRateDialog(context);
  }
}






  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('isDarkMode') ?? false;
      _updateScreens();
    });
  }





  void _updateScreens() {
    _screens = [
      HomeScreen(
        isDarkMode: _isDarkMode,
        onThemeToggle: _toggleTheme,
      ),
      ProgressScreen(isDarkMode: _isDarkMode),
      DonationScreen(isDarkMode: _isDarkMode),
      AboutScreen(isDarkMode: _isDarkMode),
    ];
  }

  Future<void> _toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = !_isDarkMode;
      _updateScreens();
    });
    await prefs.setBool('isDarkMode', _isDarkMode);
    HapticFeedback.lightImpact();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _tabSoundPlayer.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;
    
    // Play subtle tab switch sound
    _playTabSound();
    
    // Fade out, change tab, fade in
    _fadeController.reverse().then((_) {
      setState(() {
        _currentIndex = index;
      });
      _fadeController.forward();
    });
    
    // Gentle haptic feedback
    HapticFeedback.lightImpact();
  }

  Future<void> _playTabSound() async {
    try {
      await _tabSoundPlayer.stop();
      await _tabSoundPlayer.setVolume(0.3);
      await _tabSoundPlayer.play(AssetSource('sounds/tab_switch.mp3'));
    } catch (e) {
      debugPrint('Tab sound error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final navBarColor = _isDarkMode ? const Color(0xFF2A2438) : AppColors.white;
    final navBorderColor = _isDarkMode 
        ? Colors.white.withValues(alpha: 0.1)
        : AppColors.border;
    
    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: _screens[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: navBarColor,
          border: Border(
            top: BorderSide(
              color: navBorderColor,
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _isDarkMode ? 0.3 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.home_rounded, 'Home'),
                _buildNavItem(1, Icons.bar_chart_rounded, 'Progress'),
                _buildNavItem(2, Icons.favorite_rounded, 'Donate'),
                _buildNavItem(3, Icons.info_rounded, 'About'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => _onTabTapped(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 50),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppColors.mintGreen.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.mintGreen : AppColors.textTertiary,
              size: 26,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? AppColors.mintGreen : AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Home Screen (Breathing Programs)
class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onThemeToggle;
  
  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// class _HomeScreenState extends State<HomeScreen> {
//   final AudioPlayer _programSoundPlayer = AudioPlayer();

//   void _handleProgramTap(BreathingProgram program) async {
//     _playProgramSound();
//     HapticFeedback.mediumImpact();
    
//     Navigator.push(
//       context,
//       PageRouteBuilder(
//         pageBuilder: (context, animation, secondaryAnimation) => 
//           ProgramInfoScreen(program: program),
//         transitionsBuilder: (context, animation, secondaryAnimation, child) {
//           const begin = Offset(1.0, 0.0);
//           const end = Offset.zero;
//           const curve = Curves.easeInOutCubic;
//           var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
//           return SlideTransition(
//             position: animation.drive(tween),
//             child: FadeTransition(
//               opacity: animation,
//               child: child,
//             ),
//           );
//         },
//         transitionDuration: const Duration(milliseconds: 400),
//       ),
//     );
//   }

//   Future<void> _playProgramSound() async {
//     try {
//       await _programSoundPlayer.stop();
//       await _programSoundPlayer.setVolume(0.4);
//       await _programSoundPlayer.play(AssetSource('sounds/program_select.mp3'));
//     } catch (e) {
//       debugPrint('Program sound error: $e');
//     }
//   }

//   @override
//   void dispose() {
//     _programSoundPlayer.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final backgroundColor = widget.isDarkMode ? const Color(0xFF1A1625) : AppColors.lightGray;
//     final cardColor = widget.isDarkMode ? const Color(0xFF2A2438) : Colors.white;
//     final textColor = widget.isDarkMode ? Colors.white : AppColors.textPrimary;
//     final subtitleColor = widget.isDarkMode ? Colors.white70 : AppColors.textSecondary;
    
//     return Container(
//       color: backgroundColor,
//       child: SafeArea(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Padding(
//               padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Stylish Breathify Title
//                         ShaderMask(
//                           shaderCallback: (bounds) => LinearGradient(
//                             colors: [AppColors.purple, AppColors.mintGreen],
//                           ).createShader(bounds),
//                           child: const Text(
//                             'Breathify',
//                             style: TextStyle(
//                               fontSize: 40,
//                               fontWeight: FontWeight.w800,
//                               letterSpacing: 1.5,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           'Find your calm',
//                           style: Theme.of(context).textTheme.bodyLarge?.copyWith(
//                             color: subtitleColor,
//                             fontSize: 16,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   // Theme Toggle Button
//                   Container(
//                     decoration: BoxDecoration(
//                       color: cardColor,
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(
//                         color: widget.isDarkMode 
//                             ? Colors.white.withValues(alpha: 0.2)
//                             : AppColors.border,
//                         width: 1,
//                       ),
//                     ),
//                     child: IconButton(
//                       icon: Icon(
//                         widget.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
//                         color: widget.isDarkMode ? Colors.amber : AppColors.purple,
//                       ),
//                       onPressed: widget.onThemeToggle,
//                       tooltip: widget.isDarkMode ? 'Light Mode' : 'Dark Mode',
//                     ),
//                   ),
//                 ],
//               ),
//             ),
            





// const SizedBox(width: 8),
// Container(
//   decoration: BoxDecoration(
//     color: cardColor,
//     borderRadius: BorderRadius.circular(12),
//     border: Border.all(
//       color: widget.isDarkMode 
//           ? Colors.white.withValues(alpha: 0.2)
//           : AppColors.border,
//       width: 1,
//     ),
//   ),
//   child: IconButton(
//     icon: Icon(
//       Icons.notifications_rounded,
//       color: AppColors.mintGreen,
//     ),
//     onPressed: () {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (context) => ReminderSettingsScreen(
//             isDarkMode: widget.isDarkMode,
//           ),
//         ),
//       );
//     },
//     tooltip: 'Reminder Settings',
//   ),
// ),








//             Expanded(
//               child: ListView.builder(
//                 padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
//                 itemCount: defaultPrograms.length,
//                 itemBuilder: (context, index) {
//                   final program = defaultPrograms[index];
//                   return ProgramCard(
//                     program: program,
//                     onTap: () => _handleProgramTap(program),
//                     delay: index * 100,
//                     isDarkMode: widget.isDarkMode,
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

















// -----------------------------------------------------------------------------------------------------------------------------------


class _HomeScreenState extends State<HomeScreen> {
  final AudioPlayer _programSoundPlayer = AudioPlayer();

  void _handleProgramTap(BreathingProgram program) async {
    _playProgramSound();
    HapticFeedback.mediumImpact();
    
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => 
          ProgramInfoScreen(program: program),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;
          var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          return SlideTransition(
            position: animation.drive(tween),
            child: FadeTransition(
              opacity: animation,
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  Future<void> _playProgramSound() async {
    try {
      await _programSoundPlayer.stop();
      await _programSoundPlayer.setVolume(0.4);
      await _programSoundPlayer.play(AssetSource('sounds/program_select.mp3'));
    } catch (e) {
      debugPrint('Program sound error: $e');
    }
  }

  @override
  void dispose() {
    _programSoundPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = widget.isDarkMode ? const Color(0xFF1A1625) : AppColors.lightGray;
    final cardColor = widget.isDarkMode ? const Color(0xFF2A2438) : Colors.white;
    final textColor = widget.isDarkMode ? Colors.white : AppColors.textPrimary;
    final subtitleColor = widget.isDarkMode ? Colors.white70 : AppColors.textSecondary;
    
    return Container(
      color: backgroundColor,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Stylish Breathify Title
                        ShaderMask(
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
                        const SizedBox(height: 4),
                        Text(
                          'Find your calm',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: subtitleColor,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Reminder Settings Button
                  Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: widget.isDarkMode 
                            ? Colors.white.withValues(alpha: 0.2)
                            : AppColors.border,
                        width: 1,
                      ),
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.notifications_rounded,
                        color: AppColors.mintGreen,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReminderSettingsScreen(
                              isDarkMode: widget.isDarkMode,
                            ),
                          ),
                        );
                      },
                      tooltip: 'Reminder Settings',
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Theme Toggle Button
                  Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: widget.isDarkMode 
                            ? Colors.white.withValues(alpha: 0.2)
                            : AppColors.border,
                        width: 1,
                      ),
                    ),
                    child: IconButton(
                      icon: Icon(
                        widget.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                        color: widget.isDarkMode ? Colors.amber : AppColors.purple,
                      ),
                      onPressed: widget.onThemeToggle,
                      tooltip: widget.isDarkMode ? 'Light Mode' : 'Dark Mode',
                    ),
                  ),
                ],
              ),
            ),
            
            // Rest of your ListView with breathing programs goes here
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                itemCount: defaultPrograms.length,
                itemBuilder: (context, index) {
                  final program = defaultPrograms[index];
                  return ProgramCard(
                    program: program,
                    onTap: () => _handleProgramTap(program),
                    delay: index * 100,
                    isDarkMode: widget.isDarkMode,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}









class ProgramCard extends StatefulWidget {
  final BreathingProgram program;
  final VoidCallback onTap;
  final int delay;
  final bool isDarkMode;

  const ProgramCard({
    super.key,
    required this.program,
    required this.onTap,
    this.delay = 0,
    this.isDarkMode = false,
  });

  @override
  State<ProgramCard> createState() => _ProgramCardState();
}

class _ProgramCardState extends State<ProgramCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) {
        setState(() => _isVisible = true);
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cardBgColor = widget.isDarkMode ? const Color(0xFF2A2438) : Colors.white;
    final textPrimaryColor = widget.isDarkMode ? Colors.white : AppColors.textPrimary;
    final textSecondaryColor = widget.isDarkMode ? Colors.white70 : AppColors.textSecondary;
    final borderColor = widget.isDarkMode 
        ? widget.program.gradient[0].withValues(alpha: 0.3)
        : widget.program.gradient[0].withValues(alpha: 0.2);
    
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: GestureDetector(
              onTap: widget.onTap,
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                height: 145,
                decoration: BoxDecoration(
                  color: cardBgColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: borderColor,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.program.gradient[0].withValues(alpha: 0.15),
                      blurRadius: 20,
                      spreadRadius: 0,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Gradient accent on left edge
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: 6,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: widget.program.gradient,
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(22),
                            bottomLeft: Radius.circular(22),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: widget.program.gradient,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              widget.program.icon,
                              size: 32,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  widget.program.name,
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: textPrimaryColor,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  widget.program.description,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: textSecondaryColor,
                                    height: 1.3,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${widget.program.inhale}s • ${widget.program.hold}s • ${widget.program.exhale}s',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: widget.program.gradient[0],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 18,
                            color: AppColors.textTertiary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Continue with ProgramInfoScreen and BreathingCoachScreen...
// [Due to length, I'll continue in the next part]

// Program Info Screen
class ProgramInfoScreen extends StatelessWidget {
  final BreathingProgram program;

  const ProgramInfoScreen({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: program.gradient,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.tune_rounded, color: Colors.white),
                      onPressed: () async {
                        showDialog(
                          context: context,
                          builder: (context) => CustomizeDialog(
                            program: program,
                            initialCycles: 5,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          program.icon,
                          size: 48,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        program.name,
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        program.description,
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white.withValues(alpha: 0.9),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildPhaseInfo('Inhale', '${program.inhale}s', Icons.arrow_upward_rounded),
                            _buildPhaseInfo('Hold', '${program.hold}s', Icons.pause_rounded),
                            _buildPhaseInfo('Exhale', '${program.exhale}s', Icons.arrow_downward_rounded),
                            _buildPhaseInfo('Rest', '${program.rest}s', Icons.refresh_rounded),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'Why it works',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        program.benefits,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withValues(alpha: 0.85),
                          height: 1.7,
                        ),
                      ),
                      const SizedBox(height: 48),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: () async {
                      final newCycles = await showDialog<int>(
                        context: context,
                        builder: (context) => CustomizeDialog(
                          program: program,
                          initialCycles: 5,
                        ),
                      );

                      if (context.mounted) {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) =>
                                BreathingCoachScreen(
                              program: program,
                              totalCycles: newCycles ?? 5,
                            ),
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              return FadeTransition(
                                opacity: animation,
                                child: child,
                              );
                            },
                            transitionDuration: const Duration(milliseconds: 300),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: program.gradient[1],
                      elevation: 8,
                      shadowColor: Colors.black38,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.play_arrow_rounded, size: 32),
                        SizedBox(width: 12),
                        Text(
                          'Start Session',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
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

  Widget _buildPhaseInfo(String label, String duration, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 8),
        Text(
          duration,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

// Customize Dialog
class CustomizeDialog extends StatefulWidget {
  final BreathingProgram program;
  final int initialCycles;

  const CustomizeDialog({
    super.key,
    required this.program,
    this.initialCycles = 5,
  });

  @override
  State<CustomizeDialog> createState() => _CustomizeDialogState();
}

class _CustomizeDialogState extends State<CustomizeDialog> {
  late int inhale;
  late int hold;
  late int exhale;
  late int rest;
  late int cycles;

  @override
  void initState() {
    super.initState();
    inhale = widget.program.inhale;
    hold = widget.program.hold;
    exhale = widget.program.exhale;
    rest = widget.program.rest;
    cycles = widget.initialCycles;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      title: Row(
        children: [
          Icon(Icons.tune_rounded, color: widget.program.gradient[0]),
          const SizedBox(width: 12),
          const Expanded(
            child: Text('Customize Pattern', style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: widget.program.gradient[0].withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: widget.program.gradient[0].withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.repeat_rounded,
                            size: 20, color: widget.program.gradient[0]),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Number of Cycles',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Total breathing cycles',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: widget.program.gradient[0],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$cycles',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: cycles.toDouble(),
                      min: 1,
                      max: 20,
                      divisions: 19,
                      activeColor: widget.program.gradient[0],
                      inactiveColor:
                          widget.program.gradient[0].withValues(alpha: 0.3),
                      onChanged: (val) => setState(() => cycles = val.round()),
                    ),
                    Text(
                      'Approx. ${_calculateDuration()} minutes',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Breathing Pattern',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _buildPhaseSlider('Inhale', inhale,
                  (val) => setState(() => inhale = val)),
              _buildPhaseSlider(
                  'Hold', hold, (val) => setState(() => hold = val)),
              _buildPhaseSlider('Exhale', exhale,
                  (val) => setState(() => exhale = val)),
              _buildPhaseSlider(
                  'Rest', rest, (val) => setState(() => rest = val)),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            setState(() {
              final defaultProgram = defaultPrograms
                  .firstWhere((p) => p.id == widget.program.id);
              inhale = defaultProgram.inhale;
              hold = defaultProgram.hold;
              exhale = defaultProgram.exhale;
              rest = defaultProgram.rest;
              cycles = 5;
            });
          },
          child: const Text('Reset'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.program.inhale = inhale;
            widget.program.hold = hold;
            widget.program.exhale = exhale;
            widget.program.rest = rest;
            Navigator.pop(context, cycles);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.program.gradient[0],
          ),
          child:
              const Text('Save', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  String _calculateDuration() {
    final secondsPerCycle = inhale + hold + exhale + rest;
    final totalSeconds = secondsPerCycle * cycles;
    final minutes = (totalSeconds / 60).toStringAsFixed(1);
    return minutes;
  }

  Widget _buildPhaseSlider(
      String label, int value, Function(int) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            Text('${value}s',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: widget.program.gradient[0])),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: 0,
          max: 10,
          divisions: 10,
          activeColor: widget.program.gradient[0],
          onChanged: (val) => onChanged(val.round()),
        ),
      ],
    );
  }
}

// BreathingCoachScreen - I'll include the complete implementation
// [Continuing with your existing BreathingCoachScreen code with updated colors]
class BreathingCoachScreen extends StatefulWidget {
  final BreathingProgram program;
  final int totalCycles;

  const BreathingCoachScreen({
    super.key,
    required this.program,
    this.totalCycles = 5,
  });

  @override
  State<BreathingCoachScreen> createState() => _BreathingCoachScreenState();
}

class _BreathingCoachScreenState extends State<BreathingCoachScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  Timer? _phaseTimer;
  Timer? _countdownTimer;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioPlayer _backgroundPlayer = AudioPlayer();

  String _currentPhase = 'Inhale';
  int _countdown = 0;
  bool _isSessionActive = false;
  bool _isPaused = false;
  int _cycleCount = 0;
  int _totalCycles = 5;
  int _completedBreaths = 0;

  String _backgroundSound = 'none';
  double _backgroundVolume = 0.5;
  double _instructionVolume = 0.7;
  String? _customSoundPath;

  bool _enableVibration = true;
  bool _enableFlashlight = false;

  int _vibrationInhale = 100;
  int _vibrationHold = 50;
  int _vibrationExhale = 100;
  int _vibrationRest = 50;

  double _guideScale = 0.5;
  Timer? _guideTimer;

  @override
  void initState() {
    super.initState();

    _totalCycles = widget.totalCycles;

    _controller = AnimationController(
      duration: Duration(seconds: widget.program.inhale),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _loadSoundPreferences();
    _configureAudioPlayers();
  }

  Future<void> _configureAudioPlayers() async {
    try {
      await _audioPlayer.setAudioContext(
        AudioContext(
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: {
              AVAudioSessionOptions.mixWithOthers,
            },
          ),
          android: AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: true,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.none,
          ),
        ),
      );

      await _backgroundPlayer.setAudioContext(
        AudioContext(
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: {
              AVAudioSessionOptions.mixWithOthers,
            },
          ),
          android: AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: true,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.none,
          ),
        ),
      );

      debugPrint('✅ Audio players configured');
    } catch (e) {
      debugPrint('⚠️ Audio context error: $e');
    }
  }

  Future<void> _loadSoundPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _backgroundSound = prefs.getString('background_sound') ?? 'none';
      _backgroundVolume = prefs.getDouble('background_volume') ?? 0.5;
      _instructionVolume = prefs.getDouble('instruction_volume') ?? 0.7;
      _customSoundPath = prefs.getString('custom_sound_path');
      _enableVibration = prefs.getBool('enable_vibration') ?? true;
      _enableFlashlight = prefs.getBool('enable_flashlight') ?? false;

      _vibrationInhale = prefs.getInt('vibration_inhale') ?? 100;
      _vibrationHold = prefs.getInt('vibration_hold') ?? 50;
      _vibrationExhale = prefs.getInt('vibration_exhale') ?? 100;
      _vibrationRest = prefs.getInt('vibration_rest') ?? 50;
    });
  }

  Future<void> _saveSoundPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('background_sound', _backgroundSound);
    await prefs.setDouble('background_volume', _backgroundVolume);
    await prefs.setDouble('instruction_volume', _instructionVolume);
    if (_customSoundPath != null) {
      await prefs.setString('custom_sound_path', _customSoundPath!);
    }
    await prefs.setBool('enable_vibration', _enableVibration);
    await prefs.setBool('enable_flashlight', _enableFlashlight);

    await prefs.setInt('vibration_inhale', _vibrationInhale);
    await prefs.setInt('vibration_hold', _vibrationHold);
    await prefs.setInt('vibration_exhale', _vibrationExhale);
    await prefs.setInt('vibration_rest', _vibrationRest);
  }

  @override
  void dispose() {
    _controller.dispose();
    _phaseTimer?.cancel();
    _countdownTimer?.cancel();
    _guideTimer?.cancel();
    _audioPlayer.dispose();
    _backgroundPlayer.dispose();
    super.dispose();
  }

  Future<void> _triggerHaptic(String phase) async {
    if (widget.program.id != 'sleep') {
      return;
    }

    if (!_enableVibration) {
      return;
    }

    int duration = 50;
    switch (phase) {
      case 'Inhale':
        duration = _vibrationInhale;
        break;
      case 'Hold':
        duration = _vibrationHold;
        break;
      case 'Exhale':
        duration = _vibrationExhale;
        break;
      case 'Rest':
        duration = _vibrationRest;
        break;
    }

    if (duration <= 0) {
      return;
    }

    try {
      bool? hasVibrator = await Vibration.hasVibrator();

      if (hasVibrator == true) {
        bool? hasCustom = await Vibration.hasCustomVibrationsSupport();

        if (hasCustom == true) {
          await Vibration.vibrate(duration: duration);
        } else {
          await Vibration.vibrate();
        }
      } else {
        await HapticFeedback.heavyImpact();
      }
    } catch (e) {
      try {
        await HapticFeedback.heavyImpact();
      } catch (e2) {
        debugPrint('❌ All vibration methods failed: $e2');
      }
    }
  }

  Future<void> _toggleFlashlight(bool on) async {
    if (!_enableFlashlight || widget.program.id != 'sleep') {
      return;
    }

    try {
      if (on) {
        await TorchLight.enableTorch();
      } else {
        await TorchLight.disableTorch();
      }
    } catch (e) {
      debugPrint('⚠️ Flashlight not available: $e');
    }
  }

  void _startSession() {
    setState(() {
      _isSessionActive = true;
      _isPaused = false;
      _cycleCount = 0;
      _completedBreaths = 0;
    });

    _startBreathingCycle();

    if (_backgroundSound != 'none') {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (_isSessionActive) {
          _startBackgroundSound();
        }
      });
    }
  }

  void _startBackgroundSound() async {
    try {
      await _backgroundPlayer.stop();
      await _backgroundPlayer.setVolume(_backgroundVolume);
      await _backgroundPlayer.setReleaseMode(ReleaseMode.loop);

      if (_backgroundSound == 'custom' && _customSoundPath != null) {
        _backgroundPlayer.play(DeviceFileSource(_customSoundPath!));
      } else {
        final soundPath = 'sounds/$_backgroundSound.mp3';
        _backgroundPlayer.play(AssetSource(soundPath));
      }
    } catch (e) {
      debugPrint('❌ Background sound error: $e');
    }
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });

    if (_isPaused) {
      _controller.stop();
      _phaseTimer?.cancel();
      _countdownTimer?.cancel();
      _guideTimer?.cancel();
      _backgroundPlayer.pause();
    } else {
      _resumeBreathingCycle();
      _backgroundPlayer.resume();
    }
  }

  void _resumeBreathingCycle() async {
    if (_currentPhase == 'Inhale') {
      _controller.forward();
    } else if (_currentPhase == 'Exhale') {
      _controller.reverse();
    }

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPaused) {
        timer.cancel();
        return;
      }

      if (_countdown > 0) {
        setState(() {
          _countdown--;
        });
      } else {
        timer.cancel();
      }
    });

    _startGuideAnimation();
  }

  Future<void> _startBreathingCycle() async {
    if (_cycleCount >= _totalCycles) {
      _endSession();
      return;
    }

    _controller.duration = Duration(seconds: widget.program.inhale);
    await _runPhase('Inhale', widget.program.inhale, () async {
      _controller.forward(from: 0.0);
    });

    if (!_isSessionActive || _isPaused) return;

    if (widget.program.hold > 0) {
      await _runPhase('Hold', widget.program.hold, () async {});
    }

    if (!_isSessionActive || _isPaused) return;

    _controller.duration = Duration(seconds: widget.program.exhale);
    await _runPhase('Exhale', widget.program.exhale, () async {
      _controller.reverse(from: 1.0);
    });

    if (!_isSessionActive || _isPaused) return;

    if (widget.program.rest > 0) {
      await _runPhase('Rest', widget.program.rest, () async {});
    }

    if (_isSessionActive && !_isPaused) {
      setState(() {
        _completedBreaths++;
      });
    }

    _cycleCount++;

    if (_isSessionActive && !_isPaused) {
      await _startBreathingCycle();
    }
  }

  Future<void> _runPhase(
      String phase, int duration, Future<void> Function() animation) async {
    setState(() {
      _currentPhase = phase;
      _countdown = duration;
    });

    _playInstruction(phase).catchError((e) {
      debugPrint('Error playing instruction: $e');
    });

    _triggerHaptic(phase).catchError((e) {
      debugPrint('Error with haptic: $e');
    });

    if (phase == 'Inhale') {
      _toggleFlashlight(true).catchError((e) {
        debugPrint('Error with flashlight: $e');
      });
    } else if (phase == 'Exhale') {
      _toggleFlashlight(false).catchError((e) {
        debugPrint('Error with flashlight: $e');
      });
    }

    _startGuideAnimation();

    animation().catchError((e) {
      debugPrint('Error with animation: $e');
    });

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPaused) {
        timer.cancel();
        return;
      }

      setState(() {
        _countdown--;
      });

      if (_countdown <= 0) {
        timer.cancel();
      }
    });

    while (_countdown > 0) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (_isPaused) {
        while (_isPaused) {
          await Future.delayed(const Duration(milliseconds: 100));
        }
      }
    }

    await Future.delayed(const Duration(milliseconds: 100));
  }

  void _startGuideAnimation() {
    _guideTimer?.cancel();

    double targetScale = 0.5;
    if (_currentPhase == 'Inhale') {
      targetScale = 1.0;
    } else if (_currentPhase == 'Exhale') {
      targetScale = 0.5;
    } else if (_currentPhase == 'Hold') {
      targetScale = 1.0;
    } else if (_currentPhase == 'Rest') {
      targetScale = 0.5;
    }

    final startScale = _guideScale;
    final totalSteps = _countdown * 10;
    int currentStep = 0;

    _guideTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_isPaused) {
        timer.cancel();
        return;
      }

      currentStep++;
      final progress = currentStep / totalSteps;

      setState(() {
        _guideScale = startScale + (targetScale - startScale) * progress;
      });

      if (currentStep >= totalSteps) {
        timer.cancel();
      }
    });
  }

  Future<void> _playInstruction(String phase) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.setVolume(_instructionVolume);

      final soundPath = 'sounds/${phase.toLowerCase()}.mp3';
      await _audioPlayer.play(AssetSource(soundPath));
    } catch (e) {
      debugPrint('❌ Instruction sound error: $e');
    }
  }


// ADD THIS METHOD in _BreathingCoachScreenState class
// Place it after the _playInstruction method and before _endSession

Future<void> _saveProgress() async {
  if (_completedBreaths == 0) return;
  
  final prefs = await SharedPreferences.getInstance();
  final now = DateTime.now();
  final dateKey = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  
  // Calculate session duration
  final totalSeconds = _completedBreaths * (widget.program.inhale + widget.program.hold + widget.program.exhale + widget.program.rest);
  final minutes = (totalSeconds / 60).round();
  
  // Get existing data
  Map<String, dynamic> progressData = {};
  final savedData = prefs.getString('breathing_progress');
  if (savedData != null) {
    try {
      progressData = Map<String, dynamic>.from(json.decode(savedData));
    } catch (e) {
      debugPrint('Error loading progress: $e');
      progressData = {};
    }
  }
  
  // Update today's data
  if (!progressData.containsKey(dateKey)) {
    progressData[dateKey] = {
      'sessions': 0,
      'minutes': 0,
    };
  }
  
  progressData[dateKey]['sessions'] = (progressData[dateKey]['sessions'] ?? 0) + 1;
  progressData[dateKey]['minutes'] = (progressData[dateKey]['minutes'] ?? 0) + minutes;
  
  // Save back to preferences
  await prefs.setString('breathing_progress', json.encode(progressData));
  debugPrint('✅ Progress saved: $dateKey - Sessions: ${progressData[dateKey]['sessions']}, Minutes: ${progressData[dateKey]['minutes']}');
}

// REPLACE YOUR EXISTING _endSession method with this:
void _endSession() {
  // Save progress before ending
  _saveProgress();
  
  setState(() {
    _isSessionActive = false;
    _isPaused = false;
  });
  _controller.stop();
  _phaseTimer?.cancel();
  _countdownTimer?.cancel();
  _guideTimer?.cancel();
  _backgroundPlayer.stop();
  _toggleFlashlight(false);
}












  // void _endSession() {
  //   setState(() {
  //     _isSessionActive = false;
  //     _isPaused = false;
  //   });
  //   _controller.stop();
  //   _phaseTimer?.cancel();
  //   _countdownTimer?.cancel();
  //   _guideTimer?.cancel();
  //   _backgroundPlayer.stop();
  //   _toggleFlashlight(false);
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: widget.program.gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      onPressed: () {
                        if (_isSessionActive) {
                          _showExitConfirmation();
                        } else {
                          Navigator.pop(context);
                        }
                      },
                    ),
                    Text(
                      widget.program.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (!_isSessionActive || _isPaused)
                      IconButton(
                        icon: const Icon(Icons.settings_rounded, color: Colors.white),
                        onPressed: _showSoundSettings,
                      )
                    else
                      const SizedBox(width: 48),
                  ],
                ),
              ),
              const Spacer(),
              AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Container(
                    width: 300 * _scaleAnimation.value,
                    height: 300 * _scaleAnimation.value,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.3),
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _currentPhase,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (_isSessionActive)
                            Text(
                              '$_countdown',
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const Spacer(),
              if (_isSessionActive)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      Text(
                        'Breath ${_completedBreaths + 1} of $_totalCycles',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: (_completedBreaths) / _totalCycles,
                          backgroundColor: Colors.white.withValues(alpha: 0.3),
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(Colors.white),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.all(32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!_isSessionActive)
                      ElevatedButton(
                        onPressed: _startSession,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: widget.program.gradient[0],
                          padding: const EdgeInsets.symmetric(
                              horizontal: 48, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Start Session',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    if (_isSessionActive) ...[
                      FloatingActionButton(
                        onPressed: _togglePause,
                        backgroundColor: Colors.white,
                        child: Icon(
                          _isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                          color: widget.program.gradient[0],
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 24),
                      FloatingActionButton(
                        onPressed: _showExitConfirmation,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.stop_rounded,
                          color: widget.program.gradient[0],
                          size: 32,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSoundSettings() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              title: Row(
                children: [
                  Icon(Icons.music_note_rounded, color: widget.program.gradient[0]),
                  const SizedBox(width: 8),
                  const Text('Sound Settings', style: TextStyle(fontSize: 20)),
                ],
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.program.id == 'sleep') ...[
                        const Text(
                          'Sleep Mode Options',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          title: const Text('Vibration Feedback',
                              style: TextStyle(fontSize: 14)),
                          subtitle: const Text('Haptic feedback for each breath',
                              style: TextStyle(fontSize: 12)),
                          value: _enableVibration,
                          activeColor: widget.program.gradient[0],
                          onChanged: (value) {
                            setDialogState(() {
                              _enableVibration = value;
                            });
                            setState(() {
                              _enableVibration = value;
                            });
                            _saveSoundPreferences();
                          },
                        ),
                        if (_enableVibration) ...[
                          const SizedBox(height: 16),
                          const Text(
                            'Vibration Duration (ms)',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildVibrationSlider(
                            context: context,
                            label: 'Inhale',
                            icon: Icons.arrow_upward_rounded,
                            value: _vibrationInhale,
                            setDialogState: setDialogState,
                            onChanged: (value) {
                              setDialogState(
                                  () => _vibrationInhale = value.round());
                              setState(() => _vibrationInhale = value.round());
                              _saveSoundPreferences();
                            },
                          ),
                          const SizedBox(height: 8),
                          _buildVibrationSlider(
                            context: context,
                            label: 'Hold',
                            icon: Icons.pause_rounded,
                            value: _vibrationHold,
                            setDialogState: setDialogState,
                            onChanged: (value) {
                              setDialogState(
                                  () => _vibrationHold = value.round());
                              setState(() => _vibrationHold = value.round());
                              _saveSoundPreferences();
                            },
                          ),
                          const SizedBox(height: 8),
                          _buildVibrationSlider(
                            context: context,
                            label: 'Exhale',
                            icon: Icons.arrow_downward_rounded,
                            value: _vibrationExhale,
                            setDialogState: setDialogState,
                            onChanged: (value) {
                              setDialogState(
                                  () => _vibrationExhale = value.round());
                              setState(() => _vibrationExhale = value.round());
                              _saveSoundPreferences();
                            },
                          ),
                          const SizedBox(height: 8),
                          _buildVibrationSlider(
                            context: context,
                            label: 'Rest',
                            icon: Icons.bedtime_rounded,
                            value: _vibrationRest,
                            setDialogState: setDialogState,
                            onChanged: (value) {
                              setDialogState(
                                  () => _vibrationRest = value.round());
                              setState(() => _vibrationRest = value.round());
                              _saveSoundPreferences();
                            },
                          ),
                          const SizedBox(height: 12),
                        ],
                        SwitchListTile(
                          title: const Text('Flashlight Guide',
                              style: TextStyle(fontSize: 14)),
                          subtitle: const Text('Screen flash on inhale/exhale',
                              style: TextStyle(fontSize: 12)),
                          value: _enableFlashlight,
                          activeColor: widget.program.gradient[0],
                          onChanged: (value) {
                            setDialogState(() {
                              _enableFlashlight = value;
                            });
                            setState(() {
                              _enableFlashlight = value;
                            });
                            _saveSoundPreferences();
                          },
                        ),
                        const Divider(height: 32),
                      ],
                      const Text(
                        'Background Sounds',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

// REPLACE THE DropdownButton in _showSoundSettings() with this version:

Container(
  padding: const EdgeInsets.symmetric(horizontal: 12),
  decoration: BoxDecoration(
    border: Border.all(color: AppColors.textTertiary),
    borderRadius: BorderRadius.circular(12),
  ),
  child: DropdownButton<String>(
    value: _backgroundSound,
    isExpanded: true,
    underline: const SizedBox(),
    style: TextStyle(fontSize: 14, color: AppColors.textPrimary),
    dropdownColor: Colors.white, // Ensure dropdown has white background
    items: [
      DropdownMenuItem(
        value: 'none',
        child: Text('🔇 None', style: TextStyle(color: AppColors.textPrimary)),
      ),
      DropdownMenuItem(
        value: 'rain',
        child: Text('🌧️ Rain', style: TextStyle(color: AppColors.textPrimary)),
      ),
      DropdownMenuItem(
        value: 'ocean',
        child: Text('🌊 Ocean Waves', style: TextStyle(color: AppColors.textPrimary)),
      ),
      DropdownMenuItem(
        value: 'forest',
        child: Text('🌲 Forest', style: TextStyle(color: AppColors.textPrimary)),
      ),
      DropdownMenuItem(
        value: 'fire',
        child: Text('🔥 Crackling Fire', style: TextStyle(color: AppColors.textPrimary)),
      ),
      DropdownMenuItem(
        value: 'wind',
        child: Text('💨 Wind', style: TextStyle(color: AppColors.textPrimary)),
      ),
      if (_customSoundPath != null)
        DropdownMenuItem(
          value: 'custom',
          child: Text('🎵 My Sound', style: TextStyle(color: AppColors.textPrimary)),
        ),
    ],
    onChanged: (value) async {
      if (value != null) {
        setDialogState(() {
          _backgroundSound = value;
        });
        setState(() {
          _backgroundSound = value;
        });
        await _saveSoundPreferences();

        if (_isSessionActive && value != 'none') {
          _startBackgroundSound();
        } else if (value == 'none') {
          await _backgroundPlayer.stop();
        }
      }
    },
  ),
),

// ALSO FIX these Text widgets in the same dialog:
// Replace:
//   const Text('Background Sounds', ...)
// With:
// Text(
//   'Background Sounds',
//   style: TextStyle(
//     fontSize: 16,
//     fontWeight: FontWeight.bold,
//     color: AppColors.textPrimary,
//   ),
// ),

// And fix the section headers:
// Text(
//   'Sleep Mode Options',
//   style: TextStyle(
//     fontSize: 16,
//     fontWeight: FontWeight.bold,
//     color: AppColors.textPrimary,
//   ),
// ),





                      // Container(
                      //   padding: const EdgeInsets.symmetric(horizontal: 12),
                      //   decoration: BoxDecoration(
                      //     border: Border.all(color: AppColors.textTertiary),
                      //     borderRadius: BorderRadius.circular(12),
                      //   ),
                      //   child: DropdownButton<String>(
                      //     value: _backgroundSound,
                      //     isExpanded: true,
                      //     underline: const SizedBox(),
                      //     style: const TextStyle(fontSize: 14),
                      //     items: [
                      //       const DropdownMenuItem(
                      //           value: 'none', child: Text('🔇 None')),
                      //       const DropdownMenuItem(
                      //           value: 'rain', child: Text('🌧️ Rain')),
                      //       const DropdownMenuItem(
                      //           value: 'ocean', child: Text('🌊 Ocean Waves')),
                      //       const DropdownMenuItem(
                      //           value: 'forest', child: Text('🌲 Forest')),
                      //       const DropdownMenuItem(
                      //           value: 'fire',
                      //           child: Text('🔥 Crackling Fire')),
                      //       const DropdownMenuItem(
                      //           value: 'wind', child: Text('💨 Wind')),
                      //       if (_customSoundPath != null)
                      //         const DropdownMenuItem(
                      //             value: 'custom', child: Text('🎵 My Sound')),
                      //     ],
                      //     onChanged: (value) async {
                      //       if (value != null) {
                      //         setDialogState(() {
                      //           _backgroundSound = value;
                      //         });
                      //         setState(() {
                      //           _backgroundSound = value;
                      //         });
                      //         await _saveSoundPreferences();

                      //         if (_isSessionActive && value != 'none') {
                      //           _startBackgroundSound();
                      //         } else if (value == 'none') {
                      //           await _backgroundPlayer.stop();
                      //         }
                      //       }
                      //     },
                      //   ),
                      // ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          await _importCustomSound();
                          setDialogState(() {});
                          setState(() {});
                        },
                        icon: const Icon(Icons.upload_file_rounded, size: 18),
                        label: Text(
                          _customSoundPath != null
                              ? 'Change Custom Sound'
                              : 'Import Custom Sound',
                          style: const TextStyle(fontSize: 13),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: widget.program.gradient[0],
                          side: BorderSide(
                              color:
                                  widget.program.gradient[0].withValues(alpha: 0.5)),
                        ),
                      ),
                      if (_customSoundPath != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Custom sound loaded',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: widget.program.gradient[0],
                                  ),
                                ),
                              ),
                              IconButton(
                                icon:
                                    const Icon(Icons.delete_outline_rounded, size: 18),
                                onPressed: () async {
                                  await _removeCustomSound();
                                  setDialogState(() {});
                                  setState(() {});
                                },
                                color: Colors.red,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          const Icon(Icons.volume_up_rounded, size: 20),
                          const SizedBox(width: 8),
                          const Text('Background Volume',
                              style: TextStyle(fontSize: 14)),
                          const Spacer(),
                          Text(
                            '${(_backgroundVolume * 100).round()}%',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: widget.program.gradient[0],
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _backgroundVolume,
                        min: 0.0,
                        max: 1.0,
                        divisions: 20,
                        activeColor: widget.program.gradient[0],
                        onChanged: (value) {
                          setDialogState(() {
                            _backgroundVolume = value;
                          });
                          setState(() {
                            _backgroundVolume = value;
                          });
                          _backgroundPlayer.setVolume(value);
                          _saveSoundPreferences();
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.record_voice_over_rounded, size: 20),
                          const SizedBox(width: 8),
                          const Text('Instruction Volume',
                              style: TextStyle(fontSize: 14)),
                          const Spacer(),
                          Text(
                            '${(_instructionVolume * 100).round()}%',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: widget.program.gradient[0],
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _instructionVolume,
                        min: 0.0,
                        max: 1.0,
                        divisions: 20,
                        activeColor: widget.program.gradient[0],
                        onChanged: (value) {
                          setDialogState(() {
                            _instructionVolume = value;
                          });
                          setState(() {
                            _instructionVolume = value;
                          });
                          _saveSoundPreferences();
                        },
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Close'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildVibrationSlider({
    required BuildContext context,
    required String label,
    required IconData icon,
    required int value,
    required Function setDialogState,
    required Function(double) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: widget.program.gradient[0]),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontSize: 13)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: widget.program.gradient[0].withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${value}ms',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: widget.program.gradient[0],
                ),
              ),
            ),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: 0,
          max: 300,
          divisions: 30,
          activeColor: widget.program.gradient[0],
          inactiveColor: widget.program.gradient[0].withValues(alpha: 0.3),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Future<void> _importCustomSound() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _customSoundPath = result.files.single.path;
          _backgroundSound = 'custom';
        });
        await _saveSoundPreferences();
      }
    } catch (e) {
      debugPrint('Error importing sound: $e');
    }
  }

  Future<void> _removeCustomSound() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('custom_sound_path');
    setState(() {
      _customSoundPath = null;
      if (_backgroundSound == 'custom') {
        _backgroundSound = 'none';
      }
    });
    await _saveSoundPreferences();
  }

  void _showExitConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('End Session?'),
        content:
            const Text('Are you sure you want to end this breathing session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue'),
          ),
          ElevatedButton(
            onPressed: () {
              _endSession();
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.program.gradient[0],
            ),
            child: const Text('End Session',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}