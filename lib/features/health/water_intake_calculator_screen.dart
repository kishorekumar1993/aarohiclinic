import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and reusable widgets
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader & buildFeaterFooter


class HydrationApp extends StatefulWidget {
  const HydrationApp({super.key});

  @override
  State<HydrationApp> createState() => _HydrationAppState();
}

class _HydrationAppState extends State<HydrationApp> {
  // Inputs
  double weight = 70.0;
  int age = 30;
  String gender = 'Male';
  String activity = 'Light Exercise';
  bool isHot = false;
  bool isCold = false;

  // Results
  double dailyWaterLiters = 2.3;
  int dailyGlasses = 9;
  String workoutRecommendation = 'Based on your inputs: 3300 ml';
  String pregnancyTip = '3300 ml during pregnancy to support healthy fluid balance.';

  final List<String> activityOptions = ['Light Exercise', 'Moderate', 'Heavy'];

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  void _calculate() {
    double mlPerKg;
    switch (gender) {
      case 'Male':
        mlPerKg = 35.0;
        break;
      case 'Female':
        mlPerKg = 31.0;
        break;
      default:
        mlPerKg = 33.0;
    }
    double baseMl = weight * mlPerKg;

    if (activity == 'Moderate') baseMl += 400;
    if (activity == 'Heavy') baseMl += 800;
    if (isHot) baseMl += 400;
    if (isCold) baseMl += 100;

    baseMl = baseMl.clamp(1500.0, 4000.0);

    dailyWaterLiters = (baseMl / 1000);
    dailyGlasses = (baseMl / 250).round();
    workoutRecommendation = '${baseMl.round()} ml recommended (based on your inputs)';
    pregnancyTip = '3300 ml during pregnancy to support healthy fluid balance.';

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    final bool isDesktop = screenWidth > 1000;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Column(
              children: [
                      buildFeaterHeader(isMobile, context),
                      const SizedBox(height: 16),
                Padding(
 padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: 24),
                           child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPageHeader(isMobile),
                      const SizedBox(height: 24),
                  
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 3, child: _buildCalculatorCard(isMobile)),
                            const SizedBox(width: 24),
                            Expanded(flex: 2, child: _buildResultCard(isMobile)),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _buildCalculatorCard(isMobile),
                            const SizedBox(height: 24),
                            _buildResultCard(isMobile),
                          ],
                        ),
                  
                      const SizedBox(height: 40),
                      _buildBenefitsSection(isMobile),
                      const SizedBox(height: 40),
                      _buildWorkoutAndPregnancyRow(isMobile),
                      const SizedBox(height: 40),
                      _buildDailyTips(isMobile),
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

  Widget _buildPageHeader(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '💧 Water Intake Calculator',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 28 : 36,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Calculate how much water your body needs daily based on your weight, age, activity level, and climate.',
          style: GoogleFonts.poppins(
            fontSize: isMobile ? 14 : 16,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildCalculatorCard(bool isMobile) {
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
                '📋 Your details',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 20 : 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: weight.toString(),
                      decoration: InputDecoration(
                        labelText: '⚖️ Weight (kg)',
                        prefixIcon: const Icon(Icons.monitor_weight, color: AppColors.primary),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (val) => setState(() => weight = double.tryParse(val) ?? weight),
                      style: GoogleFonts.poppins(color: AppColors.textPrimary),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      initialValue: age.toString(),
                      decoration: InputDecoration(
                        labelText: '🎂 Age (years)',
                        prefixIcon: const Icon(Icons.cake, color: AppColors.primary),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (val) => setState(() => age = int.tryParse(val) ?? age),
                      style: GoogleFonts.poppins(color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Gender selection using SegmentedButton
              Text(
                '👤 Gender',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'Female', label: Text('♀️ Female'), icon: Icon(Icons.female)),
                  ButtonSegment(value: 'Male', label: Text('♂️ Male'), icon: Icon(Icons.male)),
                  ButtonSegment(value: 'Other', label: Text('⚧ Other'), icon: Icon(Icons.transgender)),
                ],
                selected: {gender},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    gender = newSelection.first;
                  });
                },
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
                    if (states.contains(MaterialState.selected)) {
                      return AppColors.primary;
                    }
                    return AppColors.surface;
                  }),
                  foregroundColor: MaterialStateProperty.resolveWith<Color>((states) {
                    if (states.contains(MaterialState.selected)) {
                      return Colors.white;
                    }
                    return AppColors.textPrimary;
                  }),
                ),
              ),
              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                value: activity,
                decoration: InputDecoration(
                  labelText: '🏃 Activity Level',
                  prefixIcon: const Icon(Icons.directions_run, color: AppColors.primary),
                ),
                items: activityOptions.map((e) => DropdownMenuItem(value: e, child: Text(e, style: GoogleFonts.poppins()))).toList(),
                onChanged: (val) => setState(() => activity = val!),
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 20),

              Text(
                '🌡️ Climate',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 24,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        value: isHot,
                        onChanged: (v) => setState(() {
                          isHot = v!;
                          if (isHot) isCold = false;
                        }),
                        activeColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      const Text('☀️ Hot', style: TextStyle(fontSize: 16)),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        value: isCold,
                        onChanged: (v) => setState(() {
                          isCold = v!;
                          if (isCold) isHot = false;
                        }),
                        activeColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      const Text('❄️ Cold', style: TextStyle(fontSize: 16)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 28),

              Center(
                child: ElevatedButton(
                  onPressed: _calculate,
                  child: const Text('💧 Calculate Water Intake'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard(bool isMobile) {
    String litersDisplay = dailyWaterLiters.toStringAsFixed(1);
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
            children: [
              Text(
                '💧 Daily Water Intake',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 20 : 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '$litersDisplay Liters / Day',
                style: GoogleFonts.poppins(
                  fontSize: isMobile ? 36 : 44,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '≈ $dailyGlasses Glasses 🥛',
                style: GoogleFonts.poppins(fontSize: isMobile ? 18 : 20, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lightPeach,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _factItem('⏱️ Every 2h'),
                    _factItem('🔥 2-3L'),
                    _factItem('💪 ${(dailyWaterLiters*1000).round()} ml'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _factItem(String label) {
    return Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary));
  }

  Widget _buildBenefitsSection(bool isMobile) {
    final benefits = [
      {
        'emoji': '☀️',
        'title': 'Drink water after waking up',
        'desc': 'Start your day with a glass of water to kick start your metabolism.',
      },
      {
        'emoji': '⚡',
        'title': 'Boosts Energy',
        'desc': 'Healing a glass of water before the morning starts.',
      },
      {
        'emoji': '💪',
        'title': 'Drink during workouts',
        'desc': 'Stay hydrated by drinking water before, during & after exercising.',
      },
      {
        'emoji': '🤰',
        'title': 'Pregnancy Hydration',
        'desc': 'Drink 300 ml during pregnancy to increase water intake for supporting healthy fluid balance.',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '✨ Benefits of Staying Hydrated',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 22 : 26,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 20),
        AnimationLimiter(
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: !isMobile? 2 : 1,
            childAspectRatio: !isMobile ? 4.0 : 2.5,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            children: benefits.asMap().entries.map((entry) {
              int index = entry.key;
              var benefit = entry.value;
              return AnimationConfiguration.staggeredGrid(
                position: index,
                duration: const Duration(milliseconds: 500),
                columnCount: 2,
                child: ScaleAnimation(
                  child: Card(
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
                            Text(benefit['emoji']!, style: const TextStyle(fontSize: 32)),
                            const SizedBox(height: 6),
                            Text(
                              benefit['title']!,
                              style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              benefit['desc']!,
                              style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildWorkoutAndPregnancyRow(bool isMobile) {
    final isWide = !isMobile;
    return isWide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildWorkoutCard(isMobile)),
              const SizedBox(width: 20),
              Expanded(child: _buildPregnancyCard(isMobile)),
            ],
          )
        : Column(
            children: [
              _buildWorkoutCard(isMobile),
              const SizedBox(height: 20),
              _buildPregnancyCard(isMobile),
            ],
          );
  }

  Widget _buildWorkoutCard(bool isMobile) {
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
                '🏋️ Workout Adjustment',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              _tipRow('💧', workoutRecommendation),
              const SizedBox(height: 8),
              _tipRow('⏱️', 'Drink water every 2 hours'),
              const SizedBox(height: 8),
              _tipRow('❤️', 'Healthy adults need 2-3 liters of water per day.'),
              const SizedBox(height: 16),
              const Divider(color: AppColors.border),
              const SizedBox(height: 8),
              Text(
                '🧃 Drink-exterss',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                'Staging on an extesst',
                style: GoogleFonts.poppins(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPregnancyCard(bool isMobile) {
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
                '🤰 Pregnancy Hydration',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              _tipRow('🤰', pregnancyTip),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tipRow(String emoji, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(fontSize: 15, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }

  Widget _buildDailyTips(bool isMobile) {
    final tips = [
      {'emoji': '☀️', 'label': 'Drink water after waking up'},
      {'emoji': '🍽️', 'label': 'Drink before meals'},
      {'emoji': '💪', 'label': 'Drink during workouts'},
      {'emoji': '🧴', 'label': 'Carry a water bottle'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '📝 Daily Hydration Tips',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 22 : 26,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 20),
        AnimationLimiter(
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: !isMobile ? 4 : 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: !isMobile ? 2.4 : 1.4,
            children: tips.asMap().entries.map((entry) {
              int index = entry.key;
              var tip = entry.value;
              return AnimationConfiguration.staggeredGrid(
                position: index,
                duration: const Duration(milliseconds: 500),
                columnCount: 4,
                child: ScaleAnimation(
                  child: Card(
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
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(tip['emoji']!, style: const TextStyle(fontSize: 32)),
                            const SizedBox(height: 8),
                            Text(
                              tip['label']!,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
