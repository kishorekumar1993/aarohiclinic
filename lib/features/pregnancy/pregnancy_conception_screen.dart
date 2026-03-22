import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and reusable widgets
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader & buildFeaterFooter


// ----------------------------------------------------------------------------
// Service class for conception calculations (unchanged)
// ----------------------------------------------------------------------------
class ConceptionService {
  static DateTime normalize(DateTime date) => DateTime(date.year, date.month, date.day);

  static DateTime fromDueDate(DateTime dueDate) => normalize(dueDate.subtract(const Duration(days: 266)));

  static DateTime fromLMP(DateTime lmp) => normalize(lmp.add(const Duration(days: 14)));

  static DateTime fromUltrasound(int gestationalWeeks, DateTime ultrasoundDate) {
    return normalize(ultrasoundDate.subtract(Duration(days: gestationalWeeks * 7 - 14)));
  }

  static ({DateTime start, DateTime end}) intercourseRange(DateTime conception) {
    final start = conception.subtract(const Duration(days: 5));
    final end = conception;
    return (start: start, end: end);
  }
}

// ----------------------------------------------------------------------------
// Main Screen – updated with premium design
// ----------------------------------------------------------------------------
class ConceptionCalculatorScreen extends StatefulWidget {
  const ConceptionCalculatorScreen({super.key});

  @override
  State<ConceptionCalculatorScreen> createState() => _ConceptionCalculatorScreenState();
}

class _ConceptionCalculatorScreenState extends State<ConceptionCalculatorScreen> {
  String _basis = 'Due Date';

  DateTime? _dueDate;
  DateTime? _lastPeriodDate;
  DateTime? _ultrasoundDate;
  int? _gestationalWeeks;

  final TextEditingController _dueDateController = TextEditingController();
  final TextEditingController _lastPeriodController = TextEditingController();
  final TextEditingController _ultrasoundDateController = TextEditingController();
  final TextEditingController _weeksController = TextEditingController();

  DateTime? _conceptionDate;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;

  @override
  void initState() {
    super.initState();
    _dueDate = DateTime(2026, 7, 10);
    _dueDateController.text = DateFormat('MMM d, yyyy').format(_dueDate!);
    _calculate();
  }

  void _calculate() {
    if (_basis == 'Due Date' && _dueDate != null) {
      _conceptionDate = ConceptionService.fromDueDate(_dueDate!);
    } else if (_basis == 'Last Period' && _lastPeriodDate != null) {
      _conceptionDate = ConceptionService.fromLMP(_lastPeriodDate!);
    } else if (_basis == 'Ultrasound' && _ultrasoundDate != null && _gestationalWeeks != null) {
      _conceptionDate = ConceptionService.fromUltrasound(_gestationalWeeks!, _ultrasoundDate!);
    } else {
      _conceptionDate = null;
      _rangeStart = null;
      _rangeEnd = null;
      setState(() {});
      return;
    }

    final range = ConceptionService.intercourseRange(_conceptionDate!);
    _rangeStart = range.start;
    _rangeEnd = range.end;
    setState(() {});
  }

  void _validateAndCalculate() {
    if (_basis == 'Due Date' && _dueDate == null) {
      _showError('Please select a due date.');
      return;
    }
    if (_basis == 'Last Period') {
      if (_lastPeriodDate == null) {
        _showError('Please select the first day of your last period.');
        return;
      }
      if (_lastPeriodDate!.isAfter(DateTime.now())) {
        _showError('Last period date cannot be in the future.');
        return;
      }
    }
    if (_basis == 'Ultrasound') {
      if (_ultrasoundDate == null) {
        _showError('Please select the ultrasound date.');
        return;
      }
      if (_gestationalWeeks == null || _gestationalWeeks! < 4 || _gestationalWeeks! > 42) {
        _showError('Please enter a valid gestational age (4–42 weeks).');
        return;
      }
    }
    _calculate();
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.poppins()),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Future<void> _selectDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() {
        _dueDate = ConceptionService.normalize(picked);
        _dueDateController.text = DateFormat('MMM d, yyyy').format(_dueDate!);
      });
    }
  }

  Future<void> _selectLastPeriodDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _lastPeriodDate ?? DateTime.now().subtract(const Duration(days: 280)),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _lastPeriodDate = ConceptionService.normalize(picked);
        _lastPeriodController.text = DateFormat('MMM d, yyyy').format(_lastPeriodDate!);
      });
    }
  }

  Future<void> _selectUltrasoundDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _ultrasoundDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _ultrasoundDate = ConceptionService.normalize(picked);
        _ultrasoundDateController.text = DateFormat('MMM d, yyyy').format(_ultrasoundDate!);
      });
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
                      buildFeaterHeader(isMobile, context),
                Padding(
  padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: 24),
                          child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // const SizedBox(height: 16),
                      _buildPageHeader(isMobile),
                      const SizedBox(height: 24),
                  
                      _buildInputCard(),
                      const SizedBox(height: 24),
                      if (_conceptionDate != null) _buildResultsCard(),
                      const SizedBox(height: 24),
                      _buildRelatedLinks(),
                      const SizedBox(height: 24),
                      _buildInfoSections(),
                      const SizedBox(height: 32),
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
          '🤰 Pregnancy Conception Calculator',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 28 : 36,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'The Pregnancy Conception Calculator estimates the date of conception based on the expected due date, last period, or ultrasound. It also provides a range of days when intercourse may have led to conception.',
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
                '✏️ Modify the values and click the calculate button to use',
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 20),
              Text(
                '📋 Calculate Based On:',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 24,
                children: [
                  _buildRadioTile('📅 Due Date', 'Due Date'),
                  _buildRadioTile('🩸 Last Period', 'Last Period'),
                  _buildRadioTile('🩺 Ultrasound', 'Ultrasound'),
                ],
              ),
              const SizedBox(height: 20),

              if (_basis == 'Due Date') _buildDueDateField(),
              if (_basis == 'Last Period') _buildLastPeriodField(),
              if (_basis == 'Ultrasound') _buildUltrasoundField(),

              const SizedBox(height: 24),

              Center(
                child: ElevatedButton(
                  onPressed: _validateAndCalculate,
                  child: const Text('🔍 Calculate'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadioTile(String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<String>(
          value: value,
          groupValue: _basis,
          onChanged: (val) => setState(() => _basis = val!),
          activeColor: AppColors.primary,
        ),
        Text(label, style: GoogleFonts.poppins(color: AppColors.textPrimary)),
      ],
    );
  }

  Widget _buildDueDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '📅 Your Due Date:',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        _buildDatePickerField(
          controller: _dueDateController,
          onTap: _selectDueDate,
          hint: 'Select due date',
        ),
      ],
    );
  }

  Widget _buildLastPeriodField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '🩸 First Day of Last Period:',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        _buildDatePickerField(
          controller: _lastPeriodController,
          onTap: _selectLastPeriodDate,
          hint: 'Select date',
        ),
      ],
    );
  }

  Widget _buildUltrasoundField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '🩺 Ultrasound Date:',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        _buildDatePickerField(
          controller: _ultrasoundDateController,
          onTap: _selectUltrasoundDate,
          hint: 'Select ultrasound date',
        ),
        const SizedBox(height: 16),
        Text(
          '📊 Gestational Age (weeks):',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _weeksController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'e.g., 20',
            suffixText: 'weeks',
            prefixIcon: const Icon(Icons.calendar_today, color: AppColors.primary),
          ),
          style: GoogleFonts.poppins(color: AppColors.textPrimary),
          onChanged: (val) {
            final parsed = int.tryParse(val);
            if (parsed != null && parsed >= 4 && parsed <= 42) {
              setState(() => _gestationalWeeks = parsed);
            } else {
              setState(() => _gestationalWeeks = null);
            }
          },
        ),
      ],
    );
  }

  Widget _buildDatePickerField({required TextEditingController controller, required VoidCallback onTap, required String hint}) {
    return InkWell(
      onTap: onTap,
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
              controller.text.isEmpty ? hint : controller.text,
              style: GoogleFonts.poppins(
                color: controller.text.isEmpty ? AppColors.textSecondary : AppColors.textPrimary,
              ),
            ),
            const Icon(Icons.calendar_today, color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsCard() {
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
                '🎯 Estimated Conception',
                style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),
              _resultRow(
                icon: Icons.calendar_today,
                label: '📅 Most likely conception date:',
                value: DateFormat('MMMM d, yyyy').format(_conceptionDate!),
              ),
              const SizedBox(height: 16),
              _resultRow(
                icon: Icons.date_range,
                label: '🗓️ Possible intercourse window:',
                value: '${DateFormat('MMMM d, yyyy').format(_rangeStart!)} – ${DateFormat('MMMM d, yyyy').format(_rangeEnd!)}',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultRow({required IconData icon, required String label, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRelatedLinks() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Text(
          '🔗 Related: ',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
        _linkButton('🤰 Conception Calculator'),
        Text('|', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
        _linkButton('👶 Pregnancy Calculator'),
        Text('|', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
        _linkButton('📅 Due Date Calculator'),
      ],
    );
  }

  Widget _linkButton(String label) {
    return TextButton(
      onPressed: () {},
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label, style: GoogleFonts.poppins(color: AppColors.primary)),
    );
  }

  Widget _buildInfoSections() {
    final infoItems = [
      {
        'title': '❓ When Did I Conceive?',
        'content': 'Many women ask this question when trying to figure out the exact day their pregnancy began. Often, gestational age, or the age of the baby, is calculated from the first day of the mother\'s last menstrual period. Biologically, the baby was not conceived until ovulation and the fertilization of the egg, which usually happens at least 10 days after the first day of the mother\'s last menstrual period.\n\n'
            'Because there are many factors surrounding conception, it is difficult to pinpoint an exact date of conception. This calculator helps to estimate the date range of real conception and a possible range of days during which sexual intercourse might have led to conception. There are a few methods that can be used to estimate the conception dates.',
      },
      {
        'title': '🩸 Last Menstrual Period',
        'content': 'Conception usually occurs around 11-21 days after the first day of the last period of a woman who has a regular period. The estimation of conception date is based on this, but is rarely ever exact since it is difficult to know exactly when ovulation occurs. Estimating conception date can also be more difficult for women who have irregular periods, or for those who don\'t remember the first day of their last period. In cases like these, one of the more accurate ways to estimate gestational age is through the use of an ultrasound.',
      },
      {
        'title': '📅 Due Date',
        'content': 'An estimated due date, usually based on a sonogram, is typically obtained from a healthcare provider during a prenatal visit. Based on this due date, a range of possible conception dates can be calculated.',
      },
      {
        'title': '🩺 Ultrasound',
        'content': 'An ultrasound, on a basic level, uses sound waves to create images of internal body structures. An ultrasound used in the context of examining the progress of the fetus in pregnant women is referred to as an "obstetric ultrasound." This is done in real-time and is a fairly standard procedure that is part of prenatal care in many countries, as it can provide information about the health of the mother and embryo/fetus, as well as the overall progress and timing of the pregnancy. Ultrasounds can be used to measure a fetus as early as five or six weeks following the mother\'s last menstrual period. It is a more accurate measure in early pregnancy than it is in later stages. Ultrasound can be used in conjunction with estimates based on the last menstrual period to determine a more accurate gestational age.',
      },
      {
        'title': '🧬 Fertilization, Conception, and Pregnancy',
        'content': 'Fertilization and conception are terms that are often used interchangeably. This calculator uses the medical and scientific definition of the terms. Fertilization occurs when the sperm and the egg combine in the fallopian tube, producing a fertilized egg, and beginning the process in which an embryo develops.\n\n'
            'Conception refers to the process of becoming pregnant, which scientifically involves both fertilization as well as implantation into the wall of the uterus. On the state level (in the U.S.) there is some confusion between the use of the terms conception and fertilization due to differences in the definitions used. In some cases, a woman is considered pregnant after fertilization, but this is not in line with well-established scientific and medical definitions. The long-standing view of those in the medical profession, as well as federal policy (in the U.S.) considers a woman pregnant when a fertilized egg has implanted into the wall of her uterus. When this has occurred, the woman is said to have conceived. In other words, conception, medically and scientifically, requires both fertilization and implantation, and a woman is not considered pregnant until both have occurred.',
      },
    ];

    return AnimationLimiter(
      child: Column(
        children: infoItems.asMap().entries.map((entry) {
          int index = entry.key;
          var item = entry.value;
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 500),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _InfoCard(title: item['title']!, content: item['content']!),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFooter() {
    // buildFeaterFooter is already used at the end of Column, so this is not needed separately.
    // But we have already included buildFeaterFooter above.
    return const SizedBox.shrink();
  }
}

// ----------------------------------------------------------------------------
// Reusable Info Card (updated with premium styling)
// ----------------------------------------------------------------------------
class _InfoCard extends StatelessWidget {
  final String title;
  final String content;

  const _InfoCard({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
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
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              Text(
                content,
                style: GoogleFonts.poppins(fontSize: 14, height: 1.5, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}