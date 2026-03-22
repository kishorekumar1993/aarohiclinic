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
// Data Models (unchanged)
// ----------------------------------------------------------------------------
enum DiaperType { wet, dirty, both }

class DiaperLog {
  final DateTime timestamp;
  final DiaperType type;
  final String? notes;

  DiaperLog({required this.timestamp, required this.type, this.notes});

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toIso8601String(),
        'type': type.index,
        'notes': notes,
      };

  factory DiaperLog.fromJson(Map<String, dynamic> json) {
    return DiaperLog(
      timestamp: DateTime.parse(json['timestamp']),
      type: DiaperType.values[json['type']],
      notes: json['notes'],
    );
  }
}

// ----------------------------------------------------------------------------
// Main Screen – updated with premium design
// ----------------------------------------------------------------------------
class DiaperTrackerScreen extends StatefulWidget {
  const DiaperTrackerScreen({super.key});

  @override
  State<DiaperTrackerScreen> createState() => _DiaperTrackerScreenState();
}

class _DiaperTrackerScreenState extends State<DiaperTrackerScreen> {
  List<DiaperLog> _logs = [];
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? data = prefs.getString('diaper_logs');
      if (data != null) {
        final List<dynamic> decoded = jsonDecode(data);
        setState(() {
          _logs = decoded.map((item) => DiaperLog.fromJson(item)).toList();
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
      await prefs.setString('diaper_logs', jsonEncode(jsonList));
    } catch (e) {
      debugPrint('Failed to save logs: $e');
    }
  }

  void _addLog(DiaperType type) {
    final log = DiaperLog(
      timestamp: DateTime.now(),
      type: type,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );
    setState(() {
      _logs.insert(0, log);
      _notesController.clear();
    });
    _saveLogs();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ ${_typeEmoji(type)} logged at ${DateFormat('h:mm a').format(log.timestamp)}'),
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
        content: const Text('Are you sure you want to delete all diaper logs?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
        ],
      ),
    );
    if (confirm == true) {
      setState(() {
        _logs.clear();
      });
      _saveLogs();
    }
  }

  int get _todayLogCount {
    final now = DateTime.now();
    return _logs.where((l) =>
      l.timestamp.year == now.year &&
      l.timestamp.month == now.month &&
      l.timestamp.day == now.day
    ).length;
  }

  Map<DiaperType, int> get _todayTypeCounts {
    final now = DateTime.now();
    final todayLogs = _logs.where((l) =>
      l.timestamp.year == now.year &&
      l.timestamp.month == now.month &&
      l.timestamp.day == now.day
    );
    return {
      DiaperType.wet: todayLogs.where((l) => l.type == DiaperType.wet).length,
      DiaperType.dirty: todayLogs.where((l) => l.type == DiaperType.dirty).length,
      DiaperType.both: todayLogs.where((l) => l.type == DiaperType.both).length,
    };
  }

  String _typeEmoji(DiaperType type) {
    switch (type) {
      case DiaperType.wet:
        return '💧';
      case DiaperType.dirty:
        return '💩';
      case DiaperType.both:
        return '💧💩';
    }
  }

  String _typeName(DiaperType type) {
    switch (type) {
      case DiaperType.wet:
        return 'Wet';
      case DiaperType.dirty:
        return 'Dirty';
      case DiaperType.both:
        return 'Both';
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    final typeCounts = _todayTypeCounts;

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
                      // const SizedBox(height: 16),
                      _buildPageHeader(isMobile),
                      const SizedBox(height: 24),
                  
                      // Log input card
                      _buildInputCard(isMobile),
                  
                      const SizedBox(height: 24),
                  
                      // Daily summary
                      _buildSummaryCard(typeCounts, isMobile),
                  
                      const SizedBox(height: 24),
                  
                      // Informational card: Why track diapers?
                      _buildInfoCard(isMobile),
                  
                      const SizedBox(height: 24),
                  
                      // History header
                      _buildHistoryHeader(),
                  
                      const SizedBox(height: 12),
                  
                      // History list with animations
                      if (_logs.isNotEmpty)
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
                                'No diaper changes logged yet. Tap a button above to log.',
                                style: GoogleFonts.poppins(color: AppColors.textSecondary),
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
          '🧷 Diaper Tracker',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 28 : 36,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Track wet and dirty diapers to monitor your baby\'s health.',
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
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _buildLogButton(DiaperType.wet, '💧 Wet'),
                  _buildLogButton(DiaperType.dirty, '💩 Dirty'),
                  _buildLogButton(DiaperType.both, '💧💩 Both'),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: '📝 Notes (optional)',
                  hintText: 'e.g., unusual color, time of day',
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

  Widget _buildLogButton(DiaperType type, String label) {
    return ElevatedButton(
      onPressed: () => _addLog(type),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(100, 60),
      ),
      child: Text(label, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildSummaryCard(Map<DiaperType, int> counts, bool isMobile) {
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
                  _summaryItem('💧 Wet', '${counts[DiaperType.wet]}'),
                  _summaryItem('💩 Dirty', '${counts[DiaperType.dirty]}'),
                  _summaryItem('💧💩 Both', '${counts[DiaperType.both]}'),
                ],
              ),
              const Divider(height: 24, color: AppColors.border),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _summaryItem('📈 Total', '$_todayLogCount'),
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
                    'Why Track Diapers?',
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
                '• 💧 **Wet diapers** show your baby is getting enough fluids. Newborns should have at least 4–6 wet diapers per day after the first week.\n'
                '• 💩 **Dirty diapers** indicate proper digestion. Meconium (first stools) should transition to yellow/seedy by day 4–5.\n'
                '• Changes in frequency, color, or consistency can signal dehydration, infection, or feeding issues.\n'
                '• Tracking helps you notice patterns and provides valuable information for your pediatrician.\n'
                '• **When to call the doctor**: Fewer than 4 wet diapers in 24 hours, blood in stool, or extreme fussiness.',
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
          '📋 Recent Diaper Changes',
          style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        if (_logs.isNotEmpty)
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
        itemCount: _logs.length > 5 ? 5 : _logs.length,
        itemBuilder: (ctx, index) {
          final log = _logs[index];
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
                        log.type == DiaperType.wet ? '💧' : log.type == DiaperType.dirty ? '💩' : '💧💩',
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                    title: Text(
                      DateFormat('h:mm a').format(log.timestamp),
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    subtitle: Text(
                      log.notes ?? _typeName(log.type),
                      style: GoogleFonts.poppins(color: AppColors.textSecondary),
                    ),
                    trailing: Text(
                      DateFormat('MMM d').format(log.timestamp),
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
          '⚠️ This tracker is for informational purposes only. Consult your pediatrician if you have concerns about your baby\'s diaper output.',
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'dart:convert';

// void main() => runApp(const DiaperTrackerApp());

// class DiaperTrackerApp extends StatelessWidget {
//   const DiaperTrackerApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: '🧷 Diaper Tracker',
//       debugShowCheckedModeBanner: false,
//       theme: _buildTheme(),
//       home: const DiaperTrackerScreen(),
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
// // Data Models
// // ----------------------------------------------------------------------------
// enum DiaperType { wet, dirty, both }

// class DiaperLog {
//   final DateTime timestamp;
//   final DiaperType type;
//   final String? notes;

//   DiaperLog({required this.timestamp, required this.type, this.notes});

//   Map<String, dynamic> toJson() => {
//     'timestamp': timestamp.toIso8601String(),
//     'type': type.index,
//     'notes': notes,
//   };

//   factory DiaperLog.fromJson(Map<String, dynamic> json) {
//     return DiaperLog(
//       timestamp: DateTime.parse(json['timestamp']),
//       type: DiaperType.values[json['type']],
//       notes: json['notes'],
//     );
//   }
// }

// // ----------------------------------------------------------------------------
// // Main Screen
// // ----------------------------------------------------------------------------
// class DiaperTrackerScreen extends StatefulWidget {
//   const DiaperTrackerScreen({super.key});

//   @override
//   State<DiaperTrackerScreen> createState() => _DiaperTrackerScreenState();
// }

// class _DiaperTrackerScreenState extends State<DiaperTrackerScreen> {
//   List<DiaperLog> _logs = [];
//   final TextEditingController _notesController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     _loadLogs();
//   }

//   // Load logs from SharedPreferences
//   Future<void> _loadLogs() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final String? data = prefs.getString('diaper_logs');
//       if (data != null) {
//         final List<dynamic> decoded = jsonDecode(data);
//         setState(() {
//           _logs = decoded.map((item) => DiaperLog.fromJson(item)).toList();
//         });
//       }
//     } catch (e) {
//       debugPrint('Failed to load logs: $e');
//     }
//   }

//   // Save logs to SharedPreferences
//   Future<void> _saveLogs() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final List<Map<String, dynamic>> jsonList = _logs.map((l) => l.toJson()).toList();
//       await prefs.setString('diaper_logs', jsonEncode(jsonList));
//     } catch (e) {
//       debugPrint('Failed to save logs: $e');
//     }
//   }

//   void _addLog(DiaperType type) {
//     final log = DiaperLog(
//       timestamp: DateTime.now(),
//       type: type,
//       notes: _notesController.text.isNotEmpty ? _notesController.text : null,
//     );
//     setState(() {
//       _logs.insert(0, log); // newest first
//       _notesController.clear();
//     });
//     _saveLogs();

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('✅ ${_typeEmoji(type)} logged at ${DateFormat('h:mm a').format(log.timestamp)}'),
//         duration: const Duration(seconds: 2),
//       ),
//     );
//   }

//   void _clearHistory() async {
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Clear History'),
//         content: const Text('Are you sure you want to delete all diaper logs?'),
//         actions: [
//           TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
//           TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
//         ],
//       ),
//     );
//     if (confirm == true) {
//       setState(() {
//         _logs.clear();
//       });
//       _saveLogs();
//     }
//   }

//   // Daily summary calculations
//   int get _todayLogCount {
//     final now = DateTime.now();
//     return _logs.where((l) =>
//       l.timestamp.year == now.year &&
//       l.timestamp.month == now.month &&
//       l.timestamp.day == now.day
//     ).length;
//   }

//   Map<DiaperType, int> get _todayTypeCounts {
//     final now = DateTime.now();
//     final todayLogs = _logs.where((l) =>
//       l.timestamp.year == now.year &&
//       l.timestamp.month == now.month &&
//       l.timestamp.day == now.day
//     );
//     return {
//       DiaperType.wet: todayLogs.where((l) => l.type == DiaperType.wet).length,
//       DiaperType.dirty: todayLogs.where((l) => l.type == DiaperType.dirty).length,
//       DiaperType.both: todayLogs.where((l) => l.type == DiaperType.both).length,
//     };
//   }

//   String _typeEmoji(DiaperType type) {
//     switch (type) {
//       case DiaperType.wet:
//         return '💧';
//       case DiaperType.dirty:
//         return '💩';
//       case DiaperType.both:
//         return '💧💩';
//     }
//   }

//   String _typeName(DiaperType type) {
//     switch (type) {
//       case DiaperType.wet:
//         return 'Wet';
//       case DiaperType.dirty:
//         return 'Dirty';
//       case DiaperType.both:
//         return 'Both';
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final typeCounts = _todayTypeCounts;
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

//                   // Log input card
//                   _buildInputCard(),

//                   const SizedBox(height: 24),

//                   // Daily summary
//                   _buildSummaryCard(typeCounts),

//                   const SizedBox(height: 24),

//                   // Informational card: Why track diapers?
//                   _buildInfoCard(),

//                   const SizedBox(height: 24),

//                   // History header
//                   _buildHistoryHeader(),

//                   const SizedBox(height: 12),

//                   // History list
//                   if (_logs.isNotEmpty)
//                     _buildHistoryList()
//                   else
//                     const Card(
//                       child: Padding(
//                         padding: EdgeInsets.all(24),
//                         child: Center(child: Text('No diaper changes logged yet. Tap a button above to log.')),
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
//                   '🧷 Diaper Tracker',
//                   style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: Color(0xFF4A2C2C)),
//                 ),
//                 const SizedBox(height: 12),
//                 Text(
//                   'Track wet and dirty diapers to monitor your baby\'s health.',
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
//             child: const Text('🧷', style: TextStyle(fontSize: 45)),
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
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 _buildLogButton(DiaperType.wet, '💧 Wet'),
//                 _buildLogButton(DiaperType.dirty, '💩 Dirty'),
//                 _buildLogButton(DiaperType.both, '💧💩 Both'),
//               ],
//             ),
//             const SizedBox(height: 16),
//             TextField(
//               controller: _notesController,
//               decoration: const InputDecoration(
//                 labelText: '📝 Notes (optional)',
//                 hintText: 'e.g., unusual color, time of day',
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildLogButton(DiaperType type, String label) {
//     return ElevatedButton(
//       onPressed: () => _addLog(type),
//       style: ElevatedButton.styleFrom(
//         minimumSize: const Size(100, 60),
//       ),
//       child: Text(label, style: const TextStyle(fontSize: 18)),
//     );
//   }

//   Widget _buildSummaryCard(Map<DiaperType, int> counts) {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text('📊 Today\'s Summary', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
//             const SizedBox(height: 16),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _summaryItem('💧 Wet', '${counts[DiaperType.wet]}'),
//                 _summaryItem('💩 Dirty', '${counts[DiaperType.dirty]}'),
//                 _summaryItem('💧💩 Both', '${counts[DiaperType.both]}'),
//               ],
//             ),
//             const Divider(height: 24),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 _summaryItem('📈 Total', '$_todayLogCount'),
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
//         Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
//       ],
//     );
//   }

//   // New informational card explaining why tracking diapers is important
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
//                 Text('Why Track Diapers?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
//               ],
//             ),
//             const SizedBox(height: 12),
//             const Text(
//               '• 💧 **Wet diapers** show your baby is getting enough fluids. Newborns should have at least 4–6 wet diapers per day after the first week.\n'
//               '• 💩 **Dirty diapers** indicate proper digestion. Meconium (first stools) should transition to yellow/seedy by day 4–5.\n'
//               '• Changes in frequency, color, or consistency can signal dehydration, infection, or feeding issues.\n'
//               '• Tracking helps you notice patterns and provides valuable information for your pediatrician.\n'
//               '• **When to call the doctor**: Fewer than 4 wet diapers in 24 hours, blood in stool, or extreme fussiness.',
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
//         const Text('📋 Recent Diaper Changes', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
//         if (_logs.isNotEmpty)
//           TextButton.icon(
//             onPressed: _clearHistory,
//             icon: const Icon(Icons.delete_outline, color: Colors.grey),
//             label: const Text('Clear', style: TextStyle(color: Colors.grey)),
//           ),
//       ],
//     );
//   }

//   Widget _buildHistoryList() {
//     return ListView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       itemCount: _logs.length > 5 ? 5 : _logs.length,
//       itemBuilder: (ctx, index) {
//         final log = _logs[index];
//         return Card(
//           margin: const EdgeInsets.only(bottom: 8),
//           child: ListTile(
//             leading: CircleAvatar(
//               backgroundColor: const Color(0xFFFFE9E0),
//               child: Text(
//                 log.type == DiaperType.wet ? '💧' : log.type == DiaperType.dirty ? '💩' : '💧💩',
//                 style: const TextStyle(fontSize: 20),
//               ),
//             ),
//             title: Text(DateFormat('h:mm a').format(log.timestamp)),
//             subtitle: Text(log.notes ?? _typeName(log.type)),
//             trailing: Text(DateFormat('MMM d').format(log.timestamp)),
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
//           '⚠️ This tracker is for informational purposes only. Consult your pediatrician if you have concerns about your baby\'s diaper output.',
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
//           Text('🧷 Diaper Tracker', style: TextStyle(color: Color(0xFFE86A6A))),
//           Text('•', style: TextStyle(color: Colors.grey)),
//           Text('🔒 Privacy Policy', style: TextStyle(color: Color(0xFFE86A6A))),
//         ],
//       ),
//     );
//   }
// }