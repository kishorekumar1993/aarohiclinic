import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and reusable widgets
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader & buildFeaterFooter


// ----------------------------------------------------------------------------
// Service class for pregnancy calculations (unchanged)
// ----------------------------------------------------------------------------
class PregnancyService {
  static DateTime normalize(DateTime date) => DateTime(date.year, date.month, date.day);

  static DateTime dueDateFromLMP(DateTime lmp) => lmp.add(const Duration(days: 280));

  static int currentWeek(DateTime lmp) {
    final today = normalize(DateTime.now());
    final diff = today.difference(lmp).inDays;
    if (diff < 0) return 0;
    return (diff ~/ 7) + 1;
  }

  static int daysRemaining(DateTime dueDate) {
    final today = normalize(DateTime.now());
    return dueDate.difference(today).inDays;
  }

  static String trimester(int week) {
    if (week <= 12) return 'First Trimester';
    if (week <= 27) return 'Second Trimester';
    return 'Third Trimester';
  }

  static String babySize(int week) {
    const Map<int, String> sizes = {
      8: 'Raspberry',
      12: 'Lime',
      16: 'Avocado',
      20: 'Banana',
      24: 'Corn',
      28: 'Eggplant',
      32: 'Squash',
      36: 'Lettuce',
      40: 'Pumpkin',
    };
    int closest = 8;
    for (int w in sizes.keys) {
      if (week >= w) closest = w;
    }
    return sizes[closest] ?? 'Poppy seed';
  }

  static DateTime conceptionDate(DateTime lmp) => lmp.add(const Duration(days: 14));
}

// ----------------------------------------------------------------------------
// Main Screen – updated with premium design
// ----------------------------------------------------------------------------
class PregnancyDueDateCalculatorScreen extends StatefulWidget {
  const PregnancyDueDateCalculatorScreen({super.key});

  @override
  State<PregnancyDueDateCalculatorScreen> createState() => _PregnancyDueDateCalculatorScreenState();
}

class _PregnancyDueDateCalculatorScreenState extends State<PregnancyDueDateCalculatorScreen> {
  DateTime? lmpDate;
  DateTime? dueDate;
  int currentWeek = 0;
  int daysRemaining = 0;
  String trimester = '—';
  String babySize = '—';
  DateTime? conception;

  @override
  void initState() {
    super.initState();
    lmpDate = PregnancyService.normalize(DateTime.now().subtract(const Duration(days: 140)));
    _calculate();
  }

  void _calculate() {
    if (lmpDate == null) return;

    if (lmpDate!.isAfter(DateTime.now())) {
      _showError('Last period date cannot be in the future.');
      return;
    }

    dueDate = PregnancyService.dueDateFromLMP(lmpDate!);
    currentWeek = PregnancyService.currentWeek(lmpDate!);
    daysRemaining = PregnancyService.daysRemaining(dueDate!);
    trimester = PregnancyService.trimester(currentWeek);
    babySize = PregnancyService.babySize(currentWeek);
    conception = PregnancyService.conceptionDate(lmpDate!);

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

  Future<void> _selectLmpDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: lmpDate ?? DateTime.now().subtract(const Duration(days: 140)),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        lmpDate = PregnancyService.normalize(picked);
      });
      _calculate();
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
                  
                      // Timeline and Trimester
                      _buildTimelineCard(),
                  
                      const SizedBox(height: 40),
                  
                      // Pregnancy calendar
                      _buildCalendarCard(),
                  
                      const SizedBox(height: 40),
                  
                      // Baby growth and tips (side by side on desktop)
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildBabyGrowthCard()),
                            const SizedBox(width: 24),
                            Expanded(child: _buildTipsCard()),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _buildBabyGrowthCard(),
                            const SizedBox(height: 24),
                            _buildTipsCard(),
                          ],
                        ),
                  
                      const SizedBox(height: 40),
                  
                      // Related tools
                      _buildRelatedTools(),
                  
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
          '🤰 Pregnancy Due Date Calculator',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 28 : 36,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Find your estimated delivery date and track your pregnancy week.',
          style: GoogleFonts.poppins(
            fontSize: isMobile ? 14 : 16,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // Form card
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

              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '📅 Last Menstrual Period',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                subtitle: Text(
                  lmpDate == null ? 'Select date' : DateFormat('dd MMM yyyy').format(lmpDate!),
                  style: GoogleFonts.poppins(color: AppColors.textSecondary),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.calendar_today, color: AppColors.primary),
                  onPressed: _selectLmpDate,
                ),
              ),
              const SizedBox(height: 28),

              Center(
                child: ElevatedButton(
                  onPressed: _calculate,
                  child: const Text('🤰 Calculate Due Date'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Results card
  Widget _buildResultsCard() {
    final due = dueDate != null ? DateFormat('dd MMMM yyyy').format(dueDate!) : '—';
    final weekDisplay = currentWeek > 0 ? 'Week $currentWeek' : '—';
    final daysDisplay = daysRemaining >= 0 ? '$daysRemaining days' : 'Past due';

    final resultItems = [
      {'icon': Icons.calendar_today, 'label': 'Estimated Due Date', 'value': due},
      {'icon': Icons.access_time, 'label': 'Current Pregnancy Week', 'value': weekDisplay},
      {'icon': Icons.hourglass_bottom, 'label': 'Days Remaining', 'value': daysDisplay},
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
                  children: resultItems.asMap().entries.map((entry) {
                    int index = entry.key;
                    var item = entry.value;
                    return AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 500),
                      child: SlideAnimation(
                        verticalOffset: 30.0,
                        child: FadeInAnimation(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Row(
                              children: [
                                Icon(item['icon'] as IconData, color: AppColors.primary, size: 28),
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
                                        style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                      ),
                                    ],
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

  // Timeline card with progress bar and trimester
  Widget _buildTimelineCard() {
    double progress = (currentWeek / 40).clamp(0.0, 1.0);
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
                '📈 Your pregnancy timeline',
                style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),

              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 20,
                  backgroundColor: AppColors.border,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Week 1', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
                  Text('Week $currentWeek of 40', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  Text('Week 40', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
                ],
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lightPeach,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Current Trimester: $trimester',
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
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

  // Pregnancy calendar (month view with highlights)
  Widget _buildCalendarCard() {
    final now = DateTime.now();
    final firstDay = DateTime(now.year, now.month, 1);
    final lastDay = DateTime(now.year, now.month + 1, 0);
    final daysInMonth = lastDay.day;
    int startWeekday = firstDay.weekday - 1; // Monday=0

    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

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
                '📅 Pregnancy calendar',
                style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),

              Wrap(
                spacing: 16,
                children: const [
                  _LegendItem(color: Color(0xFFFFB6B6), label: 'Conception'),
                  _LegendItem(color: Color(0xFF5A9EFF), label: 'Current week'),
                  _LegendItem(color: Color(0xFF6BCB6B), label: 'Due date'),
                ],
              ),
              const SizedBox(height: 16),

              Center(
                child: Text(
                  DateFormat('MMMM yyyy').format(now),
                  style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 8),

              Row(
                children: weekdays.map((day) {
                  return Expanded(
                    child: Text(
                      day,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  childAspectRatio: 1.0,
                ),
                itemCount: ((startWeekday + daysInMonth) / 7).ceil() * 7,
                itemBuilder: (ctx, index) {
                  int dayNumber = index - startWeekday + 1;
                  if (dayNumber < 1 || dayNumber > daysInMonth) {
                    return Container(); // empty cell
                  }
                  final date = DateTime(now.year, now.month, dayNumber);
                  Color? bgColor;

                  if (dueDate != null &&
                      date.year == dueDate!.year &&
                      date.month == dueDate!.month &&
                      date.day == dueDate!.day) {
                    bgColor = const Color(0xFF6BCB6B);
                  } else if (date.year == now.year && date.month == now.month && date.day == now.day) {
                    bgColor = const Color(0xFF5A9EFF);
                  } else if (conception != null &&
                      date.year == conception!.year &&
                      date.month == conception!.month &&
                      date.day == conception!.day) {
                    bgColor = const Color(0xFFFFB6B6);
                  }

                  return Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: bgColor ?? AppColors.border,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '$dayNumber',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: bgColor != null ? Colors.white : AppColors.textPrimary),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Baby growth card
  Widget _buildBabyGrowthCard() {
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
                '👶 Baby growth',
                style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.child_care, color: AppColors.primary, size: 32),
                title: Text(
                  'Week $currentWeek',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                subtitle: Text(
                  'Your baby is about the size of a $babySize.',
                  style: GoogleFonts.poppins(color: AppColors.textSecondary),
                ),
              ),
              const Divider(color: AppColors.border),
              const SizedBox(height: 8),
              Text(
                'Size reference:',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const [
                  Chip(label: Text('Week 8: Raspberry')),
                  Chip(label: Text('Week 12: Lime')),
                  Chip(label: Text('Week 20: Banana')),
                  Chip(label: Text('Week 40: Pumpkin')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Tips card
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
                '💡 Pregnancy tips',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              SizedBox(height: 16),
              _TipTile(icon: Icons.food_bank, text: 'Eat nutritious foods rich in folic acid.'),
              SizedBox(height: 12),
              _TipTile(icon: Icons.water_drop, text: 'Drink enough water during pregnancy.'),
              SizedBox(height: 12),
              _TipTile(icon: Icons.local_hospital, text: 'Schedule regular prenatal checkups.'),
            ],
          ),
        ),
      ),
    );
  }

  // Related tools
  Widget _buildRelatedTools() {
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
                '🔗 Related tools',
                style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: const [
                  Chip(label: Text('Ovulation Calculator'), backgroundColor: AppColors.lightPeach),
                  Chip(label: Text('BMI Calculator'), backgroundColor: AppColors.lightPeach),
                  Chip(label: Text('Water Intake Calculator'), backgroundColor: AppColors.lightPeach),
                  Chip(label: Text('Pregnancy Trimester Tracker'), backgroundColor: AppColors.lightPeach),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Disclaimer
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
          '⚠️ This calculator provides estimates based on standard pregnancy timelines. Actual due dates may vary. Always consult your healthcare provider for medical advice.',
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------------------
// Helper widgets (unchanged but updated with AppColors)
// ----------------------------------------------------------------------------
class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 16, height: 16, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _TipTile extends StatelessWidget {
  final IconData icon;
  final String text;
  const _TipTile({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: GoogleFonts.poppins(color: AppColors.textSecondary))),
      ],
    );
  }
}