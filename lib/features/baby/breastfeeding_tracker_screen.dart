import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and colors
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader and buildFeaterFooter

// ----------------------------------------------------------------------------
// Data Models
// ----------------------------------------------------------------------------
enum BreastSide { left, right, both }

class FeedingSession {
  final DateTime startTime;
  final DateTime endTime;
  final BreastSide side;
  final String? notes;

  FeedingSession({
    required this.startTime,
    required this.endTime,
    required this.side,
    this.notes,
  });

  Duration get duration => endTime.difference(startTime);

  Map<String, dynamic> toJson() => {
    'startTime': startTime.toIso8601String(),
    'endTime': endTime.toIso8601String(),
    'side': side.index,
    'notes': notes,
  };

  factory FeedingSession.fromJson(Map<String, dynamic> json) {
    return FeedingSession(
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      side: BreastSide.values[json['side']],
      notes: json['notes'],
    );
  }
}

// ----------------------------------------------------------------------------
// Main Screen
// ----------------------------------------------------------------------------
class BreastfeedingTrackerScreen extends StatefulWidget {
  const BreastfeedingTrackerScreen({super.key});

  @override
  State<BreastfeedingTrackerScreen> createState() => _BreastfeedingTrackerScreenState();
}

class _BreastfeedingTrackerScreenState extends State<BreastfeedingTrackerScreen> {
  // Timer state
  bool _isRunning = false;
  DateTime? _startTime;
  Timer? _timer;
  Duration _elapsed = Duration.zero;

  // Selected breast for current session
  BreastSide _selectedSide = BreastSide.left;

  // Notes for current session
  final TextEditingController _notesController = TextEditingController();

  // History
  List<FeedingSession> _sessions = [];

  // Reminder toggle
  bool _reminderEnabled = false;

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

  Future<void> _loadSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? data = prefs.getString('feeding_sessions');
      if (data != null) {
        final List<dynamic> decoded = jsonDecode(data);
        setState(() {
          _sessions = decoded.map((item) => FeedingSession.fromJson(item)).toList();
        });
      }
    } catch (e) {
      debugPrint('Failed to load sessions: $e');
    }
  }

  Future<void> _saveSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> jsonList = _sessions.map((s) => s.toJson()).toList();
      await prefs.setString('feeding_sessions', jsonEncode(jsonList));
    } catch (e) {
      debugPrint('Failed to save sessions: $e');
    }
  }

  void _startTimer() {
    setState(() {
      _isRunning = true;
      _startTime = DateTime.now();
      _elapsed = Duration.zero;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_startTime == null) return;
      setState(() {
        _elapsed = DateTime.now().difference(_startTime!);
      });
    });
  }

  void _stopTimer() {
    if (_startTime == null) return;
    _timer?.cancel();

    // Show dialog to add notes
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Notes (Optional)'),
        content: TextField(
          controller: _notesController,
          decoration: const InputDecoration(
            hintText: 'e.g., baby seemed hungry',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _saveSession(notes: null);
            },
            child: const Text('Skip'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _saveSession(notes: _notesController.text);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _saveSession({String? notes}) {
    if (_startTime == null) return;
    final endTime = DateTime.now();
    final session = FeedingSession(
      startTime: _startTime!,
      endTime: endTime,
      side: _selectedSide,
      notes: notes?.isNotEmpty == true ? notes : null,
    );
    setState(() {
      _isRunning = false;
      _startTime = null;
      _elapsed = Duration.zero;
      _sessions.insert(0, session); // newest first
      _notesController.clear();
    });
    _saveSessions();
  }

  void _clearHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text('Are you sure you want to delete all feeding sessions?'),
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

  void _toggleReminder(bool value) {
    setState(() {
      _reminderEnabled = value;
    });
    if (value) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Reminder set (simulated). You will be notified every 2-3 hours.'),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  // Daily summary calculations
  int get _todayFeedCount {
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
    final minutes = d.inMinutes;
    final seconds = d.inSeconds % 60;
    return '${minutes}m ${seconds}s';
  }

  String get _averageDurationFormatted {
    if (_todayFeedCount == 0) return '–';
    final avg = _todayTotalDuration ~/ _todayFeedCount;
    return _formatDuration(avg);
  }

  // Side counts for today
  Map<BreastSide, int> get _todaySideCounts {
    final now = DateTime.now();
    final todaySessions = _sessions.where((s) =>
      s.startTime.year == now.year &&
      s.startTime.month == now.month &&
      s.startTime.day == now.day
    );
    return {
      BreastSide.left: todaySessions.where((s) => s.side == BreastSide.left).length,
      BreastSide.right: todaySessions.where((s) => s.side == BreastSide.right).length,
      BreastSide.both: todaySessions.where((s) => s.side == BreastSide.both).length,
    };
  }

  String get _formattedElapsed {
    final minutes = _elapsed.inMinutes;
    final seconds = _elapsed.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    final sideCounts = _todaySideCounts;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Column(
              children: [
                      buildFeaterHeader(isMobile, context), // Reusable header
                      const SizedBox(height: 24),
                  
                Padding(
   padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: 24),
                         child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Timer card
                      _buildTimerCard(isMobile),
                  
                      const SizedBox(height: 24),
                  
                      // Daily summary
                      _buildSummaryCard(sideCounts, isMobile),
                  
                      const SizedBox(height: 24),
                  
                      // Reminder toggle
                      _buildReminderCard(),
                  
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
                                'No feeding sessions yet. Start a session to track.',
                                style: GoogleFonts.poppins(color: AppColors.textSecondary),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                  
                      const SizedBox(height: 24),
                  
                      // Disclaimer
                      _buildDisclaimer(),
                  
                      const SizedBox(height: 24),
                  
                    ],
                  ),
                ),
                     // Reusable footer
                      buildFeaterFooter(context),
                 
              ],
            ),
          ),
        ),
      ),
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
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Column(
            children: [
              Wrap(
                spacing: 8,
                children: [
                  _buildSideSelector(BreastSide.left, '👈 Left'),
                  _buildSideSelector(BreastSide.right, '👉 Right'),
                  _buildSideSelector(BreastSide.both, '🤱 Both'),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.lightPeach,
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Column(
                  children: [
                    Text(
                      _isRunning ? _formattedElapsed : '00:00',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: isMobile ? 36 : 48,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isRunning ? 'Feeding in progress...' : 'Not started',
                      style: GoogleFonts.poppins(
                        fontSize: isMobile ? 14 : 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!_isRunning)
                    ElevatedButton(
                      onPressed: _startTimer,
                      child: const Text('▶️ Start Feeding'),
                    )
                  else
                    ElevatedButton(
                      onPressed: _stopTimer,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                      ),
                      child: const Text('⏹️ Stop Feeding'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSideSelector(BreastSide side, String label) {
    return ChoiceChip(
      label: Text(label, style: GoogleFonts.poppins()),
      selected: _selectedSide == side,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedSide = side;
          });
        }
      },
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      labelStyle: GoogleFonts.poppins(
        color: _selectedSide == side ? Colors.white : AppColors.textPrimary,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    );
  }

  Widget _buildSummaryCard(Map<BreastSide, int> sideCounts, bool isMobile) {
    return Card(
      elevation: 4,
      shadowColor: AppColors.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
                _summaryItem('🍼 Total', '$_todayFeedCount'),
                _summaryItem('⏱️ Total time', _formatDuration(_todayTotalDuration)),
                _summaryItem('⚖️ Avg', _averageDurationFormatted),
              ],
            ),
            const Divider(height: 24, color: AppColors.border),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _summaryItem('👈 Left', '${sideCounts[BreastSide.left]}'),
                _summaryItem('👉 Right', '${sideCounts[BreastSide.right]}'),
                _summaryItem('🤱 Both', '${sideCounts[BreastSide.both]}'),
              ],
            ),
          ],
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

  Widget _buildReminderCard() {
    return Card(
      elevation: 4,
      shadowColor: AppColors.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.notifications, color: AppColors.primary),
                const SizedBox(width: 12),
                Text('⏰ Feeding Reminder', style: GoogleFonts.poppins(fontSize: 16, color: AppColors.textPrimary)),
              ],
            ),
            Switch(
              value: _reminderEnabled,
              onChanged: _toggleReminder,
              activeColor: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '📋 Recent Sessions',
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
                      child: Text(
                        session.side == BreastSide.left ? '👈' : session.side == BreastSide.right ? '👉' : '🤱',
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                    title: Text(
                      DateFormat('h:mm a').format(session.startTime),
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_formatDuration(session.duration)} • ${_sideName(session.side)}',
                          style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 14),
                        ),
                        if (session.notes != null && session.notes!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '📝 ${session.notes}',
                              style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 12, fontStyle: FontStyle.italic),
                            ),
                          ),
                      ],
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

  String _sideName(BreastSide side) {
    switch (side) {
      case BreastSide.left:
        return 'Left';
      case BreastSide.right:
        return 'Right';
      case BreastSide.both:
        return 'Both';
    }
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
          '⚠️ This tracker is for informational purposes only. Consult your doctor or lactation consultant if you have concerns about feeding.',
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}