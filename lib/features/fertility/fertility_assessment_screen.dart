import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and reusable widgets
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader & buildFeaterFooter

// ----------------------------------------------------------------------------
// Models and Question Data with improved category labels
// ----------------------------------------------------------------------------
class Question {
  final String id;
  final String category;
  final String categoryEmoji;
  final String text;
  final List<String> options;
  final int Function(String) scoreMapping;

  Question({
    required this.id,
    required this.category,
    required this.categoryEmoji,
    required this.text,
    required this.options,
    required this.scoreMapping,
  });
}

// Scoring functions (unchanged)
int mapYesNoToScore(String value) => value == 'Yes' ? 1 : 0;
int mapYesNoToScore2(String value) => value == 'Yes' ? 2 : 0;
int mapThreeLevel(String value) {
  switch (value) {
    case 'Low':
      return 0;
    case 'Moderate':
      return 1;
    case 'High':
      return 2;
    default:
      return 0;
  }
}

int mapFrequency(String value) {
  switch (value) {
    case '>2 times per week':
      return 0;
    case '1-2 times per week':
      return 0;
    case '<1 time per week':
      return 2;
    default:
      return 0;
  }
}

int mapOvulationTiming(String value) {
  switch (value) {
    case 'Always during fertile window':
      return 0;
    case 'Sometimes':
      return 1;
    case 'Never / Not tracking':
      return 2;
    default:
      return 0;
  }
}

int mapDuration(String value) {
  switch (value) {
    case '<6 months':
      return 0;
    case '6–12 months':
      return 1;
    case '>12 months':
      return 3;
    default:
      return 0;
  }
}

int mapBMI(String value) {
  switch (value) {
    case 'Underweight (<18.5)':
      return 1;
    case 'Normal (18.5–24.9)':
      return 0;
    case 'Overweight (25–29.9)':
      return 1;
    case 'Obese (≥30)':
      return 2;
    default:
      return 0;
  }
}

int mapAgeFemale(String value) {
  switch (value) {
    case '18–34':
      return 0;
    case '35–37':
      return 1;
    case '38–40':
      return 2;
    case '>40':
      return 3;
    default:
      return 0;
  }
}

int mapAgeMale(String value) {
  switch (value) {
    case '<40':
      return 0;
    case '40–45':
      return 0;
    case '>45':
      return 2;
    default:
      return 0;
  }
}

int mapMiscarriage(String value) => value == 'Yes' ? 2 : 0;
int mapOvulationTracking(String value) => value == 'No' ? 1 : 0;

// List of questions with clearer categories
List<Question> questions = [
  // Female (your) health
  Question(
    id: 'female_age',
    category: 'Female (Your) Health',
    categoryEmoji: '👩',
    text: 'What is your age?',
    options: ['18–34', '35–37', '38–40', '>40'],
    scoreMapping: mapAgeFemale,
  ),
  Question(
    id: 'cycle_regular',
    category: 'Female (Your) Health',
    categoryEmoji: '👩',
    text: 'Is your menstrual cycle regular?',
    options: ['Yes', 'No'],
    scoreMapping: (v) => v == 'No' ? 2 : 0,
  ),
  Question(
    id: 'pcos',
    category: 'Female (Your) Health',
    categoryEmoji: '👩',
    text: 'Have you been diagnosed with PCOS?',
    options: ['No', 'Yes'],
    scoreMapping: mapYesNoToScore2,
  ),
  Question(
    id: 'thyroid',
    category: 'Female (Your) Health',
    categoryEmoji: '👩',
    text: 'Do you have any thyroid issues?',
    options: ['No', 'Yes'],
    scoreMapping: mapYesNoToScore2,
  ),
  Question(
    id: 'miscarriage_history',
    category: 'Female (Your) Health',
    categoryEmoji: '👩',
    text: 'Have you had previous miscarriages?',
    options: ['No', 'Yes'],
    scoreMapping: mapMiscarriage,
  ),

  // Lifestyle – female specific
  Question(
    id: 'bmi_female',
    category: 'Lifestyle (Female)',
    categoryEmoji: '🏃‍♀️',
    text: 'What is your BMI category?',
    options: [
      'Underweight (<18.5)',
      'Normal (18.5–24.9)',
      'Overweight (25–29.9)',
      'Obese (≥30)',
    ],
    scoreMapping: mapBMI,
  ),
  Question(
    id: 'stress',
    category: 'Lifestyle (Female)',
    categoryEmoji: '🧘',
    text: 'How would you rate your stress level?',
    options: ['Low', 'Moderate', 'High'],
    scoreMapping: mapThreeLevel,
  ),
  Question(
    id: 'smoking_female',
    category: 'Lifestyle (Female)',
    categoryEmoji: '🚭',
    text: 'Do you smoke or consume alcohol?',
    options: ['No', 'Occasionally', 'Frequently'],
    scoreMapping: mapThreeLevel,
  ),
  Question(
    id: 'exercise_female',
    category: 'Lifestyle (Female)',
    categoryEmoji: '💪',
    text: 'How often do you exercise?',
    options: [
      'Regularly (3+ times/week)',
      'Moderately (1-2 times/week)',
      'Sedentary',
    ],
    scoreMapping: (v) {
      switch (v) {
        case 'Regularly (3+ times/week)':
          return 0;
        case 'Moderately (1-2 times/week)':
          return 1;
        case 'Sedentary':
          return 2;
        default:
          return 0;
      }
    },
  ),

  // Partner (male) health
  Question(
    id: 'male_age',
    category: 'Partner (Male) Health',
    categoryEmoji: '👨',
    text: 'What is your partner\'s age?',
    options: ['<40', '40–45', '>45'],
    scoreMapping: mapAgeMale,
  ),
  Question(
    id: 'sperm_issues',
    category: 'Partner (Male) Health',
    categoryEmoji: '👨',
    text: 'Has your partner been diagnosed with sperm issues?',
    options: ['No', 'Yes'],
    scoreMapping: mapYesNoToScore2,
  ),
  Question(
    id: 'obesity_male',
    category: 'Partner (Male) Health',
    categoryEmoji: '👨',
    text: 'Is your partner obese (BMI ≥30)?',
    options: ['No', 'Yes'],
    scoreMapping: mapYesNoToScore2,
  ),
  Question(
    id: 'testicular_problems',
    category: 'Partner (Male) Health',
    categoryEmoji: '👨',
    text: 'Has your partner had any testicular problems?',
    options: ['No', 'Yes'],
    scoreMapping: mapYesNoToScore2,
  ),
  Question(
    id: 'erectile_dysfunction',
    category: 'Partner (Male) Health',
    categoryEmoji: '👨',
    text: 'Does your partner experience erectile dysfunction?',
    options: ['No', 'Yes'],
    scoreMapping: mapYesNoToScore2,
  ),
  Question(
    id: 'smoking_male',
    category: 'Lifestyle (Male)',
    categoryEmoji: '🚭',
    text: 'Does your partner smoke or consume alcohol?',
    options: ['No', 'Occasionally', 'Frequently'],
    scoreMapping: mapThreeLevel,
  ),

  // Timing / couple factors
  Question(
    id: 'intercourse_frequency',
    category: 'Timing',
    categoryEmoji: '⏰',
    text: 'How often do you have intercourse?',
    options: ['>2 times per week', '1-2 times per week', '<1 time per week'],
    scoreMapping: mapFrequency,
  ),
  Question(
    id: 'ovulation_timing',
    category: 'Timing',
    categoryEmoji: '📅',
    text: 'Do you time intercourse around ovulation?',
    options: [
      'Always during fertile window',
      'Sometimes',
      'Never / Not tracking',
    ],
    scoreMapping: mapOvulationTiming,
  ),
  Question(
    id: 'ovulation_tracking',
    category: 'Timing',
    categoryEmoji: '📱',
    text: 'Do you track ovulation using kits or apps?',
    options: ['Yes', 'No'],
    scoreMapping: mapOvulationTracking,
  ),
  Question(
    id: 'trying_duration',
    category: 'Timing',
    categoryEmoji: '⏳',
    text: 'How long have you been trying to conceive?',
    options: ['<6 months', '6–12 months', '>12 months'],
    scoreMapping: mapDuration,
  ),
  Question(
    id: 'contraceptive_history',
    category: 'Timing',
    categoryEmoji: '💊',
    text: 'Did you recently stop using contraception?',
    options: ['No', 'Yes'],
    scoreMapping: mapYesNoToScore,
  ),
  Question(
    id: 'recent_illness',
    category: 'General',
    categoryEmoji: '🩺',
    text:
        'Has either partner had recent illness or taken medications that could affect fertility?',
    options: ['No', 'Yes'],
    scoreMapping: mapYesNoToScore,
  ),
];

// ----------------------------------------------------------------------------
// Main Screen
// ----------------------------------------------------------------------------
class FertilityAssessmentScreen extends StatefulWidget {
  const FertilityAssessmentScreen({super.key});

  @override
  State<FertilityAssessmentScreen> createState() =>
      _FertilityAssessmentScreenState();
}

class _FertilityAssessmentScreenState extends State<FertilityAssessmentScreen>
    with SingleTickerProviderStateMixin {
  int _currentQuestionIndex = 0;
  final Map<String, String> _answers = {};
  int _totalScore = 0;
  bool _showResult = false;
  bool _showInitialDisclaimer = true;

  late AnimationController _animationController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    for (var q in questions) {
      _answers[q.id] = q.options.first;
    }

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _progressAnimation = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentQuestionIndex < questions.length - 1) {
      _animationController.forward(from: 0);
      setState(() {
        _currentQuestionIndex++;
      });
    } else {
      _calculateScore();
      setState(() {
        _showResult = true;
      });
    }
  }

  void _previous() {
    if (_currentQuestionIndex > 0) {
      _animationController.forward(from: 0);
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

  void _calculateScore() {
    int score = 0;
    for (var q in questions) {
      final answer = _answers[q.id]!;
      score += q.scoreMapping(answer);
    }
    _totalScore = score;
  }

  void _restart() {
    setState(() {
      _currentQuestionIndex = 0;
      _showResult = false;
      _showInitialDisclaimer = true;
      for (var q in questions) {
        _answers[q.id] = q.options.first;
      }
    });
  }

  void _acceptDisclaimer() {
    setState(() {
      _showInitialDisclaimer = false;
    });
  }

  String _getRiskLevel() {
    if (_totalScore <= 6) return 'Low';
    if (_totalScore <= 14) return 'Moderate';
    return 'High';
  }

  List<String> _getPossibleFactorsList() {
    List<String> factors = [];
    if (_answers['female_age'] != null &&
        mapAgeFemale(_answers['female_age']!) >= 2)
      factors.add('👩 Advanced maternal age');
    if (_answers['cycle_regular'] == 'No')
      factors.add('📅 Irregular ovulation');
    if (_answers['pcos'] == 'Yes') factors.add('🫘 PCOS');
    if (_answers['thyroid'] == 'Yes') factors.add('🦋 Thyroid issues');
    if (_answers['miscarriage_history'] == 'Yes')
      factors.add('💔 History of miscarriage');
    if (_answers['bmi_female'] != null &&
        (mapBMI(_answers['bmi_female']!) >= 1))
      factors.add('⚖️ BMI out of normal range');
    if (_answers['stress'] == 'High') factors.add('😰 High stress');
    if (_answers['smoking_female'] != 'No')
      factors.add('🚬 Smoking/alcohol (female)');
    if (_answers['exercise_female'] == 'Sedentary')
      factors.add('🪑 Sedentary lifestyle');
    if (_answers['male_age'] != null && mapAgeMale(_answers['male_age']!) >= 2)
      factors.add('👨 Partner age >45');
    if (_answers['sperm_issues'] == 'Yes') factors.add('🔬 Known sperm issues');
    if (_answers['smoking_male'] != 'No')
      factors.add('🚬 Smoking/alcohol (male)');
    if (_answers['obesity_male'] == 'Yes') factors.add('⚖️ Male obesity');
    if (_answers['testicular_problems'] == 'Yes')
      factors.add('🧬 Testicular problems');
    if (_answers['erectile_dysfunction'] == 'Yes')
      factors.add('💊 Erectile dysfunction');
    if (_answers['intercourse_frequency'] == '<1 time per week')
      factors.add('🕰️ Infrequent intercourse');
    if (_answers['ovulation_timing'] == 'Never / Not tracking')
      factors.add('📉 Poor timing around ovulation');
    if (_answers['ovulation_tracking'] == 'No')
      factors.add('📵 Not tracking ovulation');
    if (_answers['trying_duration'] == '>12 months')
      factors.add('⏳ Long trying duration');
    return factors;
  }

  List<String> _getRecommendationsList() {
    List<String> recs = [];
    int ageFemale = mapAgeFemale(_answers['female_age']!);
    String duration = _answers['trying_duration']!;

    if (_answers['cycle_regular'] == 'No')
      recs.add(
        '📆 Track ovulation (LH strips, BBT) to identify fertile window.',
      );
    if (_answers['intercourse_frequency'] == '<1 time per week')
      recs.add(
        '💑 Aim for intercourse every 2–3 days, especially during fertile window.',
      );
    if (_answers['ovulation_timing'] == 'Never / Not tracking' ||
        _answers['ovulation_tracking'] == 'No')
      recs.add('📲 Use ovulation prediction kits or apps to time intercourse.');
    if (duration == '>12 months' && ageFemale < 1)
      recs.add(
        '👩‍⚕️ Consult a fertility specialist if trying >12 months (age <35).',
      );
    if (duration == '>12 months' && ageFemale >= 1)
      recs.add(
        '👩‍⚕️ Consult a fertility specialist if trying >6 months (age ≥35).',
      );
    if (_answers['bmi_female'] != 'Normal (18.5–24.9)')
      recs.add('🥗 Maintain a healthy BMI through diet and exercise.');
    if (_answers['smoking_female'] != 'No' || _answers['smoking_male'] != 'No')
      recs.add('🚭 Reduce or eliminate smoking and alcohol consumption.');
    if (_answers['stress'] == 'High')
      recs.add(
        '🧘 Incorporate stress‑reduction techniques (yoga, meditation).',
      );
    if (recs.isEmpty)
      recs.add(
        '✅ Continue healthy habits. If trying >12 months, consider consulting a doctor.',
      );
    return recs;
  }

  Widget _buildPageHeader(bool isMobile) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🧬 Fertility Health Assessment',
            style: GoogleFonts.playfairDisplay(
              fontSize: isMobile ? 24 : 28,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Answer questions for yourself (female) and your partner (male) where applicable. '
            'This tool helps identify potential factors affecting fertility.',
            style: GoogleFonts.poppins(
              fontSize: isMobile ? 14 : 16,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    final progress = _currentQuestionIndex / (questions.length - 1);
    _progressAnimation =
        Tween<double>(begin: _progressAnimation.value, end: progress).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeInOut,
          ),
        );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Column(
              children: [
                buildFeaterHeader(isMobile, context),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 : 24,
                    vertical: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // const SizedBox(height: 16),
                      _buildPageHeader(isMobile),
                      const SizedBox(height: 24),

                      if (_showInitialDisclaimer) ...[
                        _buildInitialDisclaimer(isMobile),
                      ] else if (!_showResult) ...[
                        AnimatedBuilder(
                          animation: _progressAnimation,
                          builder: (context, child) {
                            return LinearProgressIndicator(
                              value: _progressAnimation.value,
                              backgroundColor: AppColors.border,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                              minHeight: 10,
                              borderRadius: BorderRadius.circular(20),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Question ${_currentQuestionIndex + 1} of ${questions.length}',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 24),

                        _buildQuestionCard(isMobile),
                      ] else ...[
                        _buildResultCard(isMobile),
                      ],

                      const SizedBox(height: 40),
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

  Widget _buildInitialDisclaimer(bool isMobile) {
    return Card(
      elevation: 4,
      shadowColor: AppColors.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Column(
          children: [
            Text(
              '⚠️ Important',
              style: GoogleFonts.playfairDisplay(
                fontSize: isMobile ? 20 : 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'This assessment covers factors for both partners (female and male). '
              'Answer each question based on your situation. This tool provides educational '
              'insights only and does not diagnose infertility. Consult a specialist for '
              'medical advice.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: isMobile ? 14 : 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _acceptDisclaimer,
              child: const Text('✅ I Understand'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCard(bool isMobile) {
    final question = questions[_currentQuestionIndex];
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.lightPeach,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${question.categoryEmoji} ${question.category}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                question.text,
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              if (question.category.contains('Partner') ||
                  question.category.contains('Male'))
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '(Answer for your male partner)',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              ...question.options.map((opt) {
                return RadioListTile<String>(
                  title: Text(
                    opt,
                    style: GoogleFonts.poppins(color: AppColors.textPrimary),
                  ),
                  value: opt,
                  groupValue: _answers[question.id],
                  onChanged: (val) {
                    setState(() {
                      _answers[question.id] = val!;
                    });
                  },
                  activeColor: AppColors.primary,
                );
              }).toList(),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentQuestionIndex > 0)
                    ElevatedButton(
                      onPressed: _previous,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                      ),
                      child: const Text('◀ Back'),
                    ),
                  ElevatedButton(
                    onPressed: _next,
                    child: Text(
                      _currentQuestionIndex == questions.length - 1
                          ? '🔍 Analyze'
                          : 'Next ▶',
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

  Widget _buildResultCard(bool isMobile) {
    final riskLevel = _getRiskLevel();
    final riskColor = riskLevel == 'Low'
        ? Colors.green
        : riskLevel == 'Moderate'
        ? Colors.orange
        : Colors.red;

    final factors = _getPossibleFactorsList();
    final recommendations = _getRecommendationsList();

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
                '📊 Fertility Analysis Result',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 22 : 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    '⚠️ Risk Level: ',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: riskColor,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      riskLevel,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (factors.isNotEmpty) ...[
                Text(
                  '🔍 Possible Factors:',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                AnimationLimiter(
                  child: Column(
                    children: factors.asMap().entries.map((entry) {
                      int index = entry.key;
                      String factor = entry.value;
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
                                  const Text(
                                    '• ',
                                    style: TextStyle(fontSize: 16),
                                  ),
                                  Expanded(
                                    child: Text(
                                      factor,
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
                const SizedBox(height: 16),
              ],

              Text(
                '💡 Recommendations:',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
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
                                const Text(
                                  '• ',
                                  style: TextStyle(fontSize: 16),
                                ),
                                Expanded(
                                  child: Text(
                                    rec,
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
              const SizedBox(height: 24),
              Center(
                child: ElevatedButton(
                  onPressed: _restart,
                  child: const Text('🔄 Start Over'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
