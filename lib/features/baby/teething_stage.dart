import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and colors
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader and buildFeaterFooter

// ----------------------------------------------------------------------------
// Teething stage data (unchanged)
// ----------------------------------------------------------------------------
class TeethingStage {
  final int minAgeMonths;
  final int maxAgeMonths;
  final String description;
  final List<String> tips;

  TeethingStage({
    required this.minAgeMonths,
    required this.maxAgeMonths,
    required this.description,
    required this.tips,
  });
}

final List<TeethingStage> teethingStages = [
  TeethingStage(
    minAgeMonths: 0,
    maxAgeMonths: 3,
    description: '👶 No teeth yet – gums are smooth.',
    tips: ['No teething symptoms yet.', 'Continue breastfeeding/formula.'],
  ),
  TeethingStage(
    minAgeMonths: 4,
    maxAgeMonths: 6,
    description:
        '🦷 Teething may begin! Bottom central incisors are often first.',
    tips: [
      'Wipe gums with a clean, damp cloth.',
      'Offer a clean teething ring.',
      'Increased drooling is normal.',
    ],
  ),
  TeethingStage(
    minAgeMonths: 7,
    maxAgeMonths: 12,
    description:
        '😁 Central and lateral incisors (top and bottom) are coming in.',
    tips: [
      'Continue teething rings (chilled, not frozen).',
      'Gently rub gums with a clean finger.',
      'Expect some fussiness and disrupted sleep.',
    ],
  ),
  TeethingStage(
    minAgeMonths: 13,
    maxAgeMonths: 18,
    description: '🍼 First molars and canines start to appear.',
    tips: [
      'Offer cold foods (like chilled cucumber) if baby eats solids.',
      'Keep up with gum massage.',
      'Pain relief: consult doctor for infant paracetamol if needed.',
    ],
  ),
  TeethingStage(
    minAgeMonths: 19,
    maxAgeMonths: 24,
    description: '😊 Canines and second molars are on the way.',
    tips: [
      'More intense teething pain possible.',
      'Try a soft-bristled toothbrush for gentle cleaning.',
      'Maintain regular meals despite fussiness.',
    ],
  ),
  TeethingStage(
    minAgeMonths: 25,
    maxAgeMonths: 30,
    description: '🦷🦷 Second molars erupt – the last of the baby teeth!',
    tips: [
      'This can be a tough stage; extra comfort helps.',
      'Keep up with oral hygiene twice daily.',
      'Consult dentist by first birthday.',
    ],
  ),
  TeethingStage(
    minAgeMonths: 31,
    maxAgeMonths: 36,
    description: '🎉 Most children have all 20 baby teeth by age 3.',
    tips: [
      'Brush twice daily with a tiny smear of fluoride toothpaste.',
      'Schedule regular dental checkups.',
      'Encourage self-brushing (with supervision).',
    ],
  ),
];

// ----------------------------------------------------------------------------
// Main Screen
// ----------------------------------------------------------------------------
class TeethingCalculatorScreen extends StatefulWidget {
  const TeethingCalculatorScreen({super.key});

  @override
  State<TeethingCalculatorScreen> createState() =>
      _TeethingCalculatorScreenState();
}

class _TeethingCalculatorScreenState extends State<TeethingCalculatorScreen> {
  final TextEditingController _ageController = TextEditingController();
  int? _babyAgeMonths;
  TeethingStage? _resultStage;

  void _calculate() {
    final ageText = _ageController.text;
    if (ageText.isEmpty) {
      _showError('Please enter baby age in months.');
      return;
    }
    final age = int.tryParse(ageText);
    if (age == null || age < 0 || age > 36) {
      _showError('Please enter a valid age between 0 and 36 months.');
      return;
    }
    setState(() {
      _babyAgeMonths = age;
      _resultStage = teethingStages.firstWhere(
        (stage) => age >= stage.minAgeMonths && age <= stage.maxAgeMonths,
        orElse: () => teethingStages.last,
      );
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
                      // const SizedBox(height: 24),

                      // Input card
                      _buildInputCard(isMobile),

                      const SizedBox(height: 24),

                      // Result card (if any)
                      if (_resultStage != null) _buildResultCard(isMobile),

                      const SizedBox(height: 24),

                      // Educational info card
                      _buildInfoCard(isMobile),

                      const SizedBox(height: 24),

                      // Disclaimer
                      _buildDisclaimer(),

                      const SizedBox(height: 24),

                      // Reusable footer
                    ],
                  ),
                ),
                buildFeaterFooter(context),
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
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '👶 Baby Age',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ageController,
                decoration: InputDecoration(
                  labelText: 'Age in months (0–36)',
                  prefixIcon: const Icon(Icons.cake, color: AppColors.primary),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 24),
              Center(
                child: ElevatedButton(
                  onPressed: _calculate,
                  child: const Text('🔍 Predict Teething Stage'),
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
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '🎯 Teething Stage',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(
                    Icons.child_care,
                    color: AppColors.primary,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'At $_babyAgeMonths months:',
                      style: GoogleFonts.poppins(
                        fontSize: isMobile ? 16 : 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lightPeach,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _resultStage!.description,
                  style: GoogleFonts.poppins(
                    fontSize: isMobile ? 14 : 16,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '💡 Care Tips:',
                style: GoogleFonts.poppins(
                  fontSize: isMobile ? 16 : 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              AnimationLimiter(
                child: Column(
                  children: _resultStage!.tips.asMap().entries.map((entry) {
                    int index = entry.key;
                    String tip = entry.value;
                    return AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 500),
                      child: SlideAnimation(
                        verticalOffset: 30.0,
                        child: FadeInAnimation(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '• ',
                                  style: TextStyle(fontSize: 16),
                                ),
                                Expanded(
                                  child: Text(
                                    tip,
                                    style: GoogleFonts.poppins(
                                      fontSize: isMobile ? 13 : 14,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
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
                    'About Teething',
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
                '• 🦷 **Timing varies**: Every baby is different. The ages shown are averages.\n'
                '• 😖 **Signs of teething**: Drooling, fussiness, chewing on objects, swollen gums, disrupted sleep.\n'
                '• 🩹 **Soothing tips**: Chilled teething rings, gentle gum massage, cold washcloth.\n'
                '• 🌡️ **Fever?** Teething may cause a slight rise in temperature, but if fever exceeds 100.4°F (38°C), consult your doctor.\n'
                '• 🧑‍⚕️ **First dental visit**: Schedule by your baby’s first birthday.',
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
          '⚠️ This calculator provides estimates based on average developmental timelines. Every baby is unique. Consult your pediatrician with any concerns.',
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
