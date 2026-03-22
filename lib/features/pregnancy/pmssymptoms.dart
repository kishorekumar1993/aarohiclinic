// pms_symptom_tracker_improved.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:math' as math;

import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader and buildFeaterFooter

// ==================== Models ====================
class SymptomLog {
  final DateTime date;
  final Map<String, int> symptoms;

  SymptomLog({required this.date, required this.symptoms});

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'symptoms': symptoms,
      };

  factory SymptomLog.fromJson(Map<String, dynamic> json) {
    return SymptomLog(
      date: DateTime.parse(json['date']),
      symptoms: Map<String, int>.from(json['symptoms']),
    );
  }
}

// ==================== Data ====================
final List<Map<String, dynamic>> availableSymptoms = [
  {'name': 'Bloating', 'emoji': '🎈'},
  {'name': 'Cramps', 'emoji': '🔴'},
  {'name': 'Fatigue', 'emoji': '😴'},
  {'name': 'Headache', 'emoji': '🤕'},
  {'name': 'Mood Swings', 'emoji': '🎢'},
  {'name': 'Irritability', 'emoji': '😠'},
  {'name': 'Anxiety', 'emoji': '😰'},
  {'name': 'Food Cravings', 'emoji': '🍕'},
  {'name': 'Breast Tenderness', 'emoji': '🤱'},
  {'name': 'Acne', 'emoji': '😖'},
  {'name': 'Insomnia', 'emoji': '🌙'},
  {'name': 'Backache', 'emoji': '😣'},
];

// ==================== Main Screen ====================
class PmsSymptomTrackerScreen extends StatefulWidget {
  const PmsSymptomTrackerScreen({super.key});

  @override
  State<PmsSymptomTrackerScreen> createState() => _PmsSymptomTrackerScreenState();
}

class _PmsSymptomTrackerScreenState extends State<PmsSymptomTrackerScreen> {
  DateTime _selectedDate = DateTime.now();
  final Map<String, int> _selectedSymptoms = {};
  List<SymptomLog> _logs = [];

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  // -------------------- Data Persistence --------------------
  Future<void> _loadLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? logsJson = prefs.getString('pms_logs');
    if (logsJson != null) {
      final List<dynamic> decoded = jsonDecode(logsJson);
      setState(() {
        _logs = decoded.map((item) => SymptomLog.fromJson(item)).toList();
        _logs.sort((a, b) => b.date.compareTo(a.date));
      });
    }
    _loadSymptomsForDate(_selectedDate);
  }

  Future<void> _saveLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final String logsJson = jsonEncode(_logs.map((log) => log.toJson()).toList());
    await prefs.setString('pms_logs', logsJson);
  }

  void _loadSymptomsForDate(DateTime date) {
    final existingLog = _logs.firstWhere(
      (log) => _isSameDay(log.date, date),
      orElse: () => SymptomLog(date: date, symptoms: {}),
    );
    setState(() {
      _selectedSymptoms.clear();
      _selectedSymptoms.addAll(existingLog.symptoms);
    });
  }

  Future<void> _saveCurrentEntry() async {
    _logs.removeWhere((log) => _isSameDay(log.date, _selectedDate));
    _logs.add(SymptomLog(date: _selectedDate, symptoms: Map.from(_selectedSymptoms)));
    _logs.sort((a, b) => b.date.compareTo(a.date));
    await _saveLogs();
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Symptoms saved!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == a.year && a.month == b.month && a.day == b.day;
  }

  // -------------------- Interaction --------------------
  void _toggleSymptom(String symptom) {
    setState(() {
      if (_selectedSymptoms.containsKey(symptom)) {
        final current = _selectedSymptoms[symptom]!;
        if (current < 3) {
          _selectedSymptoms[symptom] = current + 1;
        } else {
          _selectedSymptoms.remove(symptom);
        }
      } else {
        _selectedSymptoms[symptom] = 1;
      }
    });
  }

  // -------------------- Build --------------------
  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.background,
              AppColors.surface.withOpacity(0.5),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildFeaterHeader(isMobile, context),
                  const SizedBox(height: 24),
                  _buildHeroSection(isMobile),
                  const SizedBox(height: 32),
                  _buildMainContent(isMobile),
                  const SizedBox(height: 40),
                  buildFeaterFooter(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(bool isMobile) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [AppColors.primary, AppColors.lightPeach],
                  ).createShader(bounds),
                  child: Text(
                    'PMS Symptom Tracker',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isMobile ? 28 : 42,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Track daily symptoms, identify patterns, and better understand your cycle.',
                  style: GoogleFonts.poppins(
                    fontSize: isMobile ? 14 : 16,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (!isMobile) const Spacer(),
        ],
      ),
    );
  }

  Widget _buildMainContent(bool isMobile) {
    final screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = screenWidth > 1200 ? 4 : (screenWidth > 800 ? 4 : 3);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------- Date Selector Card ----------
          Card(
            elevation: 4,
            shadowColor: AppColors.primary.withOpacity(0.2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            color: AppColors.surface,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary.withOpacity(0.2), AppColors.lightPeach.withOpacity(0.2)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.calendar_month, color: AppColors.primary, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('EEEE, MMMM d').format(_selectedDate),
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tap to change date',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_calendar, color: AppColors.primary),
                    onPressed: _pickDate,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ---------- Instruction ----------
          Text(
            'Tap symptoms to set intensity:',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),

          // ---------- Intensity Legend ----------
          Row(
            children: [
              _buildLegendItem('Mild', Colors.green),
              const SizedBox(width: 16),
              _buildLegendItem('Moderate', Colors.orange),
              const SizedBox(width: 16),
              _buildLegendItem('Severe', Colors.red),
            ],
          ),
          const SizedBox(height: 16),

          // ---------- Symptoms Grid ----------
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              childAspectRatio: screenWidth > 1200 ? 3.2:1.4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: availableSymptoms.length,
            itemBuilder: (context, index) {
              final symptom = availableSymptoms[index]['name'] as String;
              final emoji = availableSymptoms[index]['emoji'] as String;
              final intensity = _selectedSymptoms[symptom] ?? 0;
              return _buildSymptomCard(symptom, emoji, intensity);
            },
          ),
          const SizedBox(height: 24),

          // ---------- Save Button ----------
          Center(
            child: Container(
              width: isMobile ? double.infinity : 300,
              height: 54,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.lightPeach],
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _saveCurrentEntry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.save, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      'Save Entry',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),

          // ---------- History Section ----------
          Text(
            'History',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          if (_logs.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.history, size: 64, color: AppColors.textSecondary.withOpacity(0.3)),
                    const SizedBox(height: 16),
                    Text(
                      'No entries yet',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            // Mini chart for last 7 days
            _buildMiniChart(),
            const SizedBox(height: 20),
            // List of recent logs
            ..._logs.take(5).map((log) => _buildHistoryCard(log, isMobile)).toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(width: 16, height: 16, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildSymptomCard(String symptom, String emoji, int intensity) {
    Color color;
    switch (intensity) {
      case 1:
        color = Colors.green;
        break;
      case 2:
        color = Colors.orange;
        break;
      case 3:
        color = Colors.red;
        break;
      default:
        color = Colors.grey.shade400;
    }

    return GestureDetector(
      onTap: () => _toggleSymptom(symptom),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: intensity > 0 ? color : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: intensity > 0 ? color.withOpacity(0.2) : Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 32)),
                    const SizedBox(height: 8),
                    Text(
                      symptom,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: intensity > 0 ? FontWeight.w600 : FontWeight.normal,
                        color: intensity > 0 ? color : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (intensity > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    child: Center(
                      child: Text(
                        '$intensity',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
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

  Widget _buildMiniChart() {
    // Last 7 days (excluding today if not logged)
    final now = DateTime.now();
    final List<MapEntry<DateTime, int>> last7Days = [];
    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final log = _logs.firstWhere((l) => _isSameDay(l.date, day), orElse: () => SymptomLog(date: day, symptoms: {}));
      final totalIntensity = log.symptoms.values.fold(0, (sum, i) => sum + i);
      last7Days.add(MapEntry(day, totalIntensity));
    }

    final maxIntensity = last7Days.map((e) => e.value).reduce(math.max);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last 7 days',
              style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 60,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: last7Days.map((entry) {
                  final day = entry.key;
                  final intensity = entry.value;
                  final barHeight = maxIntensity == 0 ? 0 : (intensity / maxIntensity) * 50;
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: barHeight.toDouble(),
                          width: 8,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [AppColors.primary, AppColors.lightPeach],
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat.E().format(day)[0],
                          style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard(SymptomLog log, bool isMobile) {
    final totalSymptoms = log.symptoms.length;
    final totalIntensity = log.symptoms.values.fold(0, (sum, i) => sum + i);
    final avgIntensity = totalSymptoms == 0 ? 0 : (totalIntensity / totalSymptoms).toStringAsFixed(1);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AppColors.surface,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showHistoryDetails(log),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [AppColors.primary.withOpacity(0.2), AppColors.lightPeach.withOpacity(0.2)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    '${log.date.day}',
                    style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat.yMMMd().format(log.date),
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$totalSymptoms symptoms • Avg intensity $avgIntensity',
                      style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit, color: AppColors.primary),
                onPressed: () {
                  setState(() => _selectedDate = log.date);
                  _loadSymptomsForDate(log.date);
                  Scrollable.ensureVisible(context, alignment: 0.1);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHistoryDetails(SymptomLog log) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          DateFormat.yMMMd().format(log.date),
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: log.symptoms.entries.map((entry) {
              final intensity = entry.value;
              Color color = intensity == 1 ? Colors.green : (intensity == 2 ? Colors.orange : Colors.red);
              String level = intensity == 1 ? 'Mild' : (intensity == 2 ? 'Moderate' : 'Severe');
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                    const SizedBox(width: 12),
                    Text('${entry.key}: ', style: GoogleFonts.poppins()),
                    Text(level, style: GoogleFonts.poppins(fontWeight: FontWeight.w500, color: color)),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _loadSymptomsForDate(picked);
    }
  }
}