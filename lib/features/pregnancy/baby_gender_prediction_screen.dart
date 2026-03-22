import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and colors
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader and buildFeaterFooter

// ----------------------------------------------------------------------------
// Chinese Gender Chart Service – same as before
// ----------------------------------------------------------------------------
class ChineseGenderChart {
  static const Map<int, Map<int, String>> _chart = {
    18: {1: 'Girl', 2: 'Girl', 3: 'Boy', 4: 'Boy', 5: 'Boy', 6: 'Boy', 7: 'Boy', 8: 'Boy', 9: 'Boy', 10: 'Boy', 11: 'Boy', 12: 'Boy'},
    19: {1: 'Boy', 2: 'Boy', 3: 'Girl', 4: 'Girl', 5: 'Girl', 6: 'Boy', 7: 'Boy', 8: 'Boy', 9: 'Boy', 10: 'Boy', 11: 'Girl', 12: 'Girl'},
    20: {1: 'Girl', 2: 'Boy', 3: 'Girl', 4: 'Boy', 5: 'Boy', 6: 'Boy', 7: 'Boy', 8: 'Boy', 9: 'Boy', 10: 'Girl', 11: 'Boy', 12: 'Boy'},
    21: {1: 'Boy', 2: 'Girl', 3: 'Girl', 4: 'Girl', 5: 'Girl', 6: 'Girl', 7: 'Girl', 8: 'Girl', 9: 'Girl', 10: 'Girl', 11: 'Girl', 12: 'Girl'},
    22: {1: 'Girl', 2: 'Boy', 3: 'Boy', 4: 'Girl', 5: 'Boy', 6: 'Girl', 7: 'Girl', 8: 'Boy', 9: 'Girl', 10: 'Girl', 11: 'Girl', 12: 'Girl'},
    23: {1: 'Boy', 2: 'Boy', 3: 'Girl', 4: 'Boy', 5: 'Boy', 6: 'Girl', 7: 'Boy', 8: 'Girl', 9: 'Boy', 10: 'Boy', 11: 'Boy', 12: 'Girl'},
    24: {1: 'Boy', 2: 'Girl', 3: 'Boy', 4: 'Boy', 5: 'Girl', 6: 'Boy', 7: 'Boy', 8: 'Girl', 9: 'Girl', 10: 'Girl', 11: 'Girl', 12: 'Girl'},
    25: {1: 'Girl', 2: 'Boy', 3: 'Boy', 4: 'Girl', 5: 'Girl', 6: 'Boy', 7: 'Girl', 8: 'Girl', 9: 'Boy', 10: 'Boy', 11: 'Boy', 12: 'Boy'},
    26: {1: 'Boy', 2: 'Girl', 3: 'Boy', 4: 'Girl', 5: 'Girl', 6: 'Boy', 7: 'Girl', 8: 'Boy', 9: 'Boy', 10: 'Boy', 11: 'Girl', 12: 'Girl'},
    27: {1: 'Girl', 2: 'Boy', 3: 'Girl', 4: 'Boy', 5: 'Girl', 6: 'Girl', 7: 'Boy', 8: 'Boy', 9: 'Boy', 10: 'Girl', 11: 'Girl', 12: 'Boy'},
    28: {1: 'Boy', 2: 'Girl', 3: 'Boy', 4: 'Girl', 5: 'Boy', 6: 'Boy', 7: 'Girl', 8: 'Boy', 9: 'Girl', 10: 'Girl', 11: 'Boy', 12: 'Boy'},
    29: {1: 'Girl', 2: 'Boy', 3: 'Girl', 4: 'Girl', 5: 'Boy', 6: 'Girl', 7: 'Boy', 8: 'Boy', 9: 'Boy', 10: 'Girl', 11: 'Girl', 12: 'Girl'},
    30: {1: 'Boy', 2: 'Girl', 3: 'Girl', 4: 'Boy', 5: 'Boy', 6: 'Girl', 7: 'Boy', 8: 'Girl', 9: 'Boy', 10: 'Boy', 11: 'Boy', 12: 'Boy'},
    31: {1: 'Boy', 2: 'Girl', 3: 'Boy', 4: 'Girl', 5: 'Girl', 6: 'Boy', 7: 'Girl', 8: 'Boy', 9: 'Girl', 10: 'Girl', 11: 'Boy', 12: 'Boy'},
    32: {1: 'Boy', 2: 'Girl', 3: 'Boy', 4: 'Girl', 5: 'Boy', 6: 'Girl', 7: 'Girl', 8: 'Boy', 9: 'Boy', 10: 'Boy', 11: 'Girl', 12: 'Girl'},
    33: {1: 'Girl', 2: 'Boy', 3: 'Boy', 4: 'Girl', 5: 'Girl', 6: 'Boy', 7: 'Girl', 8: 'Boy', 9: 'Boy', 10: 'Boy', 11: 'Boy', 12: 'Girl'},
    34: {1: 'Boy', 2: 'Girl', 3: 'Boy', 4: 'Girl', 5: 'Boy', 6: 'Boy', 7: 'Boy', 8: 'Boy', 9: 'Girl', 10: 'Boy', 11: 'Boy', 12: 'Girl'},
    35: {1: 'Boy', 2: 'Boy', 3: 'Girl', 4: 'Boy', 5: 'Girl', 6: 'Girl', 7: 'Boy', 8: 'Girl', 9: 'Boy', 10: 'Boy', 11: 'Girl', 12: 'Girl'},
    36: {1: 'Girl', 2: 'Boy', 3: 'Boy', 4: 'Girl', 5: 'Boy', 6: 'Girl', 7: 'Girl', 8: 'Boy', 9: 'Girl', 10: 'Girl', 11: 'Girl', 12: 'Boy'},
    37: {1: 'Boy', 2: 'Girl', 3: 'Boy', 4: 'Boy', 5: 'Girl', 6: 'Boy', 7: 'Girl', 8: 'Boy', 9: 'Girl', 10: 'Boy', 11: 'Boy', 12: 'Girl'},
    38: {1: 'Girl', 2: 'Boy', 3: 'Girl', 4: 'Boy', 5: 'Boy', 6: 'Girl', 7: 'Boy', 8: 'Girl', 9: 'Boy', 10: 'Girl', 11: 'Boy', 12: 'Boy'},
    39: {1: 'Boy', 2: 'Girl', 3: 'Boy', 4: 'Boy', 5: 'Boy', 6: 'Girl', 7: 'Girl', 8: 'Boy', 9: 'Girl', 10: 'Boy', 11: 'Girl', 12: 'Girl'},
    40: {1: 'Girl', 2: 'Boy', 3: 'Girl', 4: 'Boy', 5: 'Girl', 6: 'Boy', 7: 'Boy', 8: 'Girl', 9: 'Boy', 10: 'Girl', 11: 'Boy', 12: 'Boy'},
    41: {1: 'Boy', 2: 'Girl', 3: 'Boy', 4: 'Girl', 5: 'Boy', 6: 'Girl', 7: 'Boy', 8: 'Boy', 9: 'Girl', 10: 'Boy', 11: 'Girl', 12: 'Boy'},
    42: {1: 'Girl', 2: 'Boy', 3: 'Boy', 4: 'Girl', 5: 'Boy', 6: 'Girl', 7: 'Boy', 8: 'Girl', 9: 'Boy', 10: 'Boy', 11: 'Boy', 12: 'Girl'},
    43: {1: 'Boy', 2: 'Girl', 3: 'Boy', 4: 'Boy', 5: 'Girl', 6: 'Boy', 7: 'Girl', 8: 'Boy', 9: 'Girl', 10: 'Girl', 11: 'Boy', 12: 'Boy'},
    44: {1: 'Girl', 2: 'Boy', 3: 'Girl', 4: 'Boy', 5: 'Boy', 6: 'Girl', 7: 'Boy', 8: 'Girl', 9: 'Boy', 10: 'Girl', 11: 'Girl', 12: 'Boy'},
    45: {1: 'Boy', 2: 'Girl', 3: 'Boy', 4: 'Girl', 5: 'Boy', 6: 'Boy', 7: 'Girl', 8: 'Boy', 9: 'Girl', 10: 'Boy', 11: 'Boy', 12: 'Girl'},
  };

  static String? predict(int westernAge, int month) {
    final lunarAge = westernAge + 1;
    if (!_chart.containsKey(lunarAge)) return null;
    return _chart[lunarAge]?[month];
  }

  static List<String> get months => const [
        'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'
      ];

  static int monthNumber(String monthName) {
    return months.indexOf(monthName) + 1;
  }
}

// ----------------------------------------------------------------------------
// Main Screen – updated with premium design
// ----------------------------------------------------------------------------
class BabyGenderScreen extends StatefulWidget {
  const BabyGenderScreen({super.key});

  @override
  State<BabyGenderScreen> createState() => _BabyGenderScreenState();
}

class _BabyGenderScreenState extends State<BabyGenderScreen> {
  String _inputMode = 'manual';

  final TextEditingController _ageController = TextEditingController();
  String? _selectedMonthName;
  DateTime? _conceptionDate;
  String? _prediction;

  @override
  void initState() {
    super.initState();
    _ageController.text = '28';
    _selectedMonthName = 'June';
    _predict();
  }

  void _predict() {
    int? monthNumber;
    int? westernAge;

    if (_inputMode == 'manual') {
      final ageText = _ageController.text;
      if (ageText.isEmpty) {
        _showError('Please enter mother\'s age.');
        return;
      }
      westernAge = int.tryParse(ageText);
      if (westernAge == null || westernAge < 18 || westernAge > 45) {
        _showError('Mother\'s age must be between 18 and 45.');
        return;
      }
      if (_selectedMonthName == null) {
        _showError('Please select a month of conception.');
        return;
      }
      monthNumber = ChineseGenderChart.monthNumber(_selectedMonthName!);
    } else {
      if (_conceptionDate == null) {
        _showError('Please select a conception date.');
        return;
      }
      final ageText = _ageController.text;
      if (ageText.isEmpty) {
        _showError('Please enter mother\'s age.');
        return;
      }
      westernAge = int.tryParse(ageText);
      if (westernAge == null || westernAge < 18 || westernAge > 45) {
        _showError('Mother\'s age must be between 18 and 45.');
        return;
      }
      monthNumber = _conceptionDate!.month;
    }

    final prediction = ChineseGenderChart.predict(westernAge!, monthNumber!);
    setState(() {
      _prediction = prediction;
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

  Future<void> _selectConceptionDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _conceptionDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _conceptionDate = picked;
      });
    }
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
                  
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 3, child: _buildInputCard(isMobile)),
                            const SizedBox(width: 24),
                            Expanded(flex: 2, child: _buildResultCard()),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _buildInputCard(isMobile),
                            const SizedBox(height: 24),
                            _buildResultCard(),
                          ],
                        ),
                  
                      const SizedBox(height: 40),
                      _buildFaqCard(isMobile),
                      const SizedBox(height: 40),
                      _buildDisclaimer(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
                      buildFeaterFooter(context), // Reusable footer
              ],
            ),
          ),
        ),
      ),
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
          padding: EdgeInsets.all(isMobile ? 20 : 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📋 Enter details',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 20 : 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),

              Wrap(
                spacing: 16,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Radio<String>(
                        value: 'manual',
                        groupValue: _inputMode,
                        onChanged: (val) => setState(() => _inputMode = val!),
                        activeColor: AppColors.primary,
                      ),
                      const Text('📅 Month'),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Radio<String>(
                        value: 'date',
                        groupValue: _inputMode,
                        onChanged: (val) => setState(() => _inputMode = val!),
                        activeColor: AppColors.primary,
                      ),
                      const Text('📆 Date'),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _ageController,
                decoration: InputDecoration(
                  labelText: 'Mother\'s age at conception (18–45)',
                  prefixIcon: const Icon(Icons.person, color: AppColors.primary),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 20),

              if (_inputMode == 'manual')
                DropdownButtonFormField<String>(
                  value: _selectedMonthName,
                  decoration: InputDecoration(
                    labelText: 'Month of conception',
                    prefixIcon: const Icon(Icons.calendar_month, color: AppColors.primary),
                  ),
                  items: ChineseGenderChart.months.map((month) {
                    return DropdownMenuItem(
                      value: month,
                      child: Text(month, style: GoogleFonts.poppins()),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedMonthName = val),
                  style: GoogleFonts.poppins(color: AppColors.textPrimary),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Conception date:', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _selectConceptionDate,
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
                              _conceptionDate != null
                                  ? DateFormat('MMM d, yyyy').format(_conceptionDate!)
                                  : 'Select date',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                color: _conceptionDate != null ? AppColors.textPrimary : AppColors.textSecondary,
                              ),
                            ),
                            const Icon(Icons.calendar_today, color: AppColors.primary, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

              const SizedBox(height: 28),

              Center(
                child: ElevatedButton(
                  onPressed: _predict,
                  child: const Text('✨ Predict Baby Gender'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final gradient = _prediction == 'Boy'
        ? const LinearGradient(colors: [Color(0xFF4A90E2), Color(0xFF357ABD)])
        : _prediction == 'Girl'
            ? const LinearGradient(colors: [Color(0xFFE86A6A), Color(0xFFC2187A)])
            : LinearGradient(colors: [AppColors.surface, AppColors.background]);

    final icon = _prediction == 'Boy' ? '👦' : (_prediction == 'Girl' ? '👧' : '👶');

    return Card(
      elevation: 4,
      shadowColor: AppColors.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '🔮 Prediction Result',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: _prediction != null ? Colors.white : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),

              if (_prediction != null) ...[
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      icon,
                      style: const TextStyle(fontSize: 64),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _prediction!,
                  style: GoogleFonts.poppins(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Based on Chinese Gender Chart',
                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70),
                ),
              ] else ...[
                Text(icon, style: const TextStyle(fontSize: 80)),
                const SizedBox(height: 16),
                Text(
                  'Enter age and month to see prediction',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(color: AppColors.textSecondary),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFaqCard(bool isMobile) {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📜 About the Chinese Gender Chart',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              AnimationLimiter(
                child: Column(
                  children: [
                    AnimationConfiguration.staggeredList(
                      position: 0,
                      duration: const Duration(milliseconds: 500),
                      child: SlideAnimation(
                        verticalOffset: 30.0,
                        child: FadeInAnimation(
                          child: Text(
                            '🇨🇳 The Chinese gender prediction chart is a traditional method said to be over 700 years old. '
                            'It uses the mother\'s lunar age at conception and the lunar month of conception to predict the baby\'s gender. '
                            'Many cultures find it fun to try, but scientific studies have shown it is no more accurate than chance.',
                            style: GoogleFonts.poppins(fontSize: 14, height: 1.5, color: AppColors.textSecondary),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AnimationConfiguration.staggeredList(
                      position: 1,
                      duration: const Duration(milliseconds: 500),
                      child: SlideAnimation(
                        verticalOffset: 30.0,
                        child: FadeInAnimation(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '🎯 Accuracy of the Chart',
                                style: GoogleFonts.poppins(
                                  fontSize: isMobile ? 16 : 18,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'While the chart is widely shared online, there is no scientific evidence that it can reliably predict a baby\'s sex. '
                                'The only medically accurate ways are ultrasound (usually after 16–20 weeks) and genetic tests like NIPT, CVS, or amniocentesis.',
                                style: GoogleFonts.poppins(fontSize: 14, height: 1.5, color: AppColors.textSecondary),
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
          '⚠️ This tool is for entertainment purposes only. Baby gender can only be medically confirmed through ultrasound or genetic testing (e.g., NIPT, amniocentesis).',
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}