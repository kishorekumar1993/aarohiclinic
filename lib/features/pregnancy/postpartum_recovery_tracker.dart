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
// Enums for tracking options (unchanged)
// ----------------------------------------------------------------------------
enum LochiaLevel { light, moderate, heavy }
enum PainLevel { none, mild, moderate, severe }
enum MoodLevel { good, okay, low, anxious }

// ----------------------------------------------------------------------------
// Data Model for a single day's log (unchanged)
// ----------------------------------------------------------------------------
class PostpartumDayLog {
  final DateTime date;
  LochiaLevel lochia;
  PainLevel perinealPain;
  PainLevel incisionPain;
  PainLevel breastPain;
  MoodLevel mood;
  bool hasSupport;
  String? emotionalNotes;
  bool tookPainMeds;
  bool tookStoolSoftener;
  String? medNotes;
  bool hadAppointment;
  String? appointmentNotes;
  String? generalNotes;

  PostpartumDayLog({
    required this.date,
    this.lochia = LochiaLevel.light,
    this.perinealPain = PainLevel.none,
    this.incisionPain = PainLevel.none,
    this.breastPain = PainLevel.none,
    this.mood = MoodLevel.good,
    this.hasSupport = true,
    this.emotionalNotes,
    this.tookPainMeds = false,
    this.tookStoolSoftener = false,
    this.medNotes,
    this.hadAppointment = false,
    this.appointmentNotes,
    this.generalNotes,
  });

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'lochia': lochia.index,
    'perinealPain': perinealPain.index,
    'incisionPain': incisionPain.index,
    'breastPain': breastPain.index,
    'mood': mood.index,
    'hasSupport': hasSupport,
    'emotionalNotes': emotionalNotes,
    'tookPainMeds': tookPainMeds,
    'tookStoolSoftener': tookStoolSoftener,
    'medNotes': medNotes,
    'hadAppointment': hadAppointment,
    'appointmentNotes': appointmentNotes,
    'generalNotes': generalNotes,
  };

  factory PostpartumDayLog.fromJson(Map<String, dynamic> json) {
    return PostpartumDayLog(
      date: DateTime.parse(json['date']),
      lochia: LochiaLevel.values[json['lochia']],
      perinealPain: PainLevel.values[json['perinealPain']],
      incisionPain: PainLevel.values[json['incisionPain']],
      breastPain: PainLevel.values[json['breastPain']],
      mood: MoodLevel.values[json['mood']],
      hasSupport: json['hasSupport'],
      emotionalNotes: json['emotionalNotes'],
      tookPainMeds: json['tookPainMeds'],
      tookStoolSoftener: json['tookStoolSoftener'],
      medNotes: json['medNotes'],
      hadAppointment: json['hadAppointment'],
      appointmentNotes: json['appointmentNotes'],
      generalNotes: json['generalNotes'],
    );
  }
}

// ----------------------------------------------------------------------------
// Main Screen – updated with premium design
// ----------------------------------------------------------------------------
class PostpartumTrackerScreen extends StatefulWidget {
  const PostpartumTrackerScreen({super.key});

  @override
  State<PostpartumTrackerScreen> createState() => _PostpartumTrackerScreenState();
}

class _PostpartumTrackerScreenState extends State<PostpartumTrackerScreen> {
  List<PostpartumDayLog> _logs = [];
  DateTime _selectedDate = DateTime.now();
  late PostpartumDayLog _currentLog;

  final TextEditingController _emotionalNotesController = TextEditingController();
  final TextEditingController _medNotesController = TextEditingController();
  final TextEditingController _appointmentNotesController = TextEditingController();
  final TextEditingController _generalNotesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadLogs();
    _resetCurrentLog();
  }

  Future<void> _loadLogs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? data = prefs.getString('postpartum_logs');
      if (data != null) {
        final List<dynamic> decoded = jsonDecode(data);
        setState(() {
          _logs = decoded.map((item) => PostpartumDayLog.fromJson(item)).toList();
          _logs.sort((a, b) => a.date.compareTo(b.date));
        });
      }
    } catch (e) {
      debugPrint('Failed to load logs: $e');
    }
  }

  Future<void> _saveLogs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> jsonList = _logs.map((l) => l.toJson()).toList();
      await prefs.setString('postpartum_logs', jsonEncode(jsonList));
    } catch (e) {
      debugPrint('Failed to save logs: $e');
    }
  }

  void _resetCurrentLog() {
    _currentLog = PostpartumDayLog(date: _selectedDate);
    _emotionalNotesController.clear();
    _medNotesController.clear();
    _appointmentNotesController.clear();
    _generalNotesController.clear();
  }

  void _loadLogForSelectedDate() {
    final existingIndex = _logs.indexWhere((l) =>
      l.date.year == _selectedDate.year &&
      l.date.month == _selectedDate.month &&
      l.date.day == _selectedDate.day
    );
    if (existingIndex != -1) {
      _currentLog = _logs[existingIndex];
      _emotionalNotesController.text = _currentLog.emotionalNotes ?? '';
      _medNotesController.text = _currentLog.medNotes ?? '';
      _appointmentNotesController.text = _currentLog.appointmentNotes ?? '';
      _generalNotesController.text = _currentLog.generalNotes ?? '';
    } else {
      _resetCurrentLog();
    }
  }

  void _saveCurrentLog() {
    _currentLog.emotionalNotes = _emotionalNotesController.text.isNotEmpty ? _emotionalNotesController.text : null;
    _currentLog.medNotes = _medNotesController.text.isNotEmpty ? _medNotesController.text : null;
    _currentLog.appointmentNotes = _appointmentNotesController.text.isNotEmpty ? _appointmentNotesController.text : null;
    _currentLog.generalNotes = _generalNotesController.text.isNotEmpty ? _generalNotesController.text : null;

    final existingIndex = _logs.indexWhere((l) =>
      l.date.year == _currentLog.date.year &&
      l.date.month == _currentLog.date.month &&
      l.date.day == _currentLog.date.day
    );
    setState(() {
      if (existingIndex != -1) {
        _logs[existingIndex] = _currentLog;
      } else {
        _logs.add(_currentLog);
        _logs.sort((a, b) => a.date.compareTo(b.date));
      }
    });
    _saveLogs();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ Log saved', style: GoogleFonts.poppins()),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _clearAllLogs() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text('Are you sure you want to delete all recovery logs?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
        ],
      ),
    );
    if (confirm == true) {
      setState(() {
        _logs.clear();
        _resetCurrentLog();
      });
      _saveLogs();
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _loadLogForSelectedDate();
      });
    }
  }

  PostpartumDayLog? get _latestLog => _logs.isNotEmpty ? _logs.last : null;

  String _formatDate(DateTime date) => DateFormat('MMM d, yyyy').format(date);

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
                      buildFeaterHeader(isMobile, context),
                Padding(
 padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: 24),
                           child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // const SizedBox(height: 16),
                      _buildPageHeader(isMobile),
                      const SizedBox(height: 24),
                  
                      // Date selector
                      _buildDateSelector(),
                  
                      const SizedBox(height: 24),
                  
                      // Physical recovery section
                      _buildPhysicalSection(),
                  
                      const SizedBox(height: 16),
                  
                      // Emotional health section
                      _buildEmotionalSection(),
                  
                      const SizedBox(height: 16),
                  
                      // Medications section
                      _buildMedicationsSection(),
                  
                      const SizedBox(height: 16),
                  
                      // Appointments section
                      _buildAppointmentsSection(),
                  
                      const SizedBox(height: 16),
                  
                      // General notes
                      _buildGeneralNotes(),
                  
                      const SizedBox(height: 24),
                  
                      // Save button
                      Center(
                        child: ElevatedButton(
                          onPressed: _saveCurrentLog,
                          child: const Text('💾 Save Log'),
                        ),
                      ),
                  
                      const SizedBox(height: 24),
                  
                      // Summary of latest log (with animation)
                      if (_latestLog != null) _buildLatestSummary(),
                  
                      const SizedBox(height: 24),
                  
                      // Educational info card
                      _buildInfoCard(),
                  
                      const SizedBox(height: 24),
                  
                      // Clear all button
                      if (_logs.isNotEmpty)
                        Center(
                          child: TextButton.icon(
                            onPressed: _clearAllLogs,
                            icon: const Icon(Icons.delete_outline, color: AppColors.textSecondary),
                            label: Text('Clear All Data', style: TextStyle(color: AppColors.textSecondary)),
                          ),
                        ),
                  
                      const SizedBox(height: 24),
                  
                      // Disclaimer
                      _buildDisclaimer(),
                  
                      const SizedBox(height: 24),
                  
                    ],
                  ),
                ),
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
          '🤱 Postpartum Recovery Tracker',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 28 : 36,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Track your physical and emotional recovery after childbirth.',
          style: GoogleFonts.poppins(
            fontSize: isMobile ? 14 : 16,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildDateSelector() {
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
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.calendar_today, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Date: ${_formatDate(_selectedDate)}',
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
              ),
              TextButton(
                onPressed: _selectDate,
                child: Text(
                  'Change',
                  style: GoogleFonts.poppins(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhysicalSection() {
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
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '🩸 Physical Recovery',
                style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              _buildDropdownRow(
                'Lochia (bleeding)',
                LochiaLevel.values,
                _currentLog.lochia,
                (value) => setState(() => _currentLog.lochia = value!),
                _lochiaLabel,
              ),
              _buildDropdownRow(
                'Perineal pain',
                PainLevel.values,
                _currentLog.perinealPain,
                (value) => setState(() => _currentLog.perinealPain = value!),
                _painLabel,
              ),
              _buildDropdownRow(
                'C-section incision pain',
                PainLevel.values,
                _currentLog.incisionPain,
                (value) => setState(() => _currentLog.incisionPain = value!),
                _painLabel,
              ),
              _buildDropdownRow(
                'Breast pain',
                PainLevel.values,
                _currentLog.breastPain,
                (value) => setState(() => _currentLog.breastPain = value!),
                _painLabel,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmotionalSection() {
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
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '❤️ Emotional Health',
                style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              _buildDropdownRow(
                'Mood',
                MoodLevel.values,
                _currentLog.mood,
                (value) => setState(() => _currentLog.mood = value!),
                _moodLabel,
              ),
              Row(
                children: [
                  Text(
                    '👥 Support available:',
                    style: GoogleFonts.poppins(color: AppColors.textPrimary),
                  ),
                  const SizedBox(width: 16),
                  DropdownButton<bool>(
                    value: _currentLog.hasSupport,
                    items: const [
                      DropdownMenuItem(value: true, child: Text('Yes')),
                      DropdownMenuItem(value: false, child: Text('No')),
                    ],
                    onChanged: (value) => setState(() => _currentLog.hasSupport = value!),
                    style: GoogleFonts.poppins(color: AppColors.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _emotionalNotesController,
                decoration: InputDecoration(
                  labelText: '📝 Emotional notes',
                  hintText: 'e.g., feeling overwhelmed, need to talk',
                  prefixIcon: const Icon(Icons.edit_note, color: AppColors.primary),
                ),
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMedicationsSection() {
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
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '💊 Medications',
                style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'Pain medication:',
                    style: GoogleFonts.poppins(color: AppColors.textPrimary),
                  ),
                  const SizedBox(width: 16),
                  DropdownButton<bool>(
                    value: _currentLog.tookPainMeds,
                    items: const [
                      DropdownMenuItem(value: true, child: Text('Yes')),
                      DropdownMenuItem(value: false, child: Text('No')),
                    ],
                    onChanged: (value) => setState(() => _currentLog.tookPainMeds = value!),
                    style: GoogleFonts.poppins(color: AppColors.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'Stool softener:',
                    style: GoogleFonts.poppins(color: AppColors.textPrimary),
                  ),
                  const SizedBox(width: 16),
                  DropdownButton<bool>(
                    value: _currentLog.tookStoolSoftener,
                    items: const [
                      DropdownMenuItem(value: true, child: Text('Yes')),
                      DropdownMenuItem(value: false, child: Text('No')),
                    ],
                    onChanged: (value) => setState(() => _currentLog.tookStoolSoftener = value!),
                    style: GoogleFonts.poppins(color: AppColors.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _medNotesController,
                decoration: InputDecoration(
                  labelText: '📝 Medication notes',
                  hintText: 'e.g., took ibuprofen at 2pm',
                  prefixIcon: const Icon(Icons.medication, color: AppColors.primary),
                ),
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppointmentsSection() {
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
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📅 Appointments',
                style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'Had appointment today:',
                    style: GoogleFonts.poppins(color: AppColors.textPrimary),
                  ),
                  const SizedBox(width: 16),
                  DropdownButton<bool>(
                    value: _currentLog.hadAppointment,
                    items: const [
                      DropdownMenuItem(value: true, child: Text('Yes')),
                      DropdownMenuItem(value: false, child: Text('No')),
                    ],
                    onChanged: (value) => setState(() => _currentLog.hadAppointment = value!),
                    style: GoogleFonts.poppins(color: AppColors.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _appointmentNotesController,
                decoration: InputDecoration(
                  labelText: '📝 Appointment notes',
                  hintText: 'e.g., pediatrician, follow-up',
                  prefixIcon: const Icon(Icons.note, color: AppColors.primary),
                ),
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGeneralNotes() {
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
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📋 General Notes',
                style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _generalNotesController,
                decoration: InputDecoration(
                  hintText: 'Any other notes about today...',
                  prefixIcon: const Icon(Icons.note_alt, color: AppColors.primary),
                ),
                maxLines: 3,
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownRow<T>(
    String label,
    List<T> values,
    T currentValue,
    ValueChanged<T?> onChanged,
    String Function(T) labelBuilder,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: GoogleFonts.poppins(color: AppColors.textPrimary),
            ),
          ),
          Expanded(
            flex: 3,
            child: DropdownButton<T>(
              value: currentValue,
              isExpanded: true,
              items: values.map((v) {
                return DropdownMenuItem(
                  value: v,
                  child: Text(
                    labelBuilder(v),
                    style: GoogleFonts.poppins(color: AppColors.textPrimary),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
              style: GoogleFonts.poppins(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLatestSummary() {
    final log = _latestLog!;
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
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📊 Latest Log Summary',
                style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              Text(
                'Date: ${_formatDate(log.date)}',
                style: GoogleFonts.poppins(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              Text(
                'Lochia: ${_lochiaLabel(log.lochia)}',
                style: GoogleFonts.poppins(color: AppColors.textSecondary),
              ),
              Text(
                'Perineal pain: ${_painLabel(log.perinealPain)}',
                style: GoogleFonts.poppins(color: AppColors.textSecondary),
              ),
              Text(
                'C-section pain: ${_painLabel(log.incisionPain)}',
                style: GoogleFonts.poppins(color: AppColors.textSecondary),
              ),
              Text(
                'Breast pain: ${_painLabel(log.breastPain)}',
                style: GoogleFonts.poppins(color: AppColors.textSecondary),
              ),
              Text(
                'Mood: ${_moodLabel(log.mood)}',
                style: GoogleFonts.poppins(color: AppColors.textSecondary),
              ),
              Text(
                'Support: ${log.hasSupport ? '✅' : '❌'}',
                style: GoogleFonts.poppins(color: AppColors.textSecondary),
              ),
              Text(
                'Pain meds: ${log.tookPainMeds ? '✅' : '❌'}',
                style: GoogleFonts.poppins(color: AppColors.textSecondary),
              ),
              Text(
                'Stool softener: ${log.tookStoolSoftener ? '✅' : '❌'}',
                style: GoogleFonts.poppins(color: AppColors.textSecondary),
              ),
              if (log.generalNotes != null)
                Text(
                  'Notes: ${log.generalNotes}',
                  style: GoogleFonts.poppins(color: AppColors.textSecondary),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _lochiaLabel(LochiaLevel level) {
    switch (level) {
      case LochiaLevel.light: return '💧 Light';
      case LochiaLevel.moderate: return '💧💧 Moderate';
      case LochiaLevel.heavy: return '💧💧💧 Heavy';
    }
  }

  String _painLabel(PainLevel level) {
    switch (level) {
      case PainLevel.none: return '😊 None';
      case PainLevel.mild: return '😐 Mild';
      case PainLevel.moderate: return '😟 Moderate';
      case PainLevel.severe: return '😖 Severe';
    }
  }

  String _moodLabel(MoodLevel level) {
    switch (level) {
      case MoodLevel.good: return '😊 Good';
      case MoodLevel.okay: return '😐 Okay';
      case MoodLevel.low: return '😔 Low';
      case MoodLevel.anxious: return '😰 Anxious';
    }
  }

  Widget _buildInfoCard() {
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
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Why Track Postpartum Recovery?',
                    style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                '• 🤱 **Physical recovery**: Bleeding (lochia) typically lasts 2–6 weeks. Tracking helps you know what\'s normal and when to call your doctor.\n'
                '• ❤️ **Emotional health**: Baby blues affect up to 80% of new mothers. Persistent low mood may indicate postpartum depression.\n'
                '• 💊 **Medications**: Keeping track of pain meds and stool softeners ensures you stay comfortable and prevent constipation.\n'
                '• 📅 **Appointments**: Don\'t miss your postpartum checkup (usually at 6 weeks) or pediatrician visits.\n'
                '• **When to call the doctor**: Heavy bleeding (soaking a pad in an hour), severe pain, fever, or thoughts of harming yourself.',
                style: TextStyle(fontSize: 14, height: 1.5),
              ),
            ],
          ),
        ),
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
          '⚠️ This tracker is for informational purposes only. Always consult your healthcare provider with any concerns.',
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}