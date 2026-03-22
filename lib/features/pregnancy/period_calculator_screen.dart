import 'package:aarohi/core/widget/appbar.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

// Import your app's theme and colors
import 'package:aarohi/core/theme/colors.dart';

// ----------------------------------------------------------------------------
// Service class for period calculations (unchanged)
// ----------------------------------------------------------------------------
class PeriodService {
  static DateTime normalize(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static List<DateTime> predictPeriodStarts(
    DateTime lmp,
    int cycleLength,
    int numberOfCycles,
  ) {
    List<DateTime> starts = [];
    DateTime current = lmp;
    for (int i = 0; i < numberOfCycles; i++) {
      starts.add(normalize(current));
      current = current.add(Duration(days: cycleLength));
    }
    return starts;
  }

  static List<DateTime> predictPeriodDays(
    DateTime lmp,
    int cycleLength,
    int periodDuration,
    int numberOfCycles,
  ) {
    List<DateTime> days = [];
    DateTime cycleStart = lmp;
    for (int i = 0; i < numberOfCycles; i++) {
      for (int d = 0; d < periodDuration; d++) {
        days.add(normalize(cycleStart.add(Duration(days: d))));
      }
      cycleStart = cycleStart.add(Duration(days: cycleLength));
    }
    return days;
  }

  static Map<DateTime, DayType> predictOvulationDays(
    DateTime lmp,
    int cycleLength,
    int numberOfCycles,
  ) {
    Map<DateTime, DayType> result = {};
    DateTime cycleStart = lmp;
    for (int i = 0; i < numberOfCycles; i++) {
      DateTime nextPeriod = cycleStart.add(Duration(days: cycleLength));
      DateTime ovulation = nextPeriod.subtract(const Duration(days: 14));
      result[normalize(ovulation)] = DayType.ovulation;

      for (int offset = -5; offset <= 0; offset++) {
        DateTime fertileDay = ovulation.add(Duration(days: offset));
        result[normalize(fertileDay)] = DayType.fertile;
      }

      cycleStart = nextPeriod;
    }
    return result;
  }
}

// ----------------------------------------------------------------------------
// Models
// ----------------------------------------------------------------------------
enum DayType { period, fertile, ovulation, normal }

class CalendarDay {
  final DateTime? date;
  final DayType type;

  CalendarDay({required this.date, required this.type});
}

class CalendarMonth {
  final DateTime month;
  final List<CalendarDay> days;

  CalendarMonth({required this.month, required this.days});
}

// ----------------------------------------------------------------------------
// Main Screen – aligned with home page design
// ----------------------------------------------------------------------------
class PeriodCalculatorScreen extends StatefulWidget {
  const PeriodCalculatorScreen({super.key});

  @override
  State<PeriodCalculatorScreen> createState() => _PeriodCalculatorScreenState();
}

class _PeriodCalculatorScreenState extends State<PeriodCalculatorScreen> {
  DateTime? lmpDate;
  int periodDuration = 5;
  int cycleLength = 28;

  final periodController = TextEditingController(text: '5');
  final cycleController = TextEditingController(text: '28');

  List<DateTime> periodDays = [];
  Map<DateTime, DayType> ovulationDays = {};

  static const int numberOfCycles = 3;
  final today = PeriodService.normalize(DateTime.now());

  @override
  void initState() {
    super.initState();
    lmpDate = DateTime(2026, 3, 12);
    _calculate();
  }

  void _calculate() {
    if (lmpDate == null) return;

    if (cycleLength < 21 || cycleLength > 35) {
      _showError('Cycle length should be between 21 and 35 days.');
      return;
    }
    if (periodDuration < 2 || periodDuration > 8) {
      _showError('Period duration should be between 2 and 8 days.');
      return;
    }

    periodDays = PeriodService.predictPeriodDays(
      lmpDate!,
      cycleLength,
      periodDuration,
      numberOfCycles,
    );
    ovulationDays = PeriodService.predictOvulationDays(
      lmpDate!,
      cycleLength,
      numberOfCycles,
    );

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
      initialDate: lmpDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        lmpDate = PeriodService.normalize(picked);
      });
      _calculate();
    }
  }

  List<CalendarMonth> _buildCalendarMonths() {
    if (lmpDate == null) return [];

    DateTime start = lmpDate!;
    DateTime end = lmpDate!.add(
      Duration(days: cycleLength * numberOfCycles + periodDuration),
    );
    Map<DateTime, DayType> allSpecialDays = {};

    for (var d in periodDays) {
      allSpecialDays[d] = DayType.period;
    }

    ovulationDays.forEach((date, type) {
      if (!allSpecialDays.containsKey(date)) {
        allSpecialDays[date] = type;
      }
    });

    List<CalendarMonth> months = [];
    DateTime currentMonth = DateTime(start.year, start.month, 1);
    while (!currentMonth.isAfter(end)) {
      months.add(_buildMonth(currentMonth, allSpecialDays));
      currentMonth = DateTime(currentMonth.year, currentMonth.month + 1, 1);
    }
    return months;
  }

  CalendarMonth _buildMonth(
    DateTime month,
    Map<DateTime, DayType> specialDays,
  ) {
    List<CalendarDay> days = [];
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final daysInMonth = lastDay.day;
    int startWeekday = firstDay.weekday - 1;

    for (int i = 0; i < startWeekday; i++) {
      days.add(CalendarDay(date: null, type: DayType.normal));
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(month.year, month.month, day);
      final type = specialDays[PeriodService.normalize(date)] ?? DayType.normal;
      days.add(CalendarDay(date: date, type: type));
    }

    while (days.length % 7 != 0) {
      days.add(CalendarDay(date: null, type: DayType.normal));
    }

    return CalendarMonth(month: month, days: days);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    final bool isTablet = screenWidth >= 600 && screenWidth < 1000;
    final bool isDesktop = screenWidth > 900;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 24,
            vertical: 24,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildFeaterHeader(isMobile, context),
                  const SizedBox(height: 24),
                  Text(
                    '📅 Period Calculator',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: isMobile ? 28 : 36,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Use this calculator to estimate future period days and ovulation. '
                    'Modify the values and click calculate.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: isMobile ? 14 : 16,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Input row(s) – responsive
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(child: _buildLmpField()),
                        const SizedBox(width: 16),
                        Expanded(child: _buildDurationField()),
                        const SizedBox(width: 16),
                        Expanded(child: _buildCycleField()),
                        const SizedBox(width: 16),
                        ElevatedButton(
                          onPressed: _calculate,
                          child: const Text('🔍 Calculate'),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildLmpField(),
                        const SizedBox(height: 16),
                        _buildDurationField(),
                        const SizedBox(height: 16),
                        _buildCycleField(),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _calculate,
                          child: const Text('🔍 Calculate'),
                        ),
                      ],
                    ),

                  const SizedBox(height: 24),
                  _buildRelatedLinks(),
                  const SizedBox(height: 24),
                  _buildLegend(),
                  const SizedBox(height: 16),
                  ..._buildCalendarMonths()
                      .map((month) => _buildMonthCard(month, isMobile))
                      .toList(),
                  const SizedBox(height: 32),
                  _buildInfoText(),
                  const SizedBox(height: 32),
                  buildFeaterFooter(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLmpField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '📅 First Day of Your Last Period:',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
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
                  lmpDate != null
                      ? DateFormat('MMM d, yyyy').format(lmpDate!)
                      : 'Select date',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Icon(
                  Icons.calendar_today,
                  color: AppColors.primary,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDurationField() {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: periodController,
            decoration: InputDecoration(
              labelText: '⏳ How long did it last?',
              labelStyle: GoogleFonts.poppins(color: AppColors.textSecondary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
            style: GoogleFonts.poppins(color: AppColors.textPrimary),
            keyboardType: TextInputType.number,
            onChanged: (val) => setState(
              () => periodDuration = int.tryParse(val) ?? periodDuration,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'days',
          style: GoogleFonts.poppins(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildCycleField() {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: cycleController,
            decoration: InputDecoration(
              labelText: '🔄 Average Length of Cycles:',
              labelStyle: GoogleFonts.poppins(color: AppColors.textSecondary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
            style: GoogleFonts.poppins(color: AppColors.textPrimary),
            keyboardType: TextInputType.number,
            onChanged: (val) =>
                setState(() => cycleLength = int.tryParse(val) ?? cycleLength),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'days',
          style: GoogleFonts.poppins(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildRelatedLinks() {
    return Wrap(
      spacing: 8,
      children: [
        const Text('Related: ', style: TextStyle(fontWeight: FontWeight.w600)),
        TextButton(
          onPressed: () {},
          child: Text(
            '🤰 Pregnancy Calculator',
            style: TextStyle(color: AppColors.primary),
          ),
        ),
        const Text('|', style: TextStyle(color: AppColors.textSecondary)),
        TextButton(
          onPressed: () {},
          child: Text(
            '🥚 Ovulation Calculator',
            style: TextStyle(color: AppColors.primary),
          ),
        ),
      ],
    );
  }

  Widget _buildLegend() {
    return Wrap(
      spacing: 24,
      children: [
        _legendItem(AppColors.periodColor, '🩸 Period days'),
        _legendItem(AppColors.fertileColor, '🌸 Fertile window'),
        _legendItem(AppColors.ovulationColor, '🥚 Ovulation day'),
      ],
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(label, style: GoogleFonts.poppins(color: AppColors.textPrimary)),
      ],
    );
  }

  Widget _buildMonthCard(CalendarMonth month, bool isMobile) {
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Card(
      elevation: 4,
      shadowColor: AppColors.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                '📅 ${DateFormat('MMMM yyyy').format(month.month)}',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 16 : 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: weekdays.map((day) {
                return Expanded(
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                      fontSize: isMobile ? 12 : 14,
                    ),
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
              itemCount: month.days.length,
              itemBuilder: (ctx, index) {
                final day = month.days[index];
                Color? bgColor;
                bool isToday = false;

                if (day.date != null) {
                  if (day.date!.month == month.month.month) {
                    switch (day.type) {
                      case DayType.period:
                        bgColor = AppColors.periodColor;
                        break;
                      case DayType.fertile:
                        bgColor = AppColors.fertileColor;
                        break;
                      case DayType.ovulation:
                        bgColor = AppColors.ovulationColor;
                        break;
                      default:
                        bgColor = Colors.grey.shade100;
                    }
                    isToday = PeriodService.normalize(day.date!) == today;
                  } else {
                    bgColor = Colors.transparent;
                  }
                } else {
                  bgColor = Colors.transparent;
                }

                return Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(8),
                    border: isToday
                        ? Border.all(color: AppColors.primary, width: 2)
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      day.date != null && day.date!.month == month.month.month
                          ? '${day.date!.day}'
                          : '',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: isToday
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoText() {
    return Card(
      elevation: 4,
      shadowColor: AppColors.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              '📚 Menstrual cycle',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 16),
            Text(
              'The menstrual cycle is a series of changes that occur in a woman\'s body as part of the preparation for the possibility of pregnancy occurring. '
              'It is a cycle that usually begins between 12 and 15 years of age that continues up until menopause, which, on average, occurs at the age of 52. '
              'The menstrual cycle is typically counted from the first day of one period to the first day of the next. It is controlled by the rise and fall of hormones. '
              'The length of a woman\'s menstrual cycle varies. A regular menstrual cycle is considered to be a menstrual cycle where the longest and shortest cycles '
              'vary by less than 8 days. The average menstrual cycle lasts 28 days.\n\n'
              'As part of the menstrual cycle, the lining of the uterus thickens, and an egg, which is required for pregnancy to occur, is produced. The egg is released '
              'from the ovaries in a process called ovulation, which corresponds with the time during which a woman is most fertile (~5 days before ovulation, up through '
              '1-2 days after ovulation). If the egg is not fertilized, pregnancy cannot happen, and the lining of the uterus will shed during a menstrual period, after '
              'which the cycle restarts.\n\n'
              'A period, a commonly used term for referring to menstruation, is a woman\'s regular discharge of blood and mucosal tissue that occurs as part of the '
              'menstrual cycle. Bleeding and discharge of the mucosal lining of the uterus, through the vagina, usually lasts between 2 and 7 days. It occurs in the early '
              'phases of the menstrual cycle, referred to as the menstrual phase, which begins when the egg from a previous cycle is not fertilized. Periods stop during '
              'pregnancy, and typically do not resume during the early stages of breastfeeding. Periods also eventually stop permanently during menopause, usually between '
              'the ages of 49 and 52, and can be defined as having no vaginal bleeding for a year.\n\n'
              'The Period Calculator estimates period days and the most probable ovulation days in calendar form. Period days are the days during which bleeding and '
              'discharge occur. The most probable ovulation days are the days during which a woman is most likely to ovulate.',
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
