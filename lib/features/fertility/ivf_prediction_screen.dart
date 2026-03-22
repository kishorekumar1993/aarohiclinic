import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and reusable widgets
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader & buildFeaterFooter

// ----------------------------------------------------------------------------
// Scoring logic based on requirements (unchanged)
// ----------------------------------------------------------------------------
class IVFScoreCalculator {
  static int ageScore(int age) {
    if (age < 30) return 3;
    if (age >= 30 && age <= 34) return 2;
    if (age >= 35 && age <= 37) return 1;
    if (age >= 38 && age <= 40) return 0;
    return -2;
  }

  static int bmiScore(double bmi) {
    if (bmi >= 18 && bmi <= 25) return 2;
    if (bmi > 25 && bmi <= 30) return 1;
    if (bmi > 30) return -1;
    return 0;
  }

  static int amhScore(double amh) {
    if (amh > 3) return 3;
    if (amh >= 1 && amh <= 3) return 2;
    if (amh >= 0.5 && amh < 1) return 1;
    return -2;
  }

  static int afcScore(int afc) {
    if (afc > 15) return 3;
    if (afc >= 10 && afc <= 15) return 2;
    if (afc >= 5 && afc <= 9) return 1;
    return -2;
  }

  static int attemptsScore(int attempts) {
    if (attempts == 0) return 2;
    if (attempts >= 1 && attempts <= 2) return 1;
    return -1;
  }

  static int totalScore({
    required int age,
    required double bmi,
    required double amh,
    required int afc,
    required int attempts,
  }) {
    return ageScore(age) +
        bmiScore(bmi) +
        amhScore(amh) +
        afcScore(afc) +
        attemptsScore(attempts);
  }

  static ({String category, String range, double barValue}) interpretScore(int score) {
    if (score > 8) {
      return (category: 'High', range: '50–60%', barValue: 0.55);
    } else if (score >= 5 && score <= 8) {
      return (category: 'Moderate', range: '35–50%', barValue: 0.425);
    } else if (score >= 2 && score <= 4) {
      return (category: 'Low', range: '20–35%', barValue: 0.275);
    } else {
      return (category: 'Very low', range: '<20%', barValue: 0.1);
    }
  }
}

// ----------------------------------------------------------------------------
// Main Screen – updated with premium design
// ----------------------------------------------------------------------------
class IVFSuccessScreen extends StatefulWidget {
  const IVFSuccessScreen({super.key});

  @override
  State<IVFSuccessScreen> createState() => _IVFSuccessScreenState();
}

class _IVFSuccessScreenState extends State<IVFSuccessScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _bmiController = TextEditingController();
  final TextEditingController _amhController = TextEditingController();
  final TextEditingController _afcController = TextEditingController();
  final TextEditingController _attemptsController = TextEditingController();

  int? _totalScore;
  String? _category;
  String? _range;
  double? _barValue;

  void _calculate() {
    if (_formKey.currentState!.validate()) {
      final age = int.parse(_ageController.text);
      final bmi = double.parse(_bmiController.text);
      final amh = double.parse(_amhController.text);
      final afc = int.parse(_afcController.text);
      final attempts = int.parse(_attemptsController.text);

      final score = IVFScoreCalculator.totalScore(
        age: age,
        bmi: bmi,
        amh: amh,
        afc: afc,
        attempts: attempts,
      );

      final result = IVFScoreCalculator.interpretScore(score);

      setState(() {
        _totalScore = score;
        _category = result.category;
        _range = result.range;
        _barValue = result.barValue;
      });
    }
  }

  void _reset() {
    setState(() {
      _totalScore = null;
      _category = null;
      _range = null;
      _barValue = null;
    });
  }

  List<String> _getRecommendations() {
    if (_category == null) return [];
    switch (_category) {
      case 'High':
        return [
          '✅ Continue with current plan.',
          '💪 Maintain healthy lifestyle.',
          '👩‍⚕️ Discuss treatment options with your specialist.',
        ];
      case 'Moderate':
        return [
          '⚖️ Optimize BMI and lifestyle factors.',
          '🔍 Consider additional fertility assessments.',
          '💊 Discuss medication or protocol adjustments.',
        ];
      case 'Low':
        return [
          '👩‍⚕️ Consult a fertility specialist for a comprehensive evaluation.',
          '🥚 Explore options like donor eggs or advanced treatments.',
          '🧘 Focus on overall health and stress reduction.',
        ];
      default:
        return [
          '🆘 Seek immediate consultation with a reproductive endocrinologist.',
          '👨‍👩‍👧 Discuss alternative family-building options.',
          '🧬 Consider genetic counseling if applicable.',
        ];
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
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: 14),
          child: Center(
            child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1480),
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildFeaterHeader(isMobile, context),
                  const SizedBox(height: 16),
                  _buildPageHeader(isMobile),
                  const SizedBox(height: 24),

                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: _buildFormCard()),
                        const SizedBox(width: 24),
                        Expanded(flex: 2, child: _buildResultCard()),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildFormCard(),
                        const SizedBox(height: 24),
                        _buildResultCard(),
                      ],
                    ),

                  const SizedBox(height: 40),
                  _buildDisclaimer(),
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

  Widget _buildPageHeader(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '🧪 IVF Success Predictor',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 28 : 32,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Estimate your IVF success probability based on key fertility parameters.',
          style: GoogleFonts.poppins(
            fontSize: isMobile ? 14 : 16,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFormCard() {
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
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '📋 Enter your details',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 24),

                TextFormField(
                  controller: _ageController,
                  decoration: InputDecoration(
                    labelText: '🎂 Age',
                    prefixIcon: const Icon(Icons.cake, color: AppColors.primary),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Required';
                    final age = int.tryParse(value);
                    if (age == null || age < 18 || age > 50) return 'Enter age 18–50';
                    return null;
                  },
                  style: GoogleFonts.poppins(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _bmiController,
                  decoration: InputDecoration(
                    labelText: '⚖️ BMI',
                    prefixIcon: const Icon(Icons.monitor_weight, color: AppColors.primary),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Required';
                    final bmi = double.tryParse(value);
                    if (bmi == null || bmi < 10 || bmi > 50) return 'Enter valid BMI';
                    return null;
                  },
                  style: GoogleFonts.poppins(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _amhController,
                  decoration: InputDecoration(
                    labelText: '🔬 AMH (ng/mL)',
                    prefixIcon: const Icon(Icons.science, color: AppColors.primary),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Required';
                    final amh = double.tryParse(value);
                    if (amh == null || amh < 0) return 'Enter a positive number';
                    return null;
                  },
                  style: GoogleFonts.poppins(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _afcController,
                  decoration: InputDecoration(
                    labelText: '📊 AFC (Antral Follicle Count)',
                    prefixIcon: const Icon(Icons.numbers, color: AppColors.primary),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Required';
                    final afc = int.tryParse(value);
                    if (afc == null || afc < 0 || afc > 50) return 'Enter a valid count';
                    return null;
                  },
                  style: GoogleFonts.poppins(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _attemptsController,
                  decoration: InputDecoration(
                    labelText: '🔄 Previous IVF attempts',
                    prefixIcon: const Icon(Icons.history, color: AppColors.primary),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Required';
                    final attempts = int.tryParse(value);
                    if (attempts == null || attempts < 0) return 'Enter a non-negative number';
                    return null;
                  },
                  style: GoogleFonts.poppins(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 28),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: _calculate,
                      child: const Text('🔍 Predict Success'),
                    ),
                    const SizedBox(width: 16),
                    TextButton(
                      onPressed: _reset,
                      child: const Text('🔄 Reset'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final recommendations = _getRecommendations();
    final categoryColor = _category == 'High'
        ? Colors.green
        : _category == 'Moderate'
            ? Colors.orange
            : _category == 'Low'
                ? Colors.red
                : Colors.grey;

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
                '📊 Prediction Result',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),

              if (_totalScore != null) ...[
                Text(
                  '📈 Total Score: $_totalScore',
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Text('🎯 Success chance: ', style: GoogleFonts.poppins(fontSize: 16, color: AppColors.textSecondary)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: categoryColor,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        '$_category ($_range)',
                        style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                LinearProgressIndicator(
                  value: _barValue,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(categoryColor),
                  minHeight: 20,
                  borderRadius: BorderRadius.circular(20),
                ),
                const SizedBox(height: 16),

                Text(
                  '💡 Recommendations:',
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),

                AnimationLimiter(
                  child: Column(
                    children: recommendations.asMap().entries.map((entry) {
                      int index = entry.key;
                      String rec = entry.value;
                      return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: const Duration(milliseconds: 500),
                        child: SlideAnimation(
                          verticalOffset: 30.0,
                          child: FadeInAnimation(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('• ', style: TextStyle(fontSize: 16)),
                                  Expanded(
                                    child: Text(
                                      rec,
                                      style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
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
                const SizedBox(height: 16),

                Center(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Consultation booking simulation.', style: GoogleFonts.poppins()),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                    icon: const Icon(Icons.calendar_today),
                    label: const Text('📅 Book Consultation'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                    ),
                  ),
                ),
              ] else ...[
                Center(
                  child: Text(
                    'Enter your details and press "Predict Success".',
                    style: GoogleFonts.poppins(color: AppColors.textSecondary),
                  ),
                ),
              ],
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
          '⚠️ This prediction is based on general statistical data and a simplified scoring model. '
          'It does not replace professional medical advice. Consult a fertility specialist for an accurate diagnosis.',
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}