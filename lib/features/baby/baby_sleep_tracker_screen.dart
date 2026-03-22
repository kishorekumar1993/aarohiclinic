import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and reusable widgets
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader & buildFeaterFooter


// ----------------------------------------------------------------------------
// Data Model (unchanged)
// ----------------------------------------------------------------------------
class SleepSession {
  final DateTime startTime;
  final DateTime endTime;
  final String? notes;

  SleepSession({required this.startTime, required this.endTime, this.notes});

  Duration get duration => endTime.difference(startTime);

  Map<String, dynamic> toJson() => {
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'notes': notes,
      };

  factory SleepSession.fromJson(Map<String, dynamic> json) {
    return SleepSession(
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      notes: json['notes'],
    );
  }
}

// ----------------------------------------------------------------------------
// Main Screen – updated with premium design
// ----------------------------------------------------------------------------
class BabySleepTrackerScreen extends StatefulWidget {
  const BabySleepTrackerScreen({super.key});

  @override
  State<BabySleepTrackerScreen> createState() => _BabySleepTrackerScreenState();
}

class _BabySleepTrackerScreenState extends State<BabySleepTrackerScreen> {
  // Timer state
  bool _isSleeping = false;
  DateTime? _sleepStartTime;
  Timer? _timer;
  Duration _elapsed = Duration.zero;

  // Sessions list
  List<SleepSession> _sessions = [];

  // Notes controller for current session
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _notesController.dispose();
    super.dispose();
  }

  // Load sessions from SharedPreferences
  Future<void> _loadSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? data = prefs.getString('sleep_sessions');
      if (data != null) {
        final List<dynamic> decoded = jsonDecode(data);
        setState(() {
          _sessions = decoded.map((item) => SleepSession.fromJson(item)).toList();
        });
      }
    } catch (e) {
      debugPrint('Failed to load sessions: $e');
    }
  }

  // Save sessions to SharedPreferences
  Future<void> _saveSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> jsonList = _sessions.map((s) => s.toJson()).toList();
      await prefs.setString('sleep_sessions', jsonEncode(jsonList));
    } catch (e) {
      debugPrint('Failed to save sessions: $e');
    }
  }

  void _startSleep() {
    setState(() {
      _isSleeping = true;
      _sleepStartTime = DateTime.now();
      _elapsed = Duration.zero;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sleepStartTime == null) return;
      setState(() {
        _elapsed = DateTime.now().difference(_sleepStartTime!);
      });
    });
  }

  void _stopSleep() {
    if (_sleepStartTime == null) return;
    _timer?.cancel();
    final endTime = DateTime.now();
    final session = SleepSession(
      startTime: _sleepStartTime!,
      endTime: endTime,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );
    setState(() {
      _isSleeping = false;
      _sleepStartTime = null;
      _elapsed = Duration.zero;
      _sessions.insert(0, session); // newest first
      _notesController.clear();
    });
    _saveSessions();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('😴 Sleep logged – ${_formatDuration(session.duration)}'),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _clearHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text('Are you sure you want to delete all sleep sessions?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
        ],
      ),
    );
    if (confirm == true) {
      setState(() {
        _sessions.clear();
      });
      _saveSessions();
    }
  }

  // Daily summary calculations
  int get _todaySessionCount {
    final now = DateTime.now();
    return _sessions.where((s) =>
      s.startTime.year == now.year &&
      s.startTime.month == now.month &&
      s.startTime.day == now.day
    ).length;
  }

  Duration get _todayTotalDuration {
    final now = DateTime.now();
    return _sessions.where((s) =>
      s.startTime.year == now.year &&
      s.startTime.month == now.month &&
      s.startTime.day == now.day
    ).fold(Duration.zero, (sum, s) => sum + s.duration);
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  String get _averageDurationFormatted {
    if (_todaySessionCount == 0) return '–';
    final avg = _todayTotalDuration ~/ _todaySessionCount;
    return _formatDuration(avg);
  }

  String get _formattedElapsed {
    final hours = _elapsed.inHours;
    final minutes = _elapsed.inMinutes % 60;
    final seconds = _elapsed.inSeconds % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Column(
              children: [
                      buildFeaterHeader(isMobile, context), // Reusable header
                      const SizedBox(height: 16),
                Padding(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPageHeader(isMobile),
                      const SizedBox(height: 24),
                  
                      // Sleep timer card
                      _buildTimerCard(isMobile),
                  
                      const SizedBox(height: 24),
                  
                      // Daily summary
                      _buildSummaryCard(isMobile),
                  
                      const SizedBox(height: 24),
                  
                      // Educational info card
                      _buildInfoCard(isMobile),
                  
                      const SizedBox(height: 24),
                  
                      // History header
                      _buildHistoryHeader(),
                  
                      const SizedBox(height: 12),
                  
                      // History list with animations
                      if (_sessions.isNotEmpty)
                        _buildHistoryList()
                      else
                        Card(
                          elevation: 4,
                          shadowColor: AppColors.primary.withOpacity(0.2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Center(
                              child: Text(
                                'No sleep sessions yet. Start a session to track.',
                                style: GoogleFonts.poppins(color: AppColors.textSecondary),
                              ),
                            ),
                          ),
                        ),
                  
                      const SizedBox(height: 24),
                  
                      // Disclaimer
                      _buildDisclaimer(),
                  
                    ],
                  ),
                ),
                      const SizedBox(height: 24),
                  
                      // Footer
                      buildFeaterFooter(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPageHeader(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '😴 Baby Sleep Tracker',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 28 : 36,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Track your baby’s sleep patterns – naps, night sleep, and total rest.',
          style: GoogleFonts.poppins(
            fontSize: isMobile ? 14 : 16,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildTimerCard(bool isMobile) {
    return Card(
      elevation: 4,
      shadowColor: AppColors.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.surface, AppColors.background],
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 20 : 24),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.lightPeach,
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Column(
                  children: [
                    Text(
                      _isSleeping ? _formattedElapsed : '00:00',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: isMobile ? 40 : 48,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isSleeping ? 'Sleeping...' : 'Not sleeping',
                      style: GoogleFonts.poppins(
                        fontSize: isMobile ? 14 : 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: '📝 Notes (optional)',
                  hintText: 'e.g., woke up briefly, dream feed',
                  prefixIcon: const Icon(Icons.edit_note, color: AppColors.primary),
                ),
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!_isSleeping)
                    ElevatedButton(
                      onPressed: _startSleep,
                      child: const Text('😴 Start Sleep'),
                    )
                  else
                    ElevatedButton(
                      onPressed: _stopSleep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                      ),
                      child: const Text('⏹️ Stop Sleep'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(bool isMobile) {
    return Card(
      elevation: 4,
      shadowColor: AppColors.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.surface, AppColors.background],
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📊 Today\'s Summary',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _summaryItem('😴 Naps', '$_todaySessionCount'),
                  _summaryItem('⏱️ Total', _formatDuration(_todayTotalDuration)),
                  _summaryItem('⚖️ Avg', _averageDurationFormatted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Text(value, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      ],
    );
  }

  Widget _buildInfoCard(bool isMobile) {
    return Card(
      elevation: 4,
      shadowColor: AppColors.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.surface, AppColors.lightPeach.withOpacity(0.3)],
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Why Track Baby Sleep?',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isMobile ? 18 : 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                '• 😴 **Newborns (0–3 months)** need 14–17 hours of sleep per day, often in short bursts.\n'
                '• 👶 **Infants (4–11 months)** need about 12–15 hours, with longer night sleep and 2–3 naps.\n'
                '• Tracking helps you identify your baby\'s natural rhythm and spot changes that might indicate illness or growth spurts.\n'
                '• Sleep patterns evolve rapidly – logging naps and night sleep gives you data to discuss with your pediatrician.\n'
                '• **When to call the doctor**: Extreme difficulty waking, excessive fussiness, or significant drop in total sleep.',
                style: TextStyle(fontSize: 14, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '📋 Recent Sleep Sessions',
          style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        if (_sessions.isNotEmpty)
          TextButton.icon(
            onPressed: _clearHistory,
            icon: const Icon(Icons.delete_outline, color: AppColors.textSecondary),
            label: Text('Clear', style: TextStyle(color: AppColors.textSecondary)),
          ),
      ],
    );
  }

  Widget _buildHistoryList() {
    return AnimationLimiter(
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _sessions.length > 5 ? 5 : _sessions.length,
        itemBuilder: (ctx, index) {
          final session = _sessions[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 500),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  elevation: 2,
                  shadowColor: AppColors.primary.withOpacity(0.1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.lightPeach,
                      child: const Text('😴', style: TextStyle(fontSize: 20)),
                    ),
                    title: Text(
                      DateFormat('h:mm a').format(session.startTime),
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    subtitle: Text(
                      '${_formatDuration(session.duration)} • ${session.notes ?? 'No notes'}',
                      style: GoogleFonts.poppins(color: AppColors.textSecondary),
                    ),
                    trailing: Text(
                      DateFormat('MMM d').format(session.startTime),
                      style: GoogleFonts.poppins(color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDisclaimer() {
    return Card(
      color: AppColors.background,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          '⚠️ This tracker is for informational purposes only. Sleep needs vary by baby. Consult your pediatrician if you have concerns.',
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}