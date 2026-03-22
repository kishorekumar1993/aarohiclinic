import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and reusable widgets
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader & buildFeaterFooter

// ----------------------------------------------------------------------------
// Calculation logic (unchanged)
// ----------------------------------------------------------------------------
class FertileWindowCalculator {
  static DateTime normalize(DateTime date) => DateTime(date.year, date.month, date.day);

  static ({DateTime ovulation, DateTime fertileStart, DateTime fertileEnd}) calculate(DateTime lmp, int cycleLength) {
    final ovulation = normalize(lmp.add(Duration(days: cycleLength - 14)));
    final fertileStart = normalize(ovulation.subtract(const Duration(days: 5)));
    final fertileEnd = normalize(ovulation);
    return (ovulation: ovulation, fertileStart: fertileStart, fertileEnd: fertileEnd);
  }

  static DateTime pregnancyTestDate(DateTime ovulation) => normalize(ovulation.add(const Duration(days: 14)));

  static List<DateTime> bestDays(DateTime fertileStart, DateTime fertileEnd) {
    final List<DateTime> days = [];
    for (int i = 2; i >= 0; i--) {
      days.add(normalize(fertileEnd.subtract(Duration(days: i))));
    }
    return days;
  }
}

// ----------------------------------------------------------------------------
// Main Screen – updated with premium design
// ----------------------------------------------------------------------------
class FertileWindowScreen extends StatefulWidget {
  const FertileWindowScreen({super.key});

  @override
  State<FertileWindowScreen> createState() => _FertileWindowScreenState();
}

class _FertileWindowScreenState extends State<FertileWindowScreen> {
  DateTime? _lmpDate;
  final TextEditingController _cycleController = TextEditingController();
  int _cycleLength = 28;

  DateTime? _ovulation;
  DateTime? _fertileStart;
  DateTime? _fertileEnd;
  DateTime? _pregnancyTest;
  List<DateTime> _bestDays = [];

  @override
  void initState() {
    super.initState();
    _lmpDate = DateTime(2026, 3, 10);
    _cycleController.text = '28';
    _calculate();
  }

  void _calculate() {
    if (_lmpDate == null) {
      _showError('Please select the first day of your last period.');
      return;
    }

    final cycleText = _cycleController.text;
    if (cycleText.isEmpty) {
      _showError('Please enter your cycle length.');
      return;
    }
    final cycle = int.tryParse(cycleText);
    if (cycle == null || cycle < 21 || cycle > 35) {
      _showError('Cycle length must be between 21 and 35 days.');
      return;
    }
    _cycleLength = cycle;

    final result = FertileWindowCalculator.calculate(_lmpDate!, _cycleLength);
    setState(() {
      _ovulation = result.ovulation;
      _fertileStart = result.fertileStart;
      _fertileEnd = result.fertileEnd;
      _pregnancyTest = FertileWindowCalculator.pregnancyTestDate(result.ovulation);
      _bestDays = FertileWindowCalculator.bestDays(result.fertileStart, result.fertileEnd);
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
      setState(() {
        _lmpDate = picked;
      });
      _calculate();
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
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildFeaterHeader(isMobile, context),
                  const SizedBox(height: 16),
                  _buildPageHeader(isMobile),
                  const SizedBox(height: 24),

                  // Input card
                  _buildInputCard(),

                  const SizedBox(height: 24),

                  // Results card
                  if (_ovulation != null) _buildResultCard(isMobile),

                  const SizedBox(height: 40),

                  // Educational content
                  _buildInfoCard(isMobile),

                  const SizedBox(height: 40),

                  // Footer
                  buildFeaterFooter(context),
                ],
              ),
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
          '📅 Fertile Window Calculator',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 28 : 32,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Estimate your most fertile days to maximize your chances of conception.',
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
          padding: const EdgeInsets.all(28),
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
              const SizedBox(height: 24),

              // LMP picker
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '📅 Last Menstrual Period',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _selectLmpDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _lmpDate != null ? DateFormat('MMM d, yyyy').format(_lmpDate!) : 'Select date',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: _lmpDate != null ? AppColors.textPrimary : AppColors.textSecondary,
                            ),
                          ),
                          const Icon(Icons.calendar_today, color: AppColors.primary, size: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Cycle length
              TextFormField(
                controller: _cycleController,
                decoration: InputDecoration(
                  labelText: '🔄 Cycle Length (days)',
                  prefixIcon: const Icon(Icons.repeat, color: AppColors.primary),
                ),
                keyboardType: TextInputType.number,
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 28),

              Center(
                child: ElevatedButton(
                  onPressed: _calculate,
                  child: const Text('🔍 Calculate'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard(bool isMobile) {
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
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📊 Your Fertile Window',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),

              AnimationLimiter(
                child: Column(
                  children: [
                    _buildResultRow('🥚 Ovulation Date', DateFormat('dd MMM yyyy').format(_ovulation!)),
                    const SizedBox(height: 12),
                    _buildResultRow('🌸 Fertile Window', '${DateFormat('dd MMM').format(_fertileStart!)} – ${DateFormat('dd MMM').format(_fertileEnd!)}'),
                    const SizedBox(height: 12),
                    _buildResultRow('📆 Pregnancy Test', DateFormat('dd MMM yyyy').format(_pregnancyTest!)),
                  ]
                  .asMap()
                  .entries
                  .map((entry) => AnimationConfiguration.staggeredList(
                        position: entry.key,
                        duration: const Duration(milliseconds: 500),
                        child: SlideAnimation(
                          verticalOffset: 30.0,
                          child: FadeInAnimation(child: entry.value),
                        ),
                      ))
                  .toList(),
                ),
              ),
              const SizedBox(height: 16),

              // Best days as chips
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lightPeach,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '✨ Best Days for Conception',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _bestDays.map((d) => Chip(
                        label: Text(
                          DateFormat('dd MMM').format(d),
                          style: GoogleFonts.poppins(),
                        ),
                        avatar: const Icon(Icons.favorite, color: Colors.pink, size: 16),
                        backgroundColor: Colors.pink.shade50,
                      )).toList(),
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

  Widget _buildResultRow(String label, String value) {
    return Row(
      children: [
        Expanded(flex: 2, child: Text(label, style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary))),
        Expanded(flex: 2, child: Text(value, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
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
            children: [
              Text(
                '📚 Understanding Your Fertile Window',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Ovulation usually occurs about 14 days before your next period. '
                'The fertile window includes the five days before ovulation and the day of ovulation itself. '
                'The highest chances of conception are in the last three days of this window.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 14, height: 1.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  '⚠ This calculator estimates your fertile window based on typical cycle patterns. '
                  'Actual ovulation timing may vary. Consult a healthcare professional for medical advice.',
                  style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}