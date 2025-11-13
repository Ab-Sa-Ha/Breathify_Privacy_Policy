import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:flutter/services.dart';
// import 'package:torch_light/torch_light.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart';

void main() async {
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
  
  // MobileAds.instance.initialize();
  
  runApp(const DeepBreathingApp());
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

// Default Programs - Sleep mode at the end
final List<BreathingProgram> defaultPrograms = [
  BreathingProgram(
    id: 'stress',
    name: 'Stress Relief',
    description: 'Box breathing to reduce anxiety and tension',
    benefits: 'Also known as "Box Breathing" or "Square Breathing," this technique is used by Navy SEALs and athletes to stay calm under pressure. The equal 4-second intervals create a meditative rhythm that balances your nervous system, reduces cortisol levels, and brings immediate clarity during stressful moments.',
    icon: Icons.self_improvement,
    gradient: [Color(0xFF11998e), Color(0xFF38ef7d)],
    imagePath: 'assets/stress.jpg',
    inhale: 4,
    hold: 4,
    exhale: 4,
    rest: 2,
  ),
  BreathingProgram(
    id: 'focus',
    name: 'Focus',
    description: 'Energize your mind for peak concentration',
    benefits: 'This balanced breathing pattern increases oxygen flow to your brain, enhancing mental clarity and cognitive performance. With minimal holds, it maintains a steady rhythm that keeps you alert without overstimulation. Ideal before important meetings, studying, or creative work when you need sustained mental energy.',
    icon: Icons.center_focus_strong,
    gradient: [Color(0xFFf093fb), Color(0xFFf5576c)],
    imagePath: 'assets/focus.jpg',
    inhale: 4,
    hold: 0,
    exhale: 5,
    rest: 1,
  ),
  BreathingProgram(
    id: 'performance',
    name: 'Performance',
    description: 'Power breathing for athletes and peak states',
    benefits: 'Extended breathing cycles with 6-second holds increase lung capacity, improve oxygen utilization, and build respiratory endurance. This advanced technique is perfect for athletes, public speakers, or anyone preparing for high-performance situations. Regular practice strengthens your diaphragm and enhances overall cardiovascular efficiency.',
    icon: Icons.fitness_center,
    gradient: [Color(0xFFfa709a), Color(0xFFfee140)],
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
    gradient: [Color(0xFFff6b9d), Color(0xFFffa07a)],
    imagePath: 'assets/pregnancy.jpg',
    inhale: 3,
    hold: 1,
    exhale: 4,
    rest: 2,
  ),
  BreathingProgram(
    id: 'sleep',
    name: 'Sleep',
    description: 'Calm your mind and prepare for restful sleep',
    benefits: 'This slow-paced breathing pattern activates your parasympathetic nervous system, reducing heart rate and promoting deep relaxation. The extended exhale (6 seconds) triggers the relaxation response, helping you transition smoothly into sleep. Perfect for bedtime or whenever you need to unwind after a stressful day.',
    icon: Icons.nightlight_round,
    gradient: [Color(0xFF667eea), Color(0xFF764ba2)],
    imagePath: 'assets/sleep.jpg',
    inhale: 4,
    hold: 2,
    exhale: 6,
    rest: 2,
  ),
];

class DeepBreathingApp extends StatelessWidget {
  const DeepBreathingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Breathe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFF4ECDC4),
          secondary: const Color(0xFF44A08D),
          surface: const Color(0xFF1A1A2E),
          background: const Color(0xFF0F0F1E),
          error: const Color(0xFFFF6B6B),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: -0.5,
          ),
          headlineMedium: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.white70,
            height: 1.5,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Colors.white60,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
      home: const ProgramSelectionScreen(),
    );
  }
}

// Program Selection Screen
class ProgramSelectionScreen extends StatefulWidget {
  const ProgramSelectionScreen({super.key});

  @override
  State<ProgramSelectionScreen> createState() => _ProgramSelectionScreenState();
}

class _ProgramSelectionScreenState extends State<ProgramSelectionScreen> {
  bool _isPremium = false;
  late SharedPreferences _prefs;

  @override
  void initState() {
    super.initState();
    _loadPremiumStatus();
  }

  Future<void> _loadPremiumStatus() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      _isPremium = _prefs.getBool('isPremium') ?? false;
    });
  }

  void _handleProgramTap(BreathingProgram program) async {
    // Only show premium dialog for sleep mode if not premium
    if (program.id == 'sleep' && !_isPremium) {
      _showSleepModePremiumDialog();
      return;
    }
    
    // For all other modes (or sleep if premium), go directly to info screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProgramInfoScreen(program: program),
      ),
    );
  }

  void _showSleepModePremiumDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              Icon(Icons.lock_open, color: Colors.amber, size: 28),
              const SizedBox(width: 12),
              const Text('Unlock Sleep Mode'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    '\$1.99/month',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: defaultPrograms[4].gradient[0],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    'Cancel anytime',
                    style: TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'What you get:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                _premiumFeature(Icons.nightlight_round, 'Unlock Sleep Mode', 
                  'Calm lighting with minimal blue light & haptic/flashlight feedback instead of voice'),
                _premiumFeature(Icons.block, 'Remove All Ads', 
                  'Completely ad-free experience across all modes'),
                _premiumFeature(Icons.tune, 'Customizable Patterns', 
                  'Adjust breath timings in all modes to suit your needs'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
              ),
              onPressed: () async {
                setState(() {
                  _isPremium = true;
                });
                await _prefs.setBool('isPremium', true);
                Navigator.pop(context);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✨ Premium subscription activated!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              child: const Text('Subscribe Now', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700)),
            ),
          ],
        );
      },
    );
  }

  void _showTrialExpiredDialog(BreathingProgram program) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Trial Complete'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'You\'ve used your 3 free sessions. Choose an option to continue:',
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        '\$1.99/month',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.amber,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _premiumFeature(Icons.nightlight_round, 'Sleep Mode', 'With calm lighting & haptic feedback'),
                      _premiumFeature(Icons.block, 'No Ads', 'Uninterrupted sessions'),
                      _premiumFeature(Icons.tune, 'Customize', 'All breath patterns'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                // Show rewarded ad placeholder
                await _showRewardedAdPlaceholder(program);
              },
              child: const Text('Watch Ad'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
              ),
              onPressed: () async {
                setState(() {
                  _isPremium = true;
                });
                await _prefs.setBool('isPremium', true);
                Navigator.pop(context);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✨ Premium subscription activated!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProgramInfoScreen(program: program),
                    ),
                  );
                }
              },
              child: const Text('Subscribe', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showRewardedAdPlaceholder(BreathingProgram program) async {
    // Placeholder for rewarded ad
    // In production: use google_mobile_ads to show rewarded ad
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Rewarded Ad'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading ad...'),
              SizedBox(height: 8),
              Text(
                'In production, a rewarded ad will play here',
                style: TextStyle(fontSize: 12, color: Colors.white60),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );

    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProgramInfoScreen(program: program),
        ),
      );
    }
  }

  Widget _premiumFeature(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.amber, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                Text(
                  description,
                  style: const TextStyle(fontSize: 11, color: Colors.white60),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F0F1E),
              Color(0xFF1A1A2E),
              Color(0xFF2E3192),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Breathe',
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              fontSize: 32,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Choose your breathing program',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.white60,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_isPremium)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.star, color: Colors.black, size: 16),
                            SizedBox(width: 4),
                            Text(
                              'Premium',
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  itemCount: defaultPrograms.length,
                  itemBuilder: (context, index) {
                    final program = defaultPrograms[index];
                    // Sleep mode is locked unless premium
                    final isLocked = (program.id == 'sleep') && !_isPremium;
                    return ProgramCard(
                      program: program,
                      isLocked: isLocked,
                      onTap: () => _handleProgramTap(program),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showProgressDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              Icon(Icons.insert_chart, color: widget.program.gradient[0]),
              const SizedBox(width: 12),
              const Text('Your Progress'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildStatCard(
                icon: Icons.local_fire_department,
                label: 'Current Streak',
                value: '$_currentStreak',
                unit: _currentStreak == 1 ? 'day' : 'days',
                color: Colors.orange,
              ),
              const SizedBox(height: 12),
              _buildStatCard(
                icon: Icons.timer,
                label: 'Total Practice',
                value: '$_totalMinutes',
                unit: _totalMinutes == 1 ? 'minute' : 'minutes',
                color: Colors.blue,
              ),
              const SizedBox(height: 12),
              _buildStatCard(
                icon: Icons.check_circle,
                label: 'Total Sessions',
                value: '$_totalSessions',
                unit: 'completed',
                color: Colors.green,
              ),
              const SizedBox(height: 16),
              Text(
                _currentStreak > 0 
                    ? 'Keep up the great work! 🌟' 
                    : 'Start your streak today! 💪',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required String unit,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white60,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  baseline: TextBaseline.alphabetic,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      unit,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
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
              backgroundColor: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Row(
                children: [
                  Icon(Icons.music_note, color: widget.program.gradient[0]),
                  const SizedBox(width: 12),
                  const Text('Nature Sounds'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Choose a calming ambient sound to accompany your breathing:',
                    style: TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                  const SizedBox(height: 20),
                  ..._natureSounds.entries.map((entry) {
                    final isSelected = _selectedAmbientSound == entry.key;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                      leading: Icon(
                        _getSoundIcon(entry.key),
                        color: isSelected ? widget.program.gradient[0] : Colors.white60,
                      ),
                      title: Text(entry.value),
                      trailing: isSelected
                          ? Icon(Icons.check_circle, color: widget.program.gradient[0])
                          : null,
                      selected: isSelected,
                      selectedTileColor: widget.program.gradient[0].withOpacity(0.1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onTap: () {
                        setDialogState(() {
                          _selectedAmbientSound = entry.key;
                        });
                        setState(() {
                          _selectedAmbientSound = entry.key;
                        });
                        _prefs.setString('ambientSound', entry.key);
                        
                        _ambientPlayer.stop();
                        if (entry.key != 'none') {
                          _playAmbientSound();
                        }
                      },
                    );
                  }).toList(),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Done'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  IconData _getSoundIcon(String soundKey) {
    switch (soundKey) {
      case 'rain':
        return Icons.water_drop;
      case 'ocean':
        return Icons.waves;
      case 'forest':
        return Icons.park;
      case 'fire':
        return Icons.local_fire_department;
      case 'wind':
        return Icons.air;
      default:
        return Icons.music_off;
    }
  }
}

class ProgramCard extends StatelessWidget {
  final BreathingProgram program;
  final bool isLocked;
  final VoidCallback onTap;

  const ProgramCard({
    super.key,
    required this.program,
    required this.isLocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: isLocked 
                ? [Colors.grey.shade800, Colors.grey.shade700]
                : program.gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: (isLocked ? Colors.grey.shade800 : program.gradient[0]).withOpacity(0.3),
              blurRadius: 15,
              spreadRadius: 1,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Opacity(
                  opacity: isLocked ? 0.05 : 0.1,
                  child: Image.asset(
                    program.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(color: Colors.transparent);
                    },
                  ),
                ),
              ),
            ),
            if (isLocked)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.black.withOpacity(0.3),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(isLocked ? 0.1 : 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      program.icon,
                      size: 32,
                      color: Colors.white.withOpacity(isLocked ? 0.5 : 1.0),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                program.name,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white.withOpacity(isLocked ? 0.6 : 1.0),
                                ),
                              ),
                            ),
                            if (isLocked) ...[
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.amber.withOpacity(0.5),
                                      blurRadius: 8,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.lock,
                                  color: Colors.black87,
                                  size: 20,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          program.description,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withOpacity(isLocked ? 0.4 : 0.9),
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${program.inhale}s • ${program.hold}s • ${program.exhale}s',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(isLocked ? 0.4 : 0.85),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.white.withOpacity(isLocked ? 0.3 : 0.8),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Program Info Screen
class ProgramInfoScreen extends StatelessWidget {
  final BreathingProgram program;

  const ProgramInfoScreen({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: program.gradient,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.settings_outlined, color: Colors.white),
                        onPressed: () async {
                          final prefs = await SharedPreferences.getInstance();
                          final isPremium = prefs.getBool('isPremium') ?? false;
                          
                          if (!isPremium) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Subscribe to premium to customize patterns'),
                                action: SnackBarAction(
                                  label: 'Subscribe',
                                  onPressed: () {
                                    // Navigate back and show premium dialog
                                    Navigator.pop(context);
                                  },
                                ),
                              ),
                            );
                          } else {
                            showDialog(
                              context: context,
                              builder: (context) => CustomizeDialog(program: program),
                            );
                          }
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
                            color: Colors.white.withOpacity(0.2),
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
                            color: Colors.white.withOpacity(0.9),
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildPhaseInfo('Inhale', '${program.inhale}s', Icons.arrow_upward),
                              _buildPhaseInfo('Hold', '${program.hold}s', Icons.pause),
                              _buildPhaseInfo('Exhale', '${program.exhale}s', Icons.arrow_downward),
                              _buildPhaseInfo('Rest', '${program.rest}s', Icons.refresh),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          'Why it works',
                          style: const TextStyle(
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
                            color: Colors.white.withOpacity(0.85),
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
                        final prefs = await SharedPreferences.getInstance();
                        final isPremium = prefs.getBool('isPremium') ?? false;
                        
                        debugPrint('=== START SESSION BUTTON PRESSED ===');
                        debugPrint('Program: ${program.id}');
                        debugPrint('Is Premium: $isPremium');
                        
                        if (!isPremium && program.id != 'sleep') {
                          int sessionsUsed = prefs.getInt('trial_${program.id}') ?? 0;
                          
                          debugPrint('Current trial count: $sessionsUsed');
                          debugPrint('Incrementing to: ${sessionsUsed + 1}');
                          
                          // Don't increment here - let the breathing cycle handle it
                          // This prevents double counting
                        }
                        
                        if (context.mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BreathingCoachScreen(program: program),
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
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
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
        ],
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
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}

// Customize Dialog
class CustomizeDialog extends StatefulWidget {
  final BreathingProgram program;

  const CustomizeDialog({super.key, required this.program});

  @override
  State<CustomizeDialog> createState() => _CustomizeDialogState();
}

class _CustomizeDialogState extends State<CustomizeDialog> {
  late int inhale;
  late int hold;
  late int exhale;
  late int rest;

  @override
  void initState() {
    super.initState();
    inhale = widget.program.inhale;
    hold = widget.program.hold;
    exhale = widget.program.exhale;
    rest = widget.program.rest;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      title: Row(
        children: [
          Icon(Icons.tune, color: widget.program.gradient[0]),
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
              _buildPhaseSlider('Inhale', inhale, (val) => setState(() => inhale = val)),
              _buildPhaseSlider('Hold', hold, (val) => setState(() => hold = val)),
              _buildPhaseSlider('Exhale', exhale, (val) => setState(() => exhale = val)),
              _buildPhaseSlider('Rest', rest, (val) => setState(() => rest = val)),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            setState(() {
              final defaultProgram = defaultPrograms.firstWhere((p) => p.id == widget.program.id);
              inhale = defaultProgram.inhale;
              hold = defaultProgram.hold;
              exhale = defaultProgram.exhale;
              rest = defaultProgram.rest;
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
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.program.gradient[0],
          ),
          child: const Text('Save', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildPhaseSlider(String label, int value, Function(int) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            Text('${value}s', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: widget.program.gradient[0])),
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

// Breathing Coach Screen
class BreathingCoachScreen extends StatefulWidget {
  final BreathingProgram program;

  const BreathingCoachScreen({super.key, required this.program});

  @override
  State<BreathingCoachScreen> createState() => _BreathingCoachScreenState();
}

class _BreathingCoachScreenState extends State<BreathingCoachScreen> {
  double _circleSize = 100;
  bool _isBreathing = false;
  int _sessionsCompleted = 0;
  int _dailyGoal = 10;
  String _phase = "";
  int _currentPhaseIndex = 0;
  bool _isPremium = false;
  bool _vibrationsEnabled = false;
  bool _flashlightEnabled = false;
  
  // Streak and progress tracking
  int _currentStreak = 0;
  int _totalMinutes = 0;
  String? _lastPracticeDate;
  int _totalSessions = 0;

  late Timer _timer;
  late SharedPreferences _prefs;
  
  final AudioPlayer _breathPlayer = AudioPlayer();
  final AudioPlayer _ambientPlayer = AudioPlayer();

  final String _inhaleSound = 'inhale.mp3';
  final String _exhaleSound = 'exhale.mp3';
  final String _holdSound = 'hold.mp3';
  
  // Nature sounds
  String _selectedAmbientSound = 'none';
  final Map<String, String> _natureSounds = {
    'none': 'None',
    'rain': 'Rain',
    'ocean': 'Ocean Waves',
    'forest': 'Forest Birds',
    'fire': 'Crackling Fire',
    'wind': 'Gentle Wind',
  };

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  @override
  void dispose() {
    if (_isBreathing) {
      _timer.cancel();
    }
    _breathPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      _sessionsCompleted = _prefs.getInt('sessions_${widget.program.id}') ?? 0;
      _dailyGoal = _prefs.getInt('dailyGoal') ?? 10;
      _isPremium = _prefs.getBool('isPremium') ?? false;
      _vibrationsEnabled = _prefs.getBool('vibrations_${widget.program.id}') ?? true;
      _flashlightEnabled = _prefs.getBool('flashlight_${widget.program.id}') ?? false;
    });
    
    // Check trial status immediately on load
    if (!_isPremium && widget.program.id != 'sleep') {
      int sessionsUsed = _prefs.getInt('trial_${widget.program.id}') ?? 0;
      debugPrint('Sessions used for ${widget.program.id}: $sessionsUsed');
      
      // Show dialog if already at 3+ sessions
      if (sessionsUsed >= 3 && sessionsUsed % 3 == 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showTrialExpiredDialog();
        });
      }
    }
  }

  Future<void> _saveProgress() async {
    await _prefs.setInt('sessions_${widget.program.id}', _sessionsCompleted);
    await _prefs.setBool('vibrations_${widget.program.id}', _vibrationsEnabled);
    await _prefs.setBool('flashlight_${widget.program.id}', _flashlightEnabled);
    
    // Update total sessions counter
    _totalSessions++;
    await _prefs.setInt('totalSessions', _totalSessions);
    
    // Calculate and save total minutes
    int sessionDuration = widget.program.inhale + widget.program.hold + 
                         widget.program.exhale + widget.program.rest;
    _totalMinutes += (sessionDuration ~/ 60);
    await _prefs.setInt('totalMinutes', _totalMinutes);
  }

  void _triggerHaptics(String phase) {
    // Check conditions
    debugPrint('=== HAPTIC CHECK ===');
    debugPrint('Vibrations Enabled: $_vibrationsEnabled');
    debugPrint('Is Premium: $_isPremium');
    debugPrint('Program ID: ${widget.program.id}');
    debugPrint('Phase: $phase');
    
    if (!_vibrationsEnabled) {
      debugPrint('❌ Haptic skipped: vibrations disabled');
      return;
    }
    
    if (!_isPremium) {
      debugPrint('❌ Haptic skipped: not premium');
      return;
    }
    
    if (widget.program.id != 'sleep') {
      debugPrint('❌ Haptic skipped: not sleep mode');
      return;
    }
    
    debugPrint('✅ All checks passed - triggering haptic!');
    
    // Trigger multiple types to ensure something works
    try {
      if (phase == "Inhale") {
        HapticFeedback.lightImpact();
        HapticFeedback.selectionClick(); // Alternative
        debugPrint('→ Light impact + selection click triggered');
      } else if (phase == "Exhale") {
        HapticFeedback.mediumImpact();
        HapticFeedback.vibrate(); // Alternative
        debugPrint('→ Medium impact + vibrate triggered');
      } else if (phase == "Hold" || phase == "Rest") {
        HapticFeedback.heavyImpact();
        debugPrint('→ Heavy impact triggered');
      }
      
      // Force a visible vibration for testing
      if (phase == "Inhale") {
        // Try all methods
        Future.delayed(Duration.zero, () async {
          HapticFeedback.lightImpact();
          await Future.delayed(const Duration(milliseconds: 50));
          HapticFeedback.mediumImpact();
          await Future.delayed(const Duration(milliseconds: 50));
          HapticFeedback.heavyImpact();
        });
      }
      
    } catch (e) {
      debugPrint('❌ ERROR triggering haptic: $e');
    }
  }

  Future<void> _toggleFlashlight(bool on) async {
    if (!_flashlightEnabled || !_isPremium || widget.program.id != 'sleep') return;
    
    // Placeholder for flashlight control
    // Uncomment when adding torch_light package:
    /*
    try {
      if (on) {
        await TorchLight.enableTorch();
      } else {
        await TorchLight.disableTorch();
      }
    } catch (e) {
      debugPrint('Flashlight error: $e');
    }
    */
  }

  void _playBreathSound(String soundPath) {
    // Skip audio for sleep mode if premium (use haptics/flashlight instead)
    if (_isPremium && widget.program.id == 'sleep') return;
    
    try {
      _breathPlayer.stop();
      _breathPlayer.play(AssetSource(soundPath));
    } catch (e) {
      debugPrint('Error playing breath sound: $e');
    }
  }

  void _startBreathing() {
    if (_isBreathing) return;

    setState(() {
      _isBreathing = true;
      _currentPhaseIndex = 0;
      _phase = "Inhale";
      _circleSize = 200;
    });

    _playBreathSound(_inhaleSound);
    _triggerHaptics("Inhale");
    _toggleFlashlight(true);

    final phases = ["Inhale", "Hold", "Exhale", "Rest"];
    final sizes = [200.0, 200.0, 100.0, 100.0];
    final durations = [
      widget.program.inhale,
      widget.program.hold,
      widget.program.exhale,
      widget.program.rest,
    ];
    final sounds = [_inhaleSound, _holdSound, _exhaleSound, _holdSound];

    void nextPhase() {
      _currentPhaseIndex = (_currentPhaseIndex + 1) % phases.length;
      
      debugPrint('Phase changed: ${phases[_currentPhaseIndex]} (index: $_currentPhaseIndex)');
      
      // Check if we completed a full cycle (returned to Inhale)
      if (_currentPhaseIndex == 0) {
        _sessionsCompleted++;
        
        debugPrint('');
        debugPrint('🔄🔄🔄 CYCLE COMPLETED! 🔄🔄🔄');
        debugPrint('Total sessions for this mode: $_sessionsCompleted');
        
        // Save to daily goal tracking
        _saveProgress();
        
        // Update trial counter for non-premium users
        if (!_isPremium && widget.program.id != 'sleep') {
          int currentTrialCount = _prefs.getInt('trial_${widget.program.id}') ?? 0;
          int newTrialCount = currentTrialCount + 1;
          _prefs.setInt('trial_${widget.program.id}', newTrialCount);
          debugPrint('💾 Trial counter SAVED: $currentTrialCount → $newTrialCount');
          debugPrint('Key: trial_${widget.program.id}');
          
          // Verify it was saved
          int verify = _prefs.getInt('trial_${widget.program.id}') ?? 0;
          debugPrint('✓ Verified saved value: $verify');
        } else {
          if (_isPremium) {
            debugPrint('⭐ Premium user - no trial tracking');
          }
          if (widget.program.id == 'sleep') {
            debugPrint('😴 Sleep mode - no trial tracking');
          }
        }
        
        debugPrint('Calling _checkTrialStatus()...');
        debugPrint('');
        
        // Check if trial expired after completing a session
        _checkTrialStatus();
      }

      setState(() {
        _phase = phases[_currentPhaseIndex];
        _circleSize = sizes[_currentPhaseIndex];
      });

      _playBreathSound(sounds[_currentPhaseIndex]);
      _triggerHaptics(phases[_currentPhaseIndex]);
      
      if (phases[_currentPhaseIndex] == "Inhale") {
        _toggleFlashlight(true);
      } else if (phases[_currentPhaseIndex] == "Exhale") {
        _toggleFlashlight(false);
      }

      if (_isBreathing) {
        _timer = Timer(Duration(seconds: durations[_currentPhaseIndex]), nextPhase);
      }
    }

    _timer = Timer(Duration(seconds: durations[0]), nextPhase);
  }

  void _checkTrialStatus() async {
    debugPrint('=== CHECKING TRIAL STATUS ===');
    debugPrint('Is Premium: $_isPremium');
    debugPrint('Program: ${widget.program.id}');
    
    if (_isPremium) {
      debugPrint('❌ Skipped: User is premium');
      return;
    }
    
    if (widget.program.id == 'sleep') {
      debugPrint('❌ Skipped: Sleep mode');
      return;
    }
    
    // Re-read from prefs to get latest value
    int sessionsUsed = _prefs.getInt('trial_${widget.program.id}') ?? 0;
    debugPrint('📊 Sessions completed: $sessionsUsed');
    debugPrint('📊 Check: sessionsUsed >= 3? ${sessionsUsed >= 3}');
    debugPrint('📊 Check: sessionsUsed % 3 == 0? ${sessionsUsed % 3 == 0}');
    debugPrint('📊 Both conditions: ${sessionsUsed >= 3 && sessionsUsed % 3 == 0}');
    
    // Show dialog after 3, 6, 9, etc.
    if (sessionsUsed >= 3 && sessionsUsed % 3 == 0) {
      debugPrint('✅✅✅ TRIAL LIMIT REACHED! Showing dialog...');
      _stopBreathing();
      
      await Future.delayed(const Duration(milliseconds: 300));
      
      if (mounted) {
        debugPrint('🎬 Calling showDialog...');
        _showTrialExpiredDialog();
      } else {
        debugPrint('❌ Widget not mounted, cannot show dialog');
      }
    } else {
      int remaining = 3 - (sessionsUsed % 3);
      debugPrint('⏳ Trial OK: $remaining sessions remaining until next prompt');
    }
  }

  void _showTrialExpiredDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Choose to Continue'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'You\'ve completed 3 sessions. Choose an option to continue:',
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        '\$1.99/month',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.amber,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'What you get:',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      _premiumFeature(Icons.nightlight_round, 'Unlock Sleep Mode', 
                        'Calm lighting with minimal blue light & haptic/flashlight feedback instead of voice'),
                      _premiumFeature(Icons.block, 'Remove Ads', 
                        'Completely ad-free experience in all modes'),
                      _premiumFeature(Icons.tune, 'Customizable Patterns', 
                        'Adjust breath timings in all modes'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await _showRewardedAdPlaceholder();
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.play_circle_outline, size: 18),
                  SizedBox(width: 4),
                  Text('Watch Ad'),
                ],
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
              ),
              onPressed: () async {
                setState(() {
                  _isPremium = true;
                });
                await _prefs.setBool('isPremium', true);
                Navigator.pop(context);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✨ Premium subscription activated!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              child: const Text('Subscribe', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showRewardedAdPlaceholder() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Rewarded Ad'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading ad...'),
              SizedBox(height: 8),
              Text(
                'In production, a rewarded ad will play here',
                style: TextStyle(fontSize: 12, color: Colors.white60),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );

    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Ad watched! Continue your session'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Widget _premiumFeature(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.amber, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                Text(
                  description,
                  style: const TextStyle(fontSize: 11, color: Colors.white60),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _stopBreathing() {
    if (_isBreathing) {
      _timer.cancel();
      _toggleFlashlight(false);
      setState(() {
        _isBreathing = false;
        _phase = "";
        _circleSize = 100;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_sessionsCompleted / _dailyGoal).clamp(0, 1).toDouble();
    final isSleepMode = widget.program.id == 'sleep';

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.program.name,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.insert_chart_outlined),
            onPressed: () {
              _showProgressDialog();
            },
            tooltip: 'View Progress',
          ),
          IconButton(
            icon: const Icon(Icons.music_note_outlined),
            onPressed: () {
              _showSoundSettings();
            },
            tooltip: 'Sound Settings',
          ),
          if (isSleepMode && _isPremium)
            IconButton(
              icon: Icon(_vibrationsEnabled ? Icons.vibration : Icons.vibration_outlined),
              onPressed: () {
                setState(() {
                  _vibrationsEnabled = !_vibrationsEnabled;
                });
                _saveProgress();
                if (_vibrationsEnabled) {
                  HapticFeedback.mediumImpact();
                  debugPrint('Vibration enabled - haptic test triggered');
                } else {
                  HapticFeedback.lightImpact();
                  debugPrint('Vibration disabled - light haptic triggered');
                }
              },
              tooltip: 'Toggle Vibrations',
            ),
          if (isSleepMode && _isPremium)
            IconButton(
              icon: Icon(_flashlightEnabled ? Icons.flash_on : Icons.flash_off),
              onPressed: () {
                setState(() {
                  _flashlightEnabled = !_flashlightEnabled;
                });
                _saveProgress();
              },
              tooltip: 'Toggle Flashlight',
            ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: widget.program.gradient,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                AnimatedContainer(
                  duration: Duration(
                    seconds: _currentPhaseIndex == 0 ? widget.program.inhale :
                             _currentPhaseIndex == 1 ? widget.program.hold :
                             _currentPhaseIndex == 2 ? widget.program.exhale :
                             widget.program.rest,
                  ),
                  curve: Curves.easeInOut,
                  height: _circleSize,
                  width: _circleSize,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.4),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      _phase,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: progress,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.5),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Today's Progress",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "$_sessionsCompleted / $_dailyGoal",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        progress >= 1
                            ? "🎉 Amazing! You've reached your goal!"
                            : "Keep breathing — ${(progress * 100).toInt()}% complete",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 40),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _isBreathing ? _stopBreathing : _startBreathing,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isBreathing 
                                ? Colors.red.shade400
                                : Colors.white,
                            foregroundColor: _isBreathing 
                                ? Colors.white
                                : widget.program.gradient[1],
                            elevation: 8,
                            shadowColor: Colors.black38,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _isBreathing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                                size: 28,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _isBreathing ? "Stop Session" : "Start Breathing",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(flex: 1),
              ],
            ),
          ),
        ],
      ),
    );
  }
}