import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and reusable widgets
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader & buildFeaterFooter


// ----------------------------------------------------------------------------
// Service class for weight gain calculations (unchanged logic, but we keep it)
// ----------------------------------------------------------------------------
class WeightGainService {
  static double calculateBMI(double heightCm, double weightKg) {
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  static ({String category, double minGain, double maxGain, Color color}) getCategoryAndGain(double bmi) {
    if (bmi < 18.5) {
      return (category: 'Underweight', minGain: 12.5, maxGain: 18.0, color: Colors.blue);
    } else if (bmi >= 18.5 && bmi <= 24.9) {
      return (category: 'Normal', minGain: 11.5, maxGain: 16.0, color: Colors.green);
    } else if (bmi >= 25 && bmi <= 29.9) {
      return (category: 'Overweight', minGain: 7.0, maxGain: 11.5, color: Colors.orange);
    } else {
      return (category: 'Obese', minGain: 5.0, maxGain: 9.0, color: Colors.red);
    }
  }

  static ({double minWeekly, double maxWeekly}) weeklyGain(double minGain, double maxGain) {
    return (minWeekly: minGain / 27, maxWeekly: maxGain / 27);
  }

  static double estimatedWeightAtWeek(double preWeight, double minGain, double maxGain, int week) {
    final midGain = (minGain + maxGain) / 2;
    if (week <= 12) {
      return preWeight + (1.5 * week / 12);
    } else {
      final weekly = midGain / 27;
      return preWeight + 1.5 + weekly * (week - 12);
    }
  }

  static ({double minGain, double maxGain}) twinGain(String category) {
    switch (category) {
      case 'Normal':
        return (minGain: 16.0, maxGain: 24.0);
      case 'Overweight':
        return (minGain: 14.0, maxGain: 23.0);
      default:
        return (minGain: 12.0, maxGain: 20.0);
    }
  }
}

// ----------------------------------------------------------------------------
// Main Screen – updated with premium design
// ----------------------------------------------------------------------------
class PregnancyWeightGainScreen extends StatefulWidget {
  const PregnancyWeightGainScreen({super.key});

  @override
  State<PregnancyWeightGainScreen> createState() => _PregnancyWeightGainScreenState();
}

class _PregnancyWeightGainScreenState extends State<PregnancyWeightGainScreen> {
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _weekController = TextEditingController();

  double? _height;
  double? _weight;
  int? _currentWeek;

  double? _bmi;
  String? _category;
  double? _minGain;
  double? _maxGain;
  double? _minWeekly;
  double? _maxWeekly;
  Color? _bmiColor;

  bool _isTwin = false;

  @override
  void initState() {
    super.initState();
    _heightController.text = '165';
    _weightController.text = '60';
    _weekController.text = '12';
    _height = 165;
    _weight = 60;
    _currentWeek = 12;
    _calculate();
  }

  void _calculate() {
    final heightStr = _heightController.text;
    final weightStr = _weightController.text;
    final weekStr = _weekController.text;

    if (heightStr.isEmpty || weightStr.isEmpty) {
      _showError('Please fill in all required fields.');
      return;
    }

    _height = double.tryParse(heightStr);
    _weight = double.tryParse(weightStr);
    _currentWeek = weekStr.isNotEmpty ? int.tryParse(weekStr) : null;

    if (_height == null || _height! < 120 || _height! > 210) {
      _showError('Please enter a valid height (120–210 cm).');
      return;
    }
    if (_weight == null || _weight! < 35 || _weight! > 200) {
      _showError('Please enter a valid pre-pregnancy weight (35–200 kg).');
      return;
    }
    if (_currentWeek != null && (_currentWeek! < 1 || _currentWeek! > 40)) {
      _showError('Pregnancy week must be between 1 and 40.');
      return;
    }

    _bmi = WeightGainService.calculateBMI(_height!, _weight!);
    final cat = WeightGainService.getCategoryAndGain(_bmi!);
    _category = cat.category;
    _bmiColor = cat.color;

    if (_isTwin) {
      final twin = WeightGainService.twinGain(_category!);
      _minGain = twin.minGain;
      _maxGain = twin.maxGain;
    } else {
      _minGain = cat.minGain;
      _maxGain = cat.maxGain;
    }

    final weekly = WeightGainService.weeklyGain(_minGain!, _maxGain!);
    _minWeekly = weekly.minWeekly;
    _maxWeekly = weekly.maxWeekly;

    setState(() {});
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
    final bool isDesktop = screenWidth > 900;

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
                  
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 3, child: _buildFormCard()),
                            const SizedBox(width: 24),
                            Expanded(flex: 2, child: _buildResultsCard()),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _buildFormCard(),
                            const SizedBox(height: 24),
                            _buildResultsCard(),
                          ],
                        ),
                  
                      const SizedBox(height: 40),
                  
                      if (_minGain != null && _maxGain != null && _weight != null)
                        _buildTimelineCard(),
                  
                      const SizedBox(height: 40),
                  
                      _buildTipsCard(),
                  
                      // const SizedBox(height: 40),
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

  Widget _buildPageHeader(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '⚖️ Pregnancy Weight Gain Calculator',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 28 : 36,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Check how much weight you should gain during pregnancy.',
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
                controller: _heightController,
                decoration: InputDecoration(
                  labelText: '📏 Height (cm)',
                  prefixIcon: const Icon(Icons.height, color: AppColors.primary),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _weightController,
                decoration: InputDecoration(
                  labelText: '⚖️ Pre-pregnancy weight (kg)',
                  prefixIcon: const Icon(Icons.monitor_weight, color: AppColors.primary),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _weekController,
                decoration: InputDecoration(
                  labelText: '📅 Current pregnancy week (optional)',
                  prefixIcon: const Icon(Icons.calendar_today, color: AppColors.primary),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Checkbox(
                    value: _isTwin,
                    onChanged: (val) {
                      setState(() {
                        _isTwin = val!;
                      });
                      _calculate();
                    },
                    activeColor: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Expecting twins?',
                    style: GoogleFonts.poppins(color: AppColors.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              Center(
                child: ElevatedButton(
                  onPressed: _calculate,
                  child: const Text('⚖️ Calculate Weight Gain'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsCard() {
    // Prepare result rows for animation
    final resultRows = [
      _ResultRowData(
        icon: Icons.calculate,
        label: 'Your BMI',
        value: _bmi != null ? _bmi!.toStringAsFixed(1) : '—',
        extra: _category != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _bmiColor?.withOpacity(0.2) ?? Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _category!,
                  style: GoogleFonts.poppins(color: _bmiColor, fontWeight: FontWeight.w600, fontSize: 12),
                ),
              )
            : null,
      ),
      _ResultRowData(
        icon: Icons.trending_up,
        label: 'Recommended Total Gain',
        value: _minGain != null && _maxGain != null
            ? '${_minGain!.toStringAsFixed(1)} – ${_maxGain!.toStringAsFixed(1)} kg'
            : '—',
      ),
      _ResultRowData(
        icon: Icons.show_chart,
        label: 'Avg Weekly Gain (after week 12)',
        value: _minWeekly != null && _maxWeekly != null
            ? '${_minWeekly!.toStringAsFixed(2)} – ${_maxWeekly!.toStringAsFixed(2)} kg/week'
            : '—',
      ),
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
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📊 Your results',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),

              AnimationLimiter(
                child: Column(
                  children: resultRows.asMap().entries.map((entry) {
                    int index = entry.key;
                    var row = entry.value;
                    return AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 500),
                      child: SlideAnimation(
                        verticalOffset: 30.0,
                        child: FadeInAnimation(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _resultRow(row),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              if (_currentWeek != null && _currentWeek! >= 1 && _currentWeek! <= 40 && _minGain != null && _maxGain != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Divider(color: AppColors.border),
                      const SizedBox(height: 12),
                      Text(
                        'At week ${_currentWeek!}, your estimated weight should be:',
                        style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_estimatedCurrentWeight().toStringAsFixed(1)} kg',
                        style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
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

  double _estimatedCurrentWeight() {
    if (_weight == null || _minGain == null || _maxGain == null || _currentWeek == null) return 0;
    return WeightGainService.estimatedWeightAtWeek(_weight!, _minGain!, _maxGain!, _currentWeek!);
  }

  Widget _resultRow(_ResultRowData row) {
    return Row(
      children: [
        Icon(row.icon, color: AppColors.primary, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(row.label, style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary)),
              Row(
                children: [
                  Text(row.value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  if (row.extra != null) ...[
                    const SizedBox(width: 8),
                    row.extra!,
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineCard() {
    final weeks = [12, 16, 20, 24, 28, 32, 36, 40];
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
                '📈 Weight gain timeline',
                style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),

              Table(
                columnWidths: const {
                  0: FlexColumnWidth(2),
                  1: FlexColumnWidth(3),
                },
                children: [
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Pregnancy Week',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Recommended Weight (kg)',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                  ...weeks.map((week) {
                    final est = WeightGainService.estimatedWeightAtWeek(_weight!, _minGain!, _maxGain!, week);
                    return TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text('Week $week', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            est.toStringAsFixed(1),
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),

              if (_currentWeek != null && _currentWeek! >= 1 && _currentWeek! <= 40) ...[
                const SizedBox(height: 16),
                const Divider(color: AppColors.border),
                const SizedBox(height: 8),
                Text(
                  'Current progress (week ${_currentWeek!}):',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: _currentWeek! / 40,
                  backgroundColor: AppColors.border,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(20),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTipsCard() {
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
            children: const [
              Text(
                '💡 Healthy weight gain tips',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              SizedBox(height: 16),
              _TipTile(icon: Icons.restaurant, text: 'Eat balanced meals with plenty of fruits, vegetables, and protein.'),
              SizedBox(height: 12),
              _TipTile(icon: Icons.water_drop, text: 'Stay hydrated – drink at least 8–10 glasses of water daily.'),
              SizedBox(height: 12),
              _TipTile(icon: Icons.fitness_center, text: 'Moderate exercise, like walking or prenatal yoga, helps manage weight.'),
            ],
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------------------
// Helper classes
// ----------------------------------------------------------------------------
class _ResultRowData {
  final IconData icon;
  final String label;
  final String value;
  final Widget? extra;

  _ResultRowData({required this.icon, required this.label, required this.value, this.extra});
}

class _TipTile extends StatelessWidget {
  final IconData icon;
  final String text;

  const _TipTile({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: GoogleFonts.poppins(color: AppColors.textSecondary))),
      ],
    );
  }
}