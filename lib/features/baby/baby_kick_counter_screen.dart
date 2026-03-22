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
// Enhanced Kick Session Model
// ----------------------------------------------------------------------------
class KickSession {
  final DateTime startTime;
  final DateTime? endTime;
  final int kickCount;
  final String status;
  final List<DateTime> kickTimestamps;

  KickSession({
    required this.startTime,
    this.endTime,
    required this.kickCount,
    required this.status,
    required this.kickTimestamps,
  });

  String get durationFormatted {
    if (endTime == null) return 'In progress';
    final diff = endTime!.difference(startTime);
    final minutes = diff.inMinutes;
    final seconds = diff.inSeconds % 60;
    return '${minutes}m ${seconds}s';
  }

  Map<String, dynamic> toJson() => {
    'startTime': startTime.toIso8601String(),
    'endTime': endTime?.toIso8601String(),
    'kickCount': kickCount,
    'status': status,
    'kickTimestamps': kickTimestamps.map((t) => t.toIso8601String()).toList(),
  };

  factory KickSession.fromJson(Map<String, dynamic> json) => KickSession(
    startTime: DateTime.parse(json['startTime']),
    endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
    kickCount: json['kickCount'],
    status: json['status'],
    kickTimestamps: (json['kickTimestamps'] as List).map((t) => DateTime.parse(t)).toList(),
  );
}

// ----------------------------------------------------------------------------
// Main Screen
// ----------------------------------------------------------------------------
class KickCounterScreen extends StatefulWidget {
  const KickCounterScreen({super.key});

  @override
  State<KickCounterScreen> createState() => _KickCounterScreenState();
}

class _KickCounterScreenState extends State<KickCounterScreen> {
  // Input
  int? _pregnancyWeek;
  int _targetKicks = 10;

  // Counting state
  bool _isCounting = false;
  bool _isPaused = false;
  int _kickCount = 0;
  DateTime? _startTime;
  DateTime? _pauseTime;
  Timer? _timer;
  Duration _elapsed = Duration.zero;
  List<DateTime> _kickTimestamps = [];

  // Results
  String? _statusMessage;
  String? _timeTaken;

  // History
  List<KickSession> _history = [];

  // Daily reminder
  bool _reminderEnabled = false;

  // Controllers
  final TextEditingController _weekController = TextEditingController();
  final TextEditingController _targetController = TextEditingController(text: '10');

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? historyJson = prefs.getString('kick_history');
    if (historyJson != null) {
      final List<dynamic> decoded = jsonDecode(historyJson);
      setState(() {
        _history = decoded.map((item) => KickSession.fromJson(item)).toList();
      });
    }
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> jsonList = _history.map((s) => s.toJson()).toList();
    await prefs.setString('kick_history', jsonEncode(jsonList));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _weekController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  void _startCounting() {
    if (_pregnancyWeek == null) {
      _showError('Please enter your pregnancy week.');
      return;
    }
    if (_pregnancyWeek! < 28) {
      _showError('Kick counting is usually recommended after 28 weeks.');
      return;
    }

    setState(() {
      _isCounting = true;
      _isPaused = false;
      _kickCount = 0;
      _kickTimestamps = [];
      _startTime = DateTime.now();
      _elapsed = Duration.zero;
      _statusMessage = null;
      _timeTaken = null;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isCounting || _isPaused) return;
      setState(() {
        _elapsed = DateTime.now().difference(_startTime!);
      });

      if (_elapsed.inHours >= 2) {
        _stopCounting(completed: false);
      }
    });
  }

  void _pauseCounting() {
    setState(() {
      _isPaused = true;
      _pauseTime = DateTime.now();
    });
    _timer?.cancel();
  }

  void _resumeCounting() {
    if (_pauseTime == null) return;
    final pauseDuration = DateTime.now().difference(_pauseTime!);
    _startTime = _startTime!.add(pauseDuration);
    setState(() {
      _isPaused = false;
      _pauseTime = null;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isCounting || _isPaused) return;
      setState(() {
        _elapsed = DateTime.now().difference(_startTime!);
      });
      if (_elapsed.inHours >= 2) {
        _stopCounting(completed: false);
      }
    });
  }

  void _resetCounting() {
    _timer?.cancel();
    setState(() {
      _isCounting = false;
      _isPaused = false;
      _kickCount = 0;
      _kickTimestamps = [];
      _startTime = null;
      _pauseTime = null;
      _elapsed = Duration.zero;
      _statusMessage = null;
      _timeTaken = null;
    });
  }

  void _stopCounting({bool completed = true}) {
    _timer?.cancel();
    if (_startTime == null) return;

    final endTime = DateTime.now();
    final elapsed = endTime.difference(_startTime!);
    final minutes = elapsed.inMinutes;
    final seconds = elapsed.inSeconds % 60;
    final timeString = '${minutes}m ${seconds}s';

    String status;
    if (_kickCount >= _targetKicks) {
      status = '✅ Normal baby movement';
    } else {
      status = '⚠️ Low movement – Consult doctor';
    }

    setState(() {
      _isCounting = false;
      _isPaused = false;
      _statusMessage = status;
      _timeTaken = timeString;
    });

    final session = KickSession(
      startTime: _startTime!,
      endTime: endTime,
      kickCount: _kickCount,
      status: status,
      kickTimestamps: List.from(_kickTimestamps),
    );
    setState(() {
      _history.insert(0, session);
    });
    _saveHistory();
  }

  void _addKick() {
    if (!_isCounting || _isPaused) return;
    setState(() {
      _kickCount++;
      _kickTimestamps.add(DateTime.now());
    });
    if (_kickCount >= _targetKicks) {
      _stopCounting(completed: true);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.poppins()),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _clearHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text('Are you sure you want to delete all past sessions?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
        ],
      ),
    );
    if (confirm == true) {
      setState(() {
        _history.clear();
      });
      _saveHistory();
    }
  }

  void _showHistoryPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => HistoryPage(history: _history, onClear: _clearHistory),
      ),
    );
  }

  void _toggleReminder(bool value) {
    setState(() {
      _reminderEnabled = value;
    });
    if (value) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Daily reminder set (simulated). Check back tomorrow!')),
      );
    }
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
    final bool isDesktop = screenWidth > 900;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Column(
              children: [
                   buildFeaterHeader(isMobile, context), // Reusable header
                   Padding(
 padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: 24),
                           child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // const SizedBox(height: 24),
                  
                      // Input row with goal and reminder
                      _buildInputRow(isMobile),
                  
                      const SizedBox(height: 24),
                  
                      // Main counter card
                      _buildCounterCard(isMobile),
                  
                      const SizedBox(height: 24),
                  
                      // Results card
                      if (_statusMessage != null) _buildResultsCard(),
                  
                      const SizedBox(height: 24),
                  
                      // Chart preview (last 7 days)
                      if (_history.isNotEmpty) _buildChartPreview(),
                  
                      const SizedBox(height: 24),
                  
                      // History header and button
                      _buildHistoryHeader(),
                  
                      const SizedBox(height: 12),
                  
                      // History list (first 3) with animations
                      if (_history.isNotEmpty) _buildHistoryList(),
                  
                      const SizedBox(height: 24),
                  
                      // Disclaimer
                      _buildDisclaimer(),
                  
                      const SizedBox(height: 24),
                  
                    ],
                  ),
                ),    // Reusable footer
                      buildFeaterFooter(context),
                  
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputRow(bool isMobile) {
    return Card(
      elevation: 4,
      shadowColor: AppColors.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _weekController,
                    decoration: InputDecoration(
                      labelText: '🤰 Pregnancy Week',
                      hintText: 'e.g., 32',
                      prefixIcon: const Icon(Icons.calendar_today, color: AppColors.primary, size: 20),
                    ),
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(color: AppColors.textPrimary),
                    onChanged: (val) {
                      final parsed = int.tryParse(val);
                      if (parsed != null && parsed >= 1 && parsed <= 42) {
                        setState(() => _pregnancyWeek = parsed);
                      } else {
                        setState(() => _pregnancyWeek = null);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _targetController,
                    decoration: InputDecoration(
                      labelText: '🎯 Target Kicks',
                      hintText: '10',
                      prefixIcon: const Icon(Icons.flag, color: AppColors.primary, size: 20),
                    ),
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(color: AppColors.textPrimary),
                    onChanged: (val) {
                      final parsed = int.tryParse(val);
                      if (parsed != null && parsed > 0) {
                        setState(() => _targetKicks = parsed);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (!_isCounting)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _startCounting,
                      child: const Text('▶️ Start Counting'),
                    ),
                  )
                else if (_isPaused)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _resumeCounting,
                      child: const Text('⏯️ Resume'),
                    ),
                  )
                else
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _pauseCounting,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                      ),
                      child: const Text('⏸️ Pause'),
                    ),
                  ),
                const SizedBox(width: 8),
                if (_isCounting)
                  Expanded(
                    child: TextButton(
                      onPressed: _resetCounting,
                      style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                      child: const Text('🔄 Reset'),
                    ),
                  ),
                const SizedBox(width: 8),
                Expanded(
                  child: Row(
                    children: [
                      const Text('⏰ Reminder'),
                      Switch(
                        value: _reminderEnabled,
                        onChanged: _toggleReminder,
                        activeColor: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCounterCard(bool isMobile) {
    final progress = _kickCount / _targetKicks;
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
          padding: EdgeInsets.all(isMobile ? 20 : 28),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _counterStat('🦵 Kicks', '$_kickCount / $_targetKicks'),
                  _counterStat('⏱️ Time', _isCounting ? _formattedElapsed : '00:00'),
                ],
              ),
              const SizedBox(height: 20),
              LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                backgroundColor: AppColors.border,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                minHeight: 20,
                borderRadius: BorderRadius.circular(20),
              ),
              const SizedBox(height: 24),
              Center(
                child: SizedBox(
                  width: isMobile ? 150 : 200,
                  height: isMobile ? 150 : 200,
                  child: FloatingActionButton(
                    onPressed: _addKick,
                    backgroundColor: AppColors.primary,
                    child: const Text(
                      '👣 KICK!',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Tap the button every time your baby moves',
                style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: isMobile ? 12 : 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _counterStat(String label, String value) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 16, color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Text(value, style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      ],
    );
  }

  Widget _buildResultsCard() {
    return Card(
      elevation: 4,
      shadowColor: AppColors.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('📊 Session Result', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.access_time, color: AppColors.primary),
                const SizedBox(width: 8),
                Text('Time taken: $_timeTaken', style: GoogleFonts.poppins()),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(_statusMessage!, style: GoogleFonts.poppins())),
              ],
            ),
            if (_kickTimestamps.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Kick times:', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: _kickTimestamps.map((t) => Chip(
                  label: Text(DateFormat('HH:mm:ss').format(t), style: GoogleFonts.poppins(fontSize: 12)),
                  avatar: const Icon(Icons.timer, size: 16, color: AppColors.primary),
                  backgroundColor: AppColors.background,
                )).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChartPreview() {
    final now = DateTime.now();
    final last7Days = List.generate(7, (i) => now.subtract(Duration(days: i)).toLocal()).reversed.toList();
    final kicksPerDay = last7Days.map((day) {
      return _history.where((s) =>
        s.startTime.year == day.year &&
        s.startTime.month == day.month &&
        s.startTime.day == day.day
      ).fold(0, (sum, s) => sum + s.kickCount);
    }).toList();

    final maxKicks = kicksPerDay.reduce((a, b) => a > b ? a : b).toDouble();

    return Card(
      elevation: 4,
      shadowColor: AppColors.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('📈 Weekly Kick Trend', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (i) {
                  final barHeight = maxKicks > 0 ? (kicksPerDay[i] / maxKicks) * 80 : 0;
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: barHeight.toDouble(),
                          width: 12,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('E').format(last7Days[i]),
                          style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  );
                }),
              ),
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
        const Text('📋 Recent Sessions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        Row(
          children: [
            TextButton(
              onPressed: _showHistoryPage,
              child: Text('View All', style: TextStyle(color: AppColors.primary)),
            ),
            if (_history.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.textSecondary),
                onPressed: _clearHistory,
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildHistoryList() {
    return AnimationLimiter(
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _history.length > 3 ? 3 : _history.length,
        itemBuilder: (ctx, index) {
          final session = _history[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 500),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: session.status.contains('✅') ? Colors.green : Colors.red,
                    child: Text(session.status.contains('✅') ? '✅' : '⚠️', style: const TextStyle(fontSize: 16)),
                  ),
                  title: Text(
                    DateFormat('MMM d, h:mm a').format(session.startTime),
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${session.kickCount} kicks • ${session.durationFormatted}',
                    style: GoogleFonts.poppins(color: AppColors.textSecondary),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: AppColors.border)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          '⚠️ This tool is for informational purposes only. If you notice reduced fetal movement, please contact your doctor immediately.',
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------------------
// History Page (Full History View) – also updated with premium design
// ----------------------------------------------------------------------------
class HistoryPage extends StatelessWidget {
  final List<KickSession> history;
  final VoidCallback onClear;

  const HistoryPage({super.key, required this.history, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📋 Kick History'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: onClear,
          ),
        ],
      ),
      body: history.isEmpty
          ? Center(child: Text('No sessions yet.', style: GoogleFonts.poppins(color: AppColors.textSecondary)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: history.length,
              itemBuilder: (ctx, index) {
                final session = history[index];
                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: const Duration(milliseconds: 500),
                  child: SlideAnimation(
                    verticalOffset: 50.0,
                    child: FadeInAnimation(
                      child: Card(
                        elevation: 4,
                        shadowColor: AppColors.primary.withOpacity(0.2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: session.status.contains('✅') ? Colors.green : Colors.red,
                                    radius: 16,
                                    child: Text(session.status.contains('✅') ? '✅' : '⚠️'),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          DateFormat('EEEE, MMMM d, yyyy').format(session.startTime),
                                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                                        ),
                                        Text(
                                          'Started: ${DateFormat('h:mm a').format(session.startTime)}',
                                          style: GoogleFonts.poppins(color: AppColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _statColumn('🦵 Kicks', '${session.kickCount}'),
                                  _statColumn('⏱️ Duration', session.durationFormatted),
                                  _statColumn('📊 Status', session.status.contains('✅') ? 'Normal' : 'Low'),
                                ],
                              ),
                              if (session.kickTimestamps.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                const Text('Kick times:', style: TextStyle(fontWeight: FontWeight.w600)),
                                Wrap(
                                  spacing: 4,
                                  children: session.kickTimestamps.map((t) => Chip(
                                    label: Text(DateFormat('HH:mm:ss').format(t), style: GoogleFonts.poppins(fontSize: 10)),
                                    padding: EdgeInsets.zero,
                                    backgroundColor: AppColors.background,
                                  )).toList(),
                                ),
                              ],
                            ],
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

  Widget _statColumn(String label, String value) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary)),
        Text(value, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ],
    );
  }
}