import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// Import your app's theme and reusable widgets
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader & buildFeaterFooter

// ----------------------------------------------------------------------------
// Calculation logic (unchanged)
// ----------------------------------------------------------------------------
class OvulationService {
  static DateTime normalize(DateTime date) => DateTime(date.year, date.month, date.day);

  static ({DateTime ovulation, DateTime fertileStart, DateTime fertileEnd, DateTime nextPeriod}) calculate(
    DateTime lmp,
    int cycleLength,
  ) {
    final nextPeriod = normalize(lmp.add(Duration(days: cycleLength)));
    final ovulation = normalize(nextPeriod.subtract(const Duration(days: 14)));
    final fertileStart = normalize(ovulation.subtract(const Duration(days: 5)));
    final fertileEnd = normalize(ovulation);
    return (
      ovulation: ovulation,
      fertileStart: fertileStart,
      fertileEnd: fertileEnd,
      nextPeriod: nextPeriod,
    );
  }
}

// ----------------------------------------------------------------------------
// Main Screen – updated with premium design
// ----------------------------------------------------------------------------
class OvulationCalculatorScreen extends StatefulWidget {
  const OvulationCalculatorScreen({super.key});

  @override
  State<OvulationCalculatorScreen> createState() => _OvulationCalculatorScreenState();
}

class _OvulationCalculatorScreenState extends State<OvulationCalculatorScreen> {
  DateTime? _lmpDate;
  int _cycleLength = 28;

  DateTime? _ovulation;
  DateTime? _fertileStart;
  DateTime? _fertileEnd;
  DateTime? _nextPeriod;

  @override
  void initState() {
    super.initState();
    _lmpDate = DateTime.now().subtract(const Duration(days: 10));
  }

  void _calculate() {
    if (_lmpDate == null) {
      _showError('Please select the first day of your last period.');
      return;
    }
    if (_cycleLength < 21 || _cycleLength > 35) {
      _showError('Cycle length must be between 21 and 35 days.');
      return;
    }

    final result = OvulationService.calculate(_lmpDate!, _cycleLength);
    setState(() {
      _ovulation = result.ovulation;
      _fertileStart = result.fertileStart;
      _fertileEnd = result.fertileEnd;
      _nextPeriod = result.nextPeriod;
    });
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.poppins()),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Future<void> _selectLmpDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _lmpDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _lmpDate = picked);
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
                Padding(
   padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: 24),
                         child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // const SizedBox(height: 16),
                      _buildPageHeader(isMobile),
                      const SizedBox(height: 24),
                  
                      // Input card
                      _buildInputCard(),
                  
                      const SizedBox(height: 24),
                  
                      // Results card
                      if (_ovulation != null) _buildResultsCard(),
                  
                      const SizedBox(height: 24),
                  
                      // Educational card
                      _buildInfoCard(isMobile),
                  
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
          '🥚 Ovulation Calculator',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 28 : 36,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Find your fertile window and ovulation day to maximise your chances of conception.',
          style: GoogleFonts.poppins(
            fontSize: isMobile ? 14 : 16,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildInputCard() {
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
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📋 Your cycle details',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),

              // LMP picker
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '📅 Last Menstrual Period',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                subtitle: Text(
                  _lmpDate == null ? 'Select date' : DateFormat('dd MMM yyyy').format(_lmpDate!),
                  style: GoogleFonts.poppins(color: AppColors.textSecondary),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.calendar_today, color: AppColors.primary),
                  onPressed: _selectLmpDate,
                ),
              ),
              const SizedBox(height: 16),

              // Cycle length and button
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      initialValue: _cycleLength.toString(),
                      decoration: InputDecoration(
                        labelText: '🔄 Average Cycle Length (days)',
                        prefixIcon: const Icon(Icons.repeat, color: AppColors.primary),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: GoogleFonts.poppins(color: AppColors.textPrimary),
                      onChanged: (val) => setState(() => _cycleLength = int.tryParse(val) ?? 28),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _calculate,
                      child: const Text('🔍 Calculate'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsCard() {
    final results = [
      {'icon': Icons.calendar_today, 'label': '🥚 Ovulation Date', 'value': DateFormat('dd MMM yyyy').format(_ovulation!)},
      {'icon': Icons.date_range, 'label': '🌸 Fertile Window', 'value': '${DateFormat('dd MMM').format(_fertileStart!)} – ${DateFormat('dd MMM').format(_fertileEnd!)}'},
      {'icon': Icons.event, 'label': '📅 Next Period', 'value': DateFormat('dd MMM yyyy').format(_nextPeriod!)},
    ];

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
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📊 Your Results',
                style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),

              ...results.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Icon(item['icon'] as IconData, color: AppColors.primary, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['label'] as String,
                            style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
                          ),
                          Text(
                            item['value'] as String,
                            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),

              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lightPeach,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Text('💡', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'The fertile window includes the 5 days before ovulation and ovulation day itself.',
                        style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
                    'Understanding Ovulation',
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
                '• 🥚 Ovulation is the release of a mature egg from the ovary, usually 14 days before your next period.\n'
                '• 🌸 The fertile window is the 6‑day period ending on ovulation day – this is when intercourse is most likely to lead to pregnancy.\n'
                '• 📊 Cycle length can vary; a regular cycle (21–35 days) makes prediction more accurate.\n'
                '• 🩸 If your cycles are irregular, tracking ovulation with LH strips or BBT can help.',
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
        padding: const EdgeInsets.all(16),
        child: Text(
          '⚠️ This calculator provides estimates based on average cycle lengths and may not be accurate for irregular cycles. For personalised advice, consult your healthcare provider.',
          style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}