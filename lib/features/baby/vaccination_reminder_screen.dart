import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and reusable widgets
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader & buildFeaterFooter

// ----------------------------------------------------------------------------
// Vaccine data model with status (unchanged)
// ----------------------------------------------------------------------------
enum VaccineStatus { dueNow, upcoming, completed, optional }

class Vaccine {
  final String name;
  final String timingDescription;
  final String description;
  final String benefit;
  final IconData icon;
  final bool isGovernmentRecommended;
  final VaccineStatus status;

  Vaccine({
    required this.name,
    required this.timingDescription,
    required this.description,
    required this.benefit,
    required this.icon,
    required this.isGovernmentRecommended,
    required this.status,
  });
}

// ----------------------------------------------------------------------------
// Vaccine data service – India specific with week-based logic (unchanged)
// ----------------------------------------------------------------------------
class VaccineService {
  static List<Vaccine> getRecommended(int week) {
    List<Vaccine> result = [];

    if (week >= 1) {
      VaccineStatus status;
      if (week < 12) {
        status = VaccineStatus.upcoming;
      } else if (week >= 12 && week <= 16) {
        status = VaccineStatus.dueNow;
      } else {
        status = VaccineStatus.completed;
      }
      result.add(
        Vaccine(
          name: 'Td Dose 1 (Tetanus-diphtheria)',
          timingDescription: 'Recommended at 12–16 weeks',
          description:
              'First dose of Td vaccine. Essential for preventing neonatal tetanus.',
          benefit: 'Part of India\'s Universal Immunisation Programme (UIP).',
          icon: Icons.health_and_safety,
          isGovernmentRecommended: true,
          status: status,
        ),
      );
    }

    if (week >= 1) {
      VaccineStatus status;
      if (week < 16) {
        status = VaccineStatus.upcoming;
      } else if (week >= 16 && week <= 20) {
        status = VaccineStatus.dueNow;
      } else {
        status = VaccineStatus.completed;
      }
      result.add(
        Vaccine(
          name: 'Td Dose 2 (Tetanus-diphtheria)',
          timingDescription: '4 weeks after Dose 1 (16–20 weeks)',
          description:
              'Second dose of Td vaccine. Completes tetanus protection.',
          benefit:
              'If previously vaccinated within 3 years, only one booster is needed.',
          icon: Icons.health_and_safety,
          isGovernmentRecommended: true,
          status: status,
        ),
      );
    }

    if (week >= 1) {
      result.add(
        Vaccine(
          name: 'COVID-19 Vaccine',
          timingDescription: 'Any trimester (if not previously vaccinated)',
          description:
              'Recommended by Government of India for all pregnant women.',
          benefit: 'Protects from severe COVID-19 illness.',
          icon: Icons.vaccines,
          isGovernmentRecommended: true,
          status: VaccineStatus.optional,
        ),
      );
    }

    if (week >= 1) {
      result.add(
        Vaccine(
          name: 'Influenza Vaccine',
          timingDescription: 'Any trimester (optional)',
          description:
              'WHO recommends, but not part of India\'s UIP. Discuss with your doctor.',
          benefit: 'Reduces flu-related complications.',
          icon: Icons.local_hospital_sharp,
          isGovernmentRecommended: false,
          status: VaccineStatus.optional,
        ),
      );
    }

    return result;
  }
}

// ----------------------------------------------------------------------------
// Baby vaccination schedule (for extra section) – unchanged
// ----------------------------------------------------------------------------
class BabyVaccine {
  final String age;
  final String vaccines;
  BabyVaccine({required this.age, required this.vaccines});
}

List<BabyVaccine> babyVaccines = [
  BabyVaccine(age: 'At birth', vaccines: 'BCG, OPV-0, Hepatitis B-1'),
  BabyVaccine(
    age: '6 weeks',
    vaccines: 'DPT-1, OPV-1, Hepatitis B-2, IPV-1, PCV-1, Rotavirus-1',
  ),
  BabyVaccine(
    age: '10 weeks',
    vaccines: 'DPT-2, OPV-2, Hepatitis B-3, IPV-2, PCV-2, Rotavirus-2',
  ),
  BabyVaccine(
    age: '14 weeks',
    vaccines: 'DPT-3, OPV-3, IPV-3, PCV-3, Rotavirus-3',
  ),
];

// ----------------------------------------------------------------------------
// Main Screen – updated with premium design
// ----------------------------------------------------------------------------
class VaccinationReminderScreen extends StatefulWidget {
  const VaccinationReminderScreen({super.key});

  @override
  State<VaccinationReminderScreen> createState() =>
      _VaccinationReminderScreenState();
}

class _VaccinationReminderScreenState extends State<VaccinationReminderScreen> {
  final TextEditingController _weekController = TextEditingController();
  int? _pregnancyWeek;
  List<Vaccine> _recommendedVaccines = [];
  bool _reminderEnabled = false;

  @override
  void initState() {
    super.initState();
    _weekController.text = '28';
    _pregnancyWeek = 28;
    _updateRecommendations();
  }

  void _updateRecommendations() {
    if (_pregnancyWeek != null &&
        _pregnancyWeek! >= 1 &&
        _pregnancyWeek! <= 40) {
      setState(() {
        _recommendedVaccines = VaccineService.getRecommended(_pregnancyWeek!);
      });
    } else {
      setState(() {
        _recommendedVaccines = [];
      });
    }
  }

  void _calculate() {
    final text = _weekController.text;
    if (text.isEmpty) {
      _showError('Please enter your pregnancy week.');
      return;
    }
    final week = int.tryParse(text);
    if (week == null || week < 1 || week > 40) {
      _showError('Please enter a valid week between 1 and 40.');
      return;
    }
    setState(() {
      _pregnancyWeek = week;
    });
    _updateRecommendations();
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.poppins()),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _consultDoctor() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Consult Your Doctor'),
        content: const Text(
          'Please contact your healthcare provider to discuss which vaccines are right for you based on your medical history and local guidelines.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    final bool isDesktop = screenWidth > 900;
    final progress = _pregnancyWeek != null ? _pregnancyWeek! / 40 : 0.0;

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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      _buildPageHeader(isMobile),
                      const SizedBox(height: 24),

                      // Progress bar if week entered
                      if (_pregnancyWeek != null)
                        _buildProgressBar(progress, isMobile),

                      const SizedBox(height: 24),

                      // Main card with input and results side by side on desktop
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 3, child: _buildInputCard(isMobile)),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 2,
                              child: _buildRecommendationsCard(isMobile),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _buildInputCard(isMobile),
                            const SizedBox(height: 24),
                            _buildRecommendationsCard(isMobile),
                          ],
                        ),

                      const SizedBox(height: 40),

                      // Reminder toggle & consult button
                      _buildActionsCard(isMobile),

                      const SizedBox(height: 40),

                      // India-specific context card
                      _buildIndiaContextCard(isMobile),

                      const SizedBox(height: 40),

                      // Baby vaccination schedule
                      _buildBabyVaccineCard(isMobile),

                      const SizedBox(height: 40),

                      // Source reference
                      _buildSourceCard(),

                      const SizedBox(height: 40),

                      // Disclaimer
                      _buildDisclaimer(),

                      const SizedBox(height: 40),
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
          '💉 Vaccination Reminder',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 28 : 36,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Stay on track with recommended vaccines during pregnancy based on Indian government guidelines.',
          style: GoogleFonts.poppins(
            fontSize: isMobile ? 14 : 16,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar(double progress, bool isMobile) {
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
          padding: EdgeInsets.all(isMobile ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📊 Pregnancy progress',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: isMobile ? 14 : 16,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 12,
                  backgroundColor: AppColors.border,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Week ${_pregnancyWeek} of 40',
                style: GoogleFonts.poppins(
                  fontSize: isMobile ? 12 : 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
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
                '📋 Your details',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 20 : 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),

              TextFormField(
                controller: _weekController,
                decoration: InputDecoration(
                  labelText: 'Pregnancy Week (1–40)',
                  prefixIcon: const Icon(
                    Icons.calendar_today,
                    color: AppColors.primary,
                  ),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 28),

              Center(
                child: ElevatedButton(
                  onPressed: _calculate,
                  child: const Text('Check Vaccines'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecommendationsCard(bool isMobile) {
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
                'Recommended Vaccines',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 20 : 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),

              if (_recommendedVaccines.isNotEmpty)
                AnimationLimiter(
                  child: Column(
                    children: _recommendedVaccines.asMap().entries.map((entry) {
                      int index = entry.key;
                      Vaccine v = entry.value;
                      return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: const Duration(milliseconds: 500),
                        child: SlideAnimation(
                          verticalOffset: 50.0,
                          child: FadeInAnimation(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _vaccineTile(v),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                )
              else if (_pregnancyWeek != null)
                Center(
                  child: Text(
                    'No specific vaccines recommended for this week.',
                    style: GoogleFonts.poppins(color: AppColors.textSecondary),
                  ),
                )
              else
                Center(
                  child: Text(
                    'Enter your week to see recommendations.',
                    style: GoogleFonts.poppins(color: AppColors.textSecondary),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _vaccineTile(Vaccine vaccine) {
    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (vaccine.status) {
      case VaccineStatus.dueNow:
        statusColor = Colors.green;
        statusIcon = Icons.notifications_active;
        statusText = 'Due Now';
        break;
      case VaccineStatus.upcoming:
        statusColor = Colors.orange;
        statusIcon = Icons.schedule;
        statusText = 'Upcoming';
        break;
      case VaccineStatus.completed:
        statusColor = Colors.grey;
        statusIcon = Icons.check_circle;
        statusText = 'Completed (if taken)';
        break;
      case VaccineStatus.optional:
        statusColor = Colors.blue;
        statusIcon = Icons.info;
        statusText = 'Optional';
        break;
    }

    final backgroundColor = vaccine.isGovernmentRecommended
        ? AppColors.lightPeach.withOpacity(0.7)
        : AppColors.lightPink.withOpacity(0.7);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: vaccine.isGovernmentRecommended
              ? AppColors.primary.withOpacity(0.3)
              : AppColors.accentPurple.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            vaccine.icon,
            size: 32,
            color: vaccine.isGovernmentRecommended
                ? AppColors.primary
                : AppColors.accentPurple,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        vaccine.name,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (vaccine.isGovernmentRecommended)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'UIP',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  vaccine.timingDescription,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: vaccine.isGovernmentRecommended
                        ? AppColors.primary
                        : AppColors.accentPurple,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  vaccine.description,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Benefit: ${vaccine.benefit}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(statusIcon, size: 16, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      statusText,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsCard(bool isMobile) {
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
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Set reminder for due vaccines',
                    style: GoogleFonts.poppins(
                      fontSize: isMobile ? 14 : 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Switch(
                    value: _reminderEnabled,
                    onChanged: (val) {
                      setState(() {
                        _reminderEnabled = val;
                      });
                      if (val) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Reminder set (simulated). In a real app, notifications would be scheduled.',
                              style: GoogleFonts.poppins(),
                            ),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      }
                    },
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Center(
                child: ElevatedButton.icon(
                  onPressed: _consultDoctor,
                  icon: const Icon(Icons.medical_services),
                  label: const Text('Consult Doctor'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    side: BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIndiaContextCard(bool isMobile) {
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
                  const Text('🇮🇳', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 8),
                  Text(
                    'India-specific guidelines',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isMobile ? 18 : 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                '• Td (Tetanus-diphtheria) vaccine is provided free under the Universal Immunization Programme (UIP).\n'
                '• Two doses are recommended: first at 12–16 weeks, second 4 weeks later.\n'
                '• COVID-19 vaccine is also recommended for all pregnant women.\n'
                '• Influenza vaccine is optional (not in UIP).\n'
                '• Tdap (whooping cough) is not currently recommended in India.',
                style: TextStyle(fontSize: 14, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBabyVaccineCard(bool isMobile) {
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
                '👶 Baby vaccination schedule (India)',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ...babyVaccines.map(
                (bv) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 80,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.lightPeach,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          bv.age,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          bv.vaccines,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Source: Government of India, Ministry of Health',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSourceCard() {
    return Card(
      color: AppColors.background,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📚 Sources:',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '• Government of India, Ministry of Health & Family Welfare\n'
              '• Universal Immunization Programme (UIP)\n'
              '• WHO guidelines on vaccination in pregnancy',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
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
          '⚠ This vaccination reminder is based on Indian government guidelines and is for informational purposes only. Always consult your healthcare provider before taking any vaccine.',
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
