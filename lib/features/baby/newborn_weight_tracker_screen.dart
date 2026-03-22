import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:convert';
import 'dart:math';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and reusable widgets
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader & buildFeaterFooter

// ----------------------------------------------------------------------------
// Data Model (unchanged)
// ----------------------------------------------------------------------------
class WeightEntry {
  final DateTime date;
  final double weightKg;
  final String? notes;

  WeightEntry({required this.date, required this.weightKg, this.notes});

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'weightKg': weightKg,
    'notes': notes,
  };

  factory WeightEntry.fromJson(Map<String, dynamic> json) {
    return WeightEntry(
      date: DateTime.parse(json['date']),
      weightKg: json['weightKg'].toDouble(),
      notes: json['notes'],
    );
  }
}

// ----------------------------------------------------------------------------
// Main Screen – updated with premium design
// ----------------------------------------------------------------------------
class NewbornWeightTrackerScreen extends StatefulWidget {
  const NewbornWeightTrackerScreen({super.key});

  @override
  State<NewbornWeightTrackerScreen> createState() =>
      _NewbornWeightTrackerScreenState();
}

class _NewbornWeightTrackerScreenState
    extends State<NewbornWeightTrackerScreen> {
  List<WeightEntry> _entries = [];
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? data = prefs.getString('weight_entries');
      if (data != null) {
        final List<dynamic> decoded = jsonDecode(data);
        setState(() {
          _entries = decoded.map((item) => WeightEntry.fromJson(item)).toList();
          _entries.sort((a, b) => a.date.compareTo(b.date));
        });
      }
    } catch (e) {
      debugPrint('Failed to load entries: $e');
    }
  }

  Future<void> _saveEntries() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> jsonList = _entries
          .map((e) => e.toJson())
          .toList();
      await prefs.setString('weight_entries', jsonEncode(jsonList));
    } catch (e) {
      debugPrint('Failed to save entries: $e');
    }
  }

  void _addEntry() {
    final weightText = _weightController.text;
    if (weightText.isEmpty) {
      _showError('Please enter a weight.');
      return;
    }
    final weight = double.tryParse(weightText);
    if (weight == null || weight <= 0) {
      _showError('Please enter a valid weight in kg.');
      return;
    }

    final entry = WeightEntry(
      date: _selectedDate,
      weightKg: weight,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    setState(() {
      _entries.add(entry);
      _entries.sort((a, b) => a.date.compareTo(b.date));
      _weightController.clear();
      _notesController.clear();
      _selectedDate = DateTime.now();
    });
    _saveEntries();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ Weight logged: ${weight.toStringAsFixed(2)} kg'),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _deleteEntry(int index) {
    setState(() {
      _entries.removeAt(index);
    });
    _saveEntries();
  }

  void _clearAllEntries() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'Are you sure you want to delete all weight entries?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      setState(() {
        _entries.clear();
      });
      _saveEntries();
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: AppColors.primary,
      ),
    );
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
      });
    }
  }

  String _calculateGain() {
    if (_entries.length < 2) return '–';
    final latest = _entries.last;
    final previous = _entries[_entries.length - 2];
    final daysDiff = latest.date.difference(previous.date).inDays;
    if (daysDiff == 0) return '–';
    final gainPerDay = (latest.weightKg - previous.weightKg) / daysDiff;
    return '${(gainPerDay * 1000).toStringAsFixed(0)} g/day';
  }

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
                buildFeaterHeader(isMobile, context), // Reusable header
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 : 24,
                    vertical: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // const SizedBox(height: 16),
                      _buildPageHeader(isMobile),
                      const SizedBox(height: 24),

                      // Input card
                      _buildInputCard(isMobile),

                      const SizedBox(height: 24),

                      // Chart card (if enough data)
                      if (_entries.length >= 2) _buildChartCard(isMobile),

                      const SizedBox(height: 24),

                      // Summary card
                      _buildSummaryCard(isMobile),

                      const SizedBox(height: 24),

                      // Educational info card
                      _buildInfoCard(isMobile),

                      const SizedBox(height: 24),

                      // History header
                      _buildHistoryHeader(),

                      const SizedBox(height: 12),

                      // History list with animations
                      if (_entries.isNotEmpty)
                        _buildHistoryList()
                      else
                        Card(
                          elevation: 4,
                          shadowColor: AppColors.primary.withOpacity(0.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Center(
                              child: Text(
                                'No weight entries yet. Add your first measurement.',
                                style: GoogleFonts.poppins(
                                  color: AppColors.textSecondary,
                                ),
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
          '⚖️ Newborn Weight Tracker',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 28 : 36,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Track your baby’s weight gain and growth over time.',
          style: GoogleFonts.poppins(
            fontSize: isMobile ? 14 : 16,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildInputCard(bool isMobile) {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📝 Log New Weight',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          controller: _weightController,
                          decoration: InputDecoration(
                            labelText: '⚖️ Weight (kg)',
                            hintText: 'e.g., 3.5',
                            prefixIcon: const Icon(
                              Icons.monitor_weight,
                              color: AppColors.primary,
                            ),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: GoogleFonts.poppins(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 4,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _formatDate(_selectedDate),
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.calendar_today,
                                color: AppColors.primary,
                              ),
                              onPressed: _selectDate,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      labelText: '📝 Notes (optional)',
                      hintText: 'e.g., after feeding, time of day',
                      prefixIcon: const Icon(
                        Icons.edit_note,
                        color: AppColors.primary,
                      ),
                    ),
                    style: GoogleFonts.poppins(color: AppColors.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Center(
                child: ElevatedButton(
                  onPressed: _addEntry,
                  child: const Text('➕ Add Entry'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartCard(bool isMobile) {
    final spots = _entries.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.weightKg);
    }).toList();

    final minY = _entries.map((e) => e.weightKg).reduce(min) - 0.2;
    final maxY = _entries.map((e) => e.weightKg).reduce(max) + 0.2;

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
                '📈 Weight Progress',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          getTitlesWidget: (value, meta) {
                            return Text(
                              '${value.toStringAsFixed(1)} kg',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                              ),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            if (value.toInt() >= 0 &&
                                value.toInt() < spots.length) {
                              final date = _entries[value.toInt()].date;
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  DateFormat('MM/dd').format(date),
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: Border.all(color: AppColors.border),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: AppColors.primary,
                        barWidth: 3,
                        isStrokeCapRound: true,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.lightPeach,
                        ),
                      ),
                    ],
                    minY: minY,
                    maxY: maxY,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(bool isMobile) {
    final latestWeight = _entries.isNotEmpty ? _entries.last.weightKg : null;
    final gain = _calculateGain();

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
                '📊 Summary',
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
                  _summaryItem(
                    '📈 Latest',
                    latestWeight != null
                        ? '${latestWeight.toStringAsFixed(2)} kg'
                        : '–',
                  ),
                  _summaryItem('📉 Gain/day', gain),
                  _summaryItem('📋 Total entries', '${_entries.length}'),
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
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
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
                    'Why Track Newborn Weight?',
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
                '• ⚖️ **First week**: Newborns may lose up to 7–10% of birth weight, but should regain by day 10–14.\n'
                '• 📈 **Expected gain**: After the first week, babies typically gain 20–30 grams per day (about 150–200 grams per week).\n'
                '• Tracking helps ensure your baby is feeding well and growing properly.\n'
                '• Sudden changes in weight gain can signal feeding issues, illness, or other concerns.\n'
                '• **When to call the doctor**: If baby hasn\'t regained birth weight by 2 weeks, or consistently gains less than 20 g/day.',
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
          '📋 Weight History',
          style: GoogleFonts.playfairDisplay(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        if (_entries.isNotEmpty)
          TextButton.icon(
            onPressed: _clearAllEntries,
            icon: const Icon(
              Icons.delete_outline,
              color: AppColors.textSecondary,
            ),
            label: Text(
              'Clear All',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
      ],
    );
  }

  Widget _buildHistoryList() {
    return AnimationLimiter(
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _entries.length,
        itemBuilder: (ctx, index) {
          // Show in reverse order (newest first)
          final entry = _entries.reversed.toList()[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 500),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: Dismissible(
                  key: Key(
                    entry.date.toIso8601String() + entry.weightKg.toString(),
                  ),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) {
                    final originalIndex = _entries.indexOf(entry);
                    _deleteEntry(originalIndex);
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    elevation: 2,
                    shadowColor: AppColors.primary.withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.lightPeach,
                        child: const Text('⚖️', style: TextStyle(fontSize: 20)),
                      ),
                      title: Text(
                        '${entry.weightKg.toStringAsFixed(2)} kg',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        entry.notes ?? _formatDate(entry.date),
                        style: GoogleFonts.poppins(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      trailing: Text(
                        _formatDate(entry.date),
                        style: GoogleFonts.poppins(
                          color: AppColors.textSecondary,
                        ),
                      ),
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
          '⚠️ This tracker is for informational purposes only. Always consult your pediatrician about your baby\'s growth.',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppColors.textSecondary,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}


// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:fl_chart/fl_chart.dart';
// import 'dart:convert';
// import 'dart:math';

// void main() => runApp(const NewbornWeightTrackerApp());

// class NewbornWeightTrackerApp extends StatelessWidget {
//   const NewbornWeightTrackerApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: '⚖️ Newborn Weight Tracker',
//       debugShowCheckedModeBanner: false,
//       theme: _buildTheme(),
//       home: const NewbornWeightTrackerScreen(),
//     );
//   }

//   static ThemeData _buildTheme() {
//     final base = ThemeData.light();
//     return base.copyWith(
//       primaryColor: const Color(0xFFE86A6A),
//       scaffoldBackgroundColor: const Color(0xFFFDF8F5),
//       colorScheme: base.colorScheme.copyWith(
//         primary: const Color(0xFFE86A6A),
//         secondary: const Color(0xFF4A2C2C),
//       ),
//       appBarTheme: const AppBarTheme(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         foregroundColor: Color(0xFF4A2C2C),
//       ),
//       elevatedButtonTheme: ElevatedButtonThemeData(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: const Color(0xFFE86A6A),
//           foregroundColor: Colors.white,
//           minimumSize: const Size(180, 48),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(40),
//           ),
//           elevation: 4,
//           shadowColor: const Color(0xFFE86A6A).withOpacity(0.3),
//         ),
//       ),
//       cardTheme: CardThemeData(
//         elevation: 2,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(24),
//         ),
//         clipBehavior: Clip.antiAlias,
//         color: Colors.white,
//         margin: EdgeInsets.zero,
//       ),
//       inputDecorationTheme: InputDecorationTheme(
//         filled: true,
//         fillColor: const Color(0xFFF8F0ED),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(20),
//           borderSide: BorderSide.none,
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(20),
//           borderSide: BorderSide.none,
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(20),
//           borderSide: const BorderSide(color: Color(0xFFE86A6A), width: 1.5),
//         ),
//         contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//         labelStyle: const TextStyle(color: Color(0xFF7E5A5A), fontWeight: FontWeight.w500),
//       ),
//     );
//   }
// }

// // ----------------------------------------------------------------------------
// // Data Model
// // ----------------------------------------------------------------------------
// class WeightEntry {
//   final DateTime date;
//   final double weightKg;
//   final String? notes;

//   WeightEntry({required this.date, required this.weightKg, this.notes});

//   Map<String, dynamic> toJson() => {
//     'date': date.toIso8601String(),
//     'weightKg': weightKg,
//     'notes': notes,
//   };

//   factory WeightEntry.fromJson(Map<String, dynamic> json) {
//     return WeightEntry(
//       date: DateTime.parse(json['date']),
//       weightKg: json['weightKg'].toDouble(),
//       notes: json['notes'],
//     );
//   }
// }

// // ----------------------------------------------------------------------------
// // Main Screen
// // ----------------------------------------------------------------------------
// class NewbornWeightTrackerScreen extends StatefulWidget {
//   const NewbornWeightTrackerScreen({super.key});

//   @override
//   State<NewbornWeightTrackerScreen> createState() => _NewbornWeightTrackerScreenState();
// }

// class _NewbornWeightTrackerScreenState extends State<NewbornWeightTrackerScreen> {
//   List<WeightEntry> _entries = [];
//   final TextEditingController _weightController = TextEditingController();
//   final TextEditingController _notesController = TextEditingController();
//   DateTime _selectedDate = DateTime.now();

//   @override
//   void initState() {
//     super.initState();
//     _loadEntries();
//   }

//   // Load entries from SharedPreferences
//   Future<void> _loadEntries() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final String? data = prefs.getString('weight_entries');
//       if (data != null) {
//         final List<dynamic> decoded = jsonDecode(data);
//         setState(() {
//           _entries = decoded.map((item) => WeightEntry.fromJson(item)).toList();
//           _entries.sort((a, b) => a.date.compareTo(b.date)); // oldest first for chart
//         });
//       }
//     } catch (e) {
//       debugPrint('Failed to load entries: $e');
//     }
//   }

//   // Save entries to SharedPreferences
//   Future<void> _saveEntries() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final List<Map<String, dynamic>> jsonList = _entries.map((e) => e.toJson()).toList();
//       await prefs.setString('weight_entries', jsonEncode(jsonList));
//     } catch (e) {
//       debugPrint('Failed to save entries: $e');
//     }
//   }

//   void _addEntry() {
//     final weightText = _weightController.text;
//     if (weightText.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please enter a weight.')),
//       );
//       return;
//     }
//     final weight = double.tryParse(weightText);
//     if (weight == null || weight <= 0) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please enter a valid weight in kg.')),
//       );
//       return;
//     }

//     final entry = WeightEntry(
//       date: _selectedDate,
//       weightKg: weight,
//       notes: _notesController.text.isNotEmpty ? _notesController.text : null,
//     );

//     setState(() {
//       _entries.add(entry);
//       _entries.sort((a, b) => a.date.compareTo(b.date));
//       _weightController.clear();
//       _notesController.clear();
//       _selectedDate = DateTime.now(); // reset to today
//     });
//     _saveEntries();

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('✅ Weight logged: ${weight.toStringAsFixed(2)} kg'),
//         duration: const Duration(seconds: 2),
//       ),
//     );
//   }

//   void _deleteEntry(int index) {
//     setState(() {
//       _entries.removeAt(index);
//     });
//     _saveEntries();
//   }

//   void _clearAllEntries() async {
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Clear All Data'),
//         content: const Text('Are you sure you want to delete all weight entries?'),
//         actions: [
//           TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
//           TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
//         ],
//       ),
//     );
//     if (confirm == true) {
//       setState(() {
//         _entries.clear();
//       });
//       _saveEntries();
//     }
//   }

//   // Date picker
//   Future<void> _selectDate() async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: _selectedDate,
//       firstDate: DateTime(2020),
//       lastDate: DateTime.now(),
//     );
//     if (picked != null) {
//       setState(() {
//         _selectedDate = picked;
//       });
//     }
//   }

//   // Calculate daily gain (average between consecutive entries)
//   String _calculateGain() {
//     if (_entries.length < 2) return '–';
//     final latest = _entries.last;
//     final previous = _entries[_entries.length - 2];
//     final daysDiff = latest.date.difference(previous.date).inDays;
//     if (daysDiff == 0) return '–';
//     final gainPerDay = (latest.weightKg - previous.weightKg) / daysDiff;
//     return '${gainPerDay.toStringAsFixed(2)} g/day';
//   }

//   // Format date
//   String _formatDate(DateTime date) => DateFormat('MMM d, yyyy').format(date);

//   @override
//   Widget build(BuildContext context) {
//     final isDesktop = MediaQuery.of(context).size.width > 900;

//     return Scaffold(
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
//           child: Center(
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(maxWidth: 1200),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildHeader(),
//                   const SizedBox(height: 24),

//                   // Input card
//                   _buildInputCard(),

//                   const SizedBox(height: 24),

//                   // Chart card (if enough data)
//                   if (_entries.length >= 2) _buildChartCard(),

//                   const SizedBox(height: 24),

//                   // Summary card
//                   _buildSummaryCard(),

//                   const SizedBox(height: 24),

//                   // Educational info card
//                   _buildInfoCard(),

//                   const SizedBox(height: 24),

//                   // History header
//                   _buildHistoryHeader(),

//                   const SizedBox(height: 12),

//                   // History list
//                   if (_entries.isNotEmpty)
//                     _buildHistoryList()
//                   else
//                     const Card(
//                       child: Padding(
//                         padding: EdgeInsets.all(24),
//                         child: Center(child: Text('No weight entries yet. Add your first measurement.')),
//                       ),
//                     ),

//                   const SizedBox(height: 24),

//                   // Disclaimer
//                   _buildDisclaimer(),

//                   const SizedBox(height: 24),

//                   // Footer
//                   _buildFooter(),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           colors: [Color(0xFFFFE9E0), Color(0xFFFFF6F0)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(40),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.pink.withOpacity(0.1),
//             blurRadius: 30,
//             offset: const Offset(0, 15),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   '⚖️ Newborn Weight Tracker',
//                   style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: Color(0xFF4A2C2C)),
//                 ),
//                 const SizedBox(height: 12),
//                 Text(
//                   'Track your baby’s weight gain and growth over time.',
//                   style: TextStyle(fontSize: 16, color: Colors.grey[700]),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(width: 20),
//           Container(
//             width: 80,
//             height: 80,
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.5),
//               shape: BoxShape.circle,
//             ),
//             child: const Text('⚖️', style: TextStyle(fontSize: 45)),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildInputCard() {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text('📝 Log New Weight', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 Expanded(
//                   child: TextFormField(
//                     controller: _weightController,
//                     decoration: const InputDecoration(
//                       labelText: '⚖️ Weight (kg)',
//                       hintText: 'e.g., 3.5',
//                     ),
//                     keyboardType: const TextInputType.numberWithOptions(decimal: true),
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: Text(
//                           _formatDate(_selectedDate),
//                           style: const TextStyle(fontSize: 16),
//                         ),
//                       ),
//                       IconButton(
//                         icon: const Icon(Icons.calendar_today, color: Color(0xFFE86A6A)),
//                         onPressed: _selectDate,
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             TextField(
//               controller: _notesController,
//               decoration: const InputDecoration(
//                 labelText: '📝 Notes (optional)',
//                 hintText: 'e.g., after feeding, time of day',
//               ),
//             ),
//             const SizedBox(height: 24),
//             Center(
//               child: ElevatedButton(
//                 onPressed: _addEntry,
//                 child: const Text('➕ Add Entry'),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildChartCard() {
//     // Prepare data points
//     final spots = _entries.asMap().entries.map((entry) {
//       return FlSpot(entry.key.toDouble(), entry.value.weightKg);
//     }).toList();

//     // Calculate min and max for Y axis with some padding
//     final minY = _entries.map((e) => e.weightKg).reduce(min) - 0.2;
//     final maxY = _entries.map((e) => e.weightKg).reduce(max) + 0.2;

//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text('📈 Weight Progress', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
//             const SizedBox(height: 16),
//             SizedBox(
//               height: 200,
//               child: LineChart(
//                 LineChartData(
//                   gridData: const FlGridData(show: false),
//                   titlesData: FlTitlesData(
//                     leftTitles: const AxisTitles(
//                       sideTitles: SideTitles(showTitles: true, reservedSize: 40),
//                     ),
//                     bottomTitles: AxisTitles(
//                       sideTitles: SideTitles(
//                         showTitles: true,
//                         getTitlesWidget: (value, meta) {
//                           // Show every nth label to avoid clutter
//                           if (value.toInt() >= 0 && value.toInt() < spots.length) {
//                             final date = _entries[value.toInt()].date;
//                             return  Text(DateFormat('MM/dd').format(date));
//                           }
//                           return const Text('');
//                         },
//                       ),
//                     ),
//                   ),
//                   borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey.shade300)),
//                   lineBarsData: [
//                     LineChartBarData(
//                       spots: spots,
//                       isCurved: true,
//                       color: const Color(0xFFE86A6A),
//                       barWidth: 3,
//                       isStrokeCapRound: true,
//                       dotData: const FlDotData(show: true),
//                       belowBarData: BarAreaData(show: true, color: const Color(0xFFFFE9E0)),
//                     ),
//                   ],
//                   minY: minY,
//                   maxY: maxY,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSummaryCard() {
//     final latestWeight = _entries.isNotEmpty ? _entries.last.weightKg : null;
//     final gain = _calculateGain();

//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text('📊 Summary', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
//             const SizedBox(height: 16),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _summaryItem('📈 Latest', latestWeight != null ? '${latestWeight.toStringAsFixed(2)} kg' : '–'),
//                 _summaryItem('📉 Gain/day', gain),
//                 _summaryItem('📋 Total entries', '${_entries.length}'),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _summaryItem(String label, String value) {
//     return Column(
//       children: [
//         Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
//         const SizedBox(height: 4),
//         Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
//       ],
//     );
//   }

//   // Educational info card explaining why tracking weight is important
//   Widget _buildInfoCard() {
//     return Card(
//       color: Colors.blue.shade50,
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: const [
//                 Icon(Icons.info_outline, color: Color(0xFFE86A6A)),
//                 SizedBox(width: 8),
//                 Text('Why Track Newborn Weight?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
//               ],
//             ),
//             const SizedBox(height: 12),
//             const Text(
//               '• ⚖️ **First week**: Newborns may lose up to 7–10% of birth weight, but should regain by day 10–14.\n'
//               '• 📈 **Expected gain**: After the first week, babies typically gain 20–30 grams per day (about 150–200 grams per week).\n'
//               '• Tracking helps ensure your baby is feeding well and growing properly.\n'
//               '• Sudden changes in weight gain can signal feeding issues, illness, or other concerns.\n'
//               '• **When to call the doctor**: If baby hasn\'t regained birth weight by 2 weeks, or consistently gains less than 20 g/day.',
//               style: TextStyle(fontSize: 14, height: 1.5),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildHistoryHeader() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         const Text('📋 Weight History', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
//         if (_entries.isNotEmpty)
//           TextButton.icon(
//             onPressed: _clearAllEntries,
//             icon: const Icon(Icons.delete_outline, color: Colors.grey),
//             label: const Text('Clear All', style: TextStyle(color: Colors.grey)),
//           ),
//       ],
//     );
//   }

//   Widget _buildHistoryList() {
//     return ListView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       itemCount: _entries.length,
//       itemBuilder: (ctx, index) {
//         // Show in reverse order (newest first)
//         final entry = _entries.reversed.toList()[index];
//         return Dismissible(
//           key: Key(entry.date.toIso8601String() + entry.weightKg.toString()),
//           direction: DismissDirection.endToStart,
//           background: Container(
//             alignment: Alignment.centerRight,
//             padding: const EdgeInsets.only(right: 20),
//             color: Colors.red,
//             child: const Icon(Icons.delete, color: Colors.white),
//           ),
//           onDismissed: (direction) {
//             final originalIndex = _entries.indexOf(entry);
//             _deleteEntry(originalIndex);
//           },
//           child: Card(
//             margin: const EdgeInsets.only(bottom: 8),
//             child: ListTile(
//               leading: CircleAvatar(
//                 backgroundColor: const Color(0xFFFFE9E0),
//                 child: const Text('⚖️', style: TextStyle(fontSize: 20)),
//               ),
//               title: Text('${entry.weightKg.toStringAsFixed(2)} kg'),
//               subtitle: Text(entry.notes ?? _formatDate(entry.date)),
//               trailing: Text(_formatDate(entry.date)),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildDisclaimer() {
//     return Card(
//       color: Colors.grey.shade100,
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: const Text(
//           '⚠️ This tracker is for informational purposes only. Always consult your pediatrician about your baby\'s growth.',
//           style: TextStyle(fontSize: 14, color: Colors.grey, fontStyle: FontStyle.italic),
//           textAlign: TextAlign.center,
//         ),
//       ),
//     );
//   }

//   Widget _buildFooter() {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 30),
//       child: Wrap(
//         alignment: WrapAlignment.center,
//         spacing: 20,
//         runSpacing: 10,
//         children: const [
//           Text('© HealthTools', style: TextStyle(color: Colors.grey)),
//           Text('•', style: TextStyle(color: Colors.grey)),
//           Text('⚖️ Newborn Weight', style: TextStyle(color: Color(0xFFE86A6A))),
//           Text('•', style: TextStyle(color: Colors.grey)),
//           Text('🔒 Privacy Policy', style: TextStyle(color: Color(0xFFE86A6A))),
//         ],
//       ),
//     );
//   }
// }