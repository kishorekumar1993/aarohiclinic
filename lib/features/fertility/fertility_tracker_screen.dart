import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and reusable widgets
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader & buildFeaterFooter

// ----------------------------------------------------------------------------
// Service class for ovulation calculations (unchanged)
// ----------------------------------------------------------------------------
class OvulationService {
  static DateTime normalize(DateTime date) => DateTime(date.year, date.month, date.day);

  static double probability(int daysFromOvulation) {
    switch (daysFromOvulation) {
      case -1: return 0.31;
      case -2: return 0.27;
      case -3: return 0.16;
      case -4: return 0.14;
      case -5: return 0.10;
      default: return 0.02;
    }
  }

  static ({DateTime? ovulation, DateTime fertileStart, DateTime fertileEnd}) 
      calculateCycle(DateTime cycleStart, int cycleLength, int lutealPhase, String regularity) {
    final cycleEnd = cycleStart.add(Duration(days: cycleLength));
    if (regularity == 'Regular') {
      final ovulation = cycleEnd.subtract(Duration(days: lutealPhase));
      final fertileStart = ovulation.subtract(const Duration(days: 5));
      final fertileEnd = ovulation;
      return (ovulation: ovulation, fertileStart: fertileStart, fertileEnd: fertileEnd);
    } else {
      final fertileStart = cycleStart.add(const Duration(days: 8));
      final fertileEnd = cycleStart.add(const Duration(days: 19));
      return (ovulation: null, fertileStart: fertileStart, fertileEnd: fertileEnd);
    }
  }

  static Map<DateTime, FertilityDayInfo> generateFertilityInfo(
      DateTime cycleStart, int cycleLength, int periodDuration, int lutealPhase, String regularity) {
    final info = <DateTime, FertilityDayInfo>{};
    final lastDay = cycleStart.add(Duration(days: cycleLength * 4));

    DateTime currentStart = cycleStart;
    while (currentStart.isBefore(lastDay)) {
      final res = calculateCycle(currentStart, cycleLength, lutealPhase, regularity);

      for (int i = 0; i < periodDuration; i++) {
        final day = currentStart.add(Duration(days: i));
        info[normalize(day)] = FertilityDayInfo(type: DayType.period, probability: 0.0);
      }

      if (regularity == 'Regular' && res.ovulation != null) {
        for (int offset = -5; offset <= 0; offset++) {
          final day = res.ovulation!.add(Duration(days: offset));
          final prob = probability(offset);
          info[normalize(day)] = FertilityDayInfo(
            type: offset == 0 ? DayType.ovulation : DayType.fertile,
            probability: prob,
          );
        }
      } else if (regularity == 'Irregular') {
        for (int offset = 8; offset <= 19; offset++) {
          final day = currentStart.add(Duration(days: offset));
          if (!info.containsKey(normalize(day))) {
            info[normalize(day)] = FertilityDayInfo(
              type: DayType.fertile,
              probability: 0.15,
            );
          }
        }
      }
      currentStart = currentStart.add(Duration(days: cycleLength));
    }
    return info;
  }

  static List<CyclePrediction> predictCycles(DateTime start, int cycleLength, int lutealPhase, String regularity,
      {int count = 3}) {
    final predictions = <CyclePrediction>[];
    DateTime currentStart = start;
    for (int i = 0; i < count; i++) {
      final cycleEnd = currentStart.add(Duration(days: cycleLength));
      final res = calculateCycle(currentStart, cycleLength, lutealPhase, regularity);
      predictions.add(CyclePrediction(
        cycleNumber: i + 1,
        startDate: currentStart,
        endDate: cycleEnd,
        ovulationDate: res.ovulation,
        fertileStart: res.fertileStart,
        fertileEnd: res.fertileEnd,
      ));
      currentStart = cycleEnd;
    }
    return predictions;
  }
}

// ----------------------------------------------------------------------------
// Models
// ----------------------------------------------------------------------------
enum DayType { empty, period, fertile, ovulation, normal }

class FertilityDayInfo {
  final DayType type;
  final double probability;
  FertilityDayInfo({required this.type, required this.probability});
}

class CalendarDay {
  final DateTime? date;
  final DayType type;
  final double probability;
  CalendarDay({required this.date, required this.type, required this.probability});
}

class CyclePrediction {
  final int cycleNumber;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? ovulationDate;
  final DateTime fertileStart;
  final DateTime fertileEnd;

  CyclePrediction({
    required this.cycleNumber,
    required this.startDate,
    required this.endDate,
    this.ovulationDate,
    required this.fertileStart,
    required this.fertileEnd,
  });
}

// ----------------------------------------------------------------------------
// Home Page – updated with premium design
// ----------------------------------------------------------------------------
class OvulationCalculatorApp extends StatefulWidget {
  const OvulationCalculatorApp({super.key});

  @override
  State<OvulationCalculatorApp> createState() => _OvulationCalculatorAppState();
}

class _OvulationCalculatorAppState extends State<OvulationCalculatorApp> {
  DateTime? lmpDate;
  int cycleLength = 28;
  int periodDuration = 5;
  String regularity = 'Regular';
  int lutealPhase = 14;
  int age = 30;
  bool tryingToConceive = false;

  final cycleController = TextEditingController(text: '28');
  final periodController = TextEditingController(text: '5');
  final lutealController = TextEditingController(text: '14');
  final ageController = TextEditingController(text: '30');

  DateTime? ovulationDate;
  DateTime? fertileStart;
  DateTime? fertileEnd;
  DateTime? nextPeriodDate;
  List<CyclePrediction> upcomingCycles = [];
  Map<DateTime, FertilityDayInfo> fertilityInfo = {};
  DateTime? focusedMonth;

  @override
  void initState() {
    super.initState();
    lmpDate = OvulationService.normalize(DateTime.now().subtract(const Duration(days: 20)));
    focusedMonth = DateTime(lmpDate!.year, lmpDate!.month);
    _calculate();
  }

  @override
  void dispose() {
    cycleController.dispose();
    periodController.dispose();
    lutealController.dispose();
    ageController.dispose();
    super.dispose();
  }

  void _calculate() {
    if (lmpDate == null) return;

    if (cycleLength < 21 || cycleLength > 35) {
      _showError('Cycle length must be between 21 and 35 days.');
      return;
    }
    if (periodDuration < 2 || periodDuration > 8) {
      _showError('Period duration must be between 2 and 8 days.');
      return;
    }
    if (lutealPhase < 10 || lutealPhase > 16) {
      _showError('Luteal phase must be between 10 and 16 days.');
      return;
    }
    if (lmpDate!.isAfter(DateTime.now())) {
      _showError('Last period date cannot be in the future.');
      return;
    }

    nextPeriodDate = lmpDate!.add(Duration(days: cycleLength));
    final current = OvulationService.calculateCycle(lmpDate!, cycleLength, lutealPhase, regularity);
    ovulationDate = current.ovulation;
    fertileStart = current.fertileStart;
    fertileEnd = current.fertileEnd;

    fertilityInfo = OvulationService.generateFertilityInfo(
      lmpDate!, cycleLength, periodDuration, lutealPhase, regularity);

    upcomingCycles = OvulationService.predictCycles(
      lmpDate!, cycleLength, lutealPhase, regularity, count: 3);

    focusedMonth = DateTime(lmpDate!.year, lmpDate!.month);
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

  FertilityDayInfo? _getDayInfo(DateTime date) {
    final normalized = OvulationService.normalize(date);
    return fertilityInfo[normalized];
  }

  List<CalendarDay> _buildMonthDays(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final daysInMonth = lastDay.day;
    int startWeekday = firstDay.weekday - 1;

    List<CalendarDay> days = [];
    for (int i = 0; i < startWeekday; i++) {
      days.add(CalendarDay(date: null, type: DayType.empty, probability: 0.0));
    }
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(month.year, month.month, day);
      final info = _getDayInfo(date);
      DayType type = info?.type ?? DayType.normal;
      double prob = info?.probability ?? 0.0;
      days.add(CalendarDay(date: date, type: type, probability: prob));
    }
    while (days.length % 7 != 0) {
      days.add(CalendarDay(date: null, type: DayType.empty, probability: 0.0));
    }
    return days;
  }

  void _previousMonth() {
    setState(() {
      focusedMonth = DateTime(focusedMonth!.year, focusedMonth!.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      focusedMonth = DateTime(focusedMonth!.year, focusedMonth!.month + 1);
    });
  }

  void _onDayTap(CalendarDay day) {
    if (day.date == null) return;
    final info = _getDayInfo(day.date!);
    String message = 'Date: ${DateFormat('dd MMM yyyy').format(day.date!)}\n';
    message += 'Type: ${_typeToString(day.type)}\n';
    if (info?.probability != null && info!.probability > 0) {
      message += 'Pregnancy chance: ${(info.probability * 100).toStringAsFixed(0)}%';
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(DateFormat('dd MMM yyyy').format(day.date!)),
        content: Text(message, style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  String _typeToString(DayType type) {
    switch (type) {
      case DayType.period: return 'Period';
      case DayType.fertile: return 'Fertile';
      case DayType.ovulation: return 'Ovulation';
      default: return 'Normal';
    }
  }

  Future<void> _shareResults() async {
    final buffer = StringBuffer();
    buffer.writeln('Ovulation Calculator Results');
    buffer.writeln('LMP: ${DateFormat('dd MMM yyyy').format(lmpDate!)}');
    buffer.writeln('Cycle length: $cycleLength days');
    if (regularity == 'Regular' && ovulationDate != null) {
      buffer.writeln('Ovulation: ${DateFormat('dd MMM yyyy').format(ovulationDate!)}');
      buffer.writeln('Fertile window: ${DateFormat('dd MMM').format(fertileStart!)} – ${DateFormat('dd MMM').format(fertileEnd!)}');
    } else {
      buffer.writeln('Fertile window: ${DateFormat('dd MMM').format(fertileStart!)} – ${DateFormat('dd MMM').format(fertileEnd!)}');
    }
    buffer.writeln('Next period: ${DateFormat('dd MMM yyyy').format(nextPeriodDate!)}');
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Results copied to clipboard', style: GoogleFonts.poppins()),
          backgroundColor: AppColors.primary,
        ),
      );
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
                            Expanded(flex: 3, child: _buildFormCard(isMobile)),
                            const SizedBox(width: 24),
                            Expanded(flex: 2, child: _buildResultsCard()),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _buildFormCard(isMobile),
                            const SizedBox(height: 24),
                            _buildResultsCard(),
                          ],
                        ),
                  
                      const SizedBox(height: 40),
                      _buildMultiCycleCard(),
                      const SizedBox(height: 40),
                      if (focusedMonth != null) _buildCalendarCard(isMobile),
                      const SizedBox(height: 40),
                      if (tryingToConceive) _buildTtcMessage(),
                      const SizedBox(height: 40),
                      if (regularity == 'Regular' && ovulationDate != null) _buildProbabilityChart(),
                      const SizedBox(height: 40),
                      _buildEducationalContent(isMobile),
                      const SizedBox(height: 40),
                      _buildDisclaimer(),
                      const SizedBox(height: 40),
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: _shareResults,
                          icon: const Icon(Icons.share),
                          label: const Text('📤 Share Results'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                      buildFeaterFooter(context),
                      const SizedBox(height: 20),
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
          '📅 Ovulation & Fertility Pro',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 28 : 36,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Track your cycle with daily probabilities and multi-cycle forecasts.',
          style: GoogleFonts.poppins(
            fontSize: isMobile ? 14 : 16,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFormCard(bool isMobile) {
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
                '📋 Your cycle details',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 20 : 22,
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
              const SizedBox(height: 16),

              TextFormField(
                controller: cycleController,
                decoration: InputDecoration(
                  labelText: '🔄 Average Cycle Length (days)',
                  prefixIcon: const Icon(Icons.repeat, color: AppColors.primary),
                ),
                keyboardType: TextInputType.number,
                onChanged: (val) => setState(() => cycleLength = int.tryParse(val) ?? cycleLength),
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: periodController,
                decoration: InputDecoration(
                  labelText: '🩸 Period Duration (days)',
                  prefixIcon: const Icon(Icons.water_drop, color: AppColors.primary),
                ),
                keyboardType: TextInputType.number,
                onChanged: (val) => setState(() => periodDuration = int.tryParse(val) ?? periodDuration),
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: regularity,
                decoration: InputDecoration(
                  labelText: '📊 Cycle Regularity',
                  prefixIcon: const Icon(Icons.timeline, color: AppColors.primary),
                ),
                items: const [
                  DropdownMenuItem(value: 'Regular', child: Text('Regular')),
                  DropdownMenuItem(value: 'Irregular', child: Text('Irregular')),
                ],
                onChanged: (val) => setState(() => regularity = val!),
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: lutealController,
                decoration: InputDecoration(
                  labelText: '⏳ Luteal Phase Length (days)',
                  prefixIcon: const Icon(Icons.timer, color: AppColors.primary),
                ),
                keyboardType: TextInputType.number,
                onChanged: (val) => setState(() => lutealPhase = int.tryParse(val) ?? lutealPhase),
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),

              ExpansionTile(
                title: Text(
                  '⚙️ Advanced',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                children: [
                  TextFormField(
                    controller: ageController,
                    decoration: InputDecoration(
                      labelText: '🎂 Age',
                      prefixIcon: const Icon(Icons.cake, color: AppColors.primary),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => setState(() => age = int.tryParse(val) ?? age),
                    style: GoogleFonts.poppins(color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '🤰 Trying to conceive?',
                        style: GoogleFonts.poppins(fontSize: 16, color: AppColors.textPrimary),
                      ),
                      Switch(
                        value: tryingToConceive,
                        onChanged: (val) => setState(() => tryingToConceive = val),
                        activeColor: AppColors.primary,
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 28),

              Center(
                child: ElevatedButton(
                  onPressed: _calculate,
                  child: const Text('🔍 Calculate Fertility'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectLmpDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: lmpDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        lmpDate = OvulationService.normalize(picked);
      });
      _calculate();
    }
  }

  Widget _buildResultsCard() {
    String ovulation = ovulationDate != null ? DateFormat('dd MMM').format(ovulationDate!) : '—';
    String fertile = (fertileStart != null && fertileEnd != null)
        ? '${DateFormat('dd MMM').format(fertileStart!)} – ${DateFormat('dd MMM').format(fertileEnd!)}'
        : '—';
    String nextPeriod = nextPeriodDate != null ? DateFormat('dd MMM').format(nextPeriodDate!) : '—';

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
                '📊 Current cycle results',
                style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 24),

              _resultRow('🥚 Ovulation Date', ovulation),
              const SizedBox(height: 16),
              _resultRow('🌸 Fertile Window', fertile),
              const SizedBox(height: 16),
              _resultRow('📆 Next Period', nextPeriod),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Row(
      children: [
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary)),
              Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMultiCycleCard() {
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
                '📅 Upcoming cycles (next 3)',
                style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),
              AnimationLimiter(
                child: Column(
                  children: upcomingCycles.asMap().entries.map((entry) {
                    int index = entry.key;
                    CyclePrediction cycle = entry.value;
                    return AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 500),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${cycle.cycleNumber}',
                                      style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Cycle ${cycle.cycleNumber}',
                                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '🌸 Fertile: ${DateFormat('dd MMM').format(cycle.fertileStart)} – ${DateFormat('dd MMM').format(cycle.fertileEnd)}',
                                        style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 13),
                                      ),
                                      if (cycle.ovulationDate != null)
                                        Text(
                                          '🥚 Ovulation: ${DateFormat('dd MMM').format(cycle.ovulationDate!)}',
                                          style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 13),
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

  Widget _buildCalendarCard(bool isMobile) {
    final monthDays = _buildMonthDays(focusedMonth!);
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    final periodColor = const Color(0xFFFF6B6B);
    final fertileColor = const Color(0xFF6BCB6B);
    final ovulationColor = const Color(0xFF5A9EFF);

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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: AppColors.primary),
                    onPressed: _previousMonth,
                  ),
                  Text(
                    DateFormat('MMMM yyyy').format(focusedMonth!),
                    style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: AppColors.primary),
                    onPressed: _nextMonth,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                children: [
                  _legendItem(Icons.circle, periodColor, '🩸 Period'),
                  _legendItem(Icons.circle, fertileColor, '🌸 Fertile'),
                  _legendItem(Icons.circle, ovulationColor, '🥚 Ovulation'),
                  if (tryingToConceive) _legendItem(Icons.favorite, Colors.pink, '❤️ Best days'),
                ],
              ),
              const SizedBox(height: 20),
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
                itemCount: monthDays.length,
                itemBuilder: (ctx, index) {
                  final day = monthDays[index];
                  Color bgColor = Colors.transparent;
                  if (day.type != DayType.empty) {
                    switch (day.type) {
                      case DayType.period:
                        bgColor = periodColor;
                        break;
                      case DayType.fertile:
                        bgColor = fertileColor;
                        break;
                      case DayType.ovulation:
                        bgColor = ovulationColor;
                        break;
                      default:
                        bgColor = AppColors.border;
                    }
                  }

                  bool isBestDay = tryingToConceive && day.probability >= 0.27;

                  return GestureDetector(
                    onTap: () => _onDayTap(day),
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(8),
                        border: isBestDay ? Border.all(color: Colors.pink, width: 2) : null,
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Center(
                            child: Text(
                              day.date != null ? '${day.date!.day}' : '',
                              style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                            ),
                          ),
                          if (isBestDay)
                            const Positioned(
                              bottom: 2,
                              child: Icon(Icons.favorite, color: Colors.pink, size: 10),
                            ),
                        ],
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

  Widget _legendItem(IconData icon, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildTtcMessage() {
    final bestDays = fertilityInfo.entries
        .where((e) => e.value.probability >= 0.27 && e.key.isAfter(lmpDate!.subtract(const Duration(days: 1))) && e.key.isBefore(nextPeriodDate!))
        .map((e) => e.key)
        .toList()
      ..sort();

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
                '✨ Best days to conceive',
                style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                children: bestDays.map((date) => Chip(
                  label: Text(DateFormat('dd MMM').format(date), style: GoogleFonts.poppins()),
                  avatar: const Icon(Icons.favorite, color: Colors.pink, size: 18),
                  backgroundColor: Colors.pink.shade50,
                )).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProbabilityChart() {
    List<MapEntry<int, double>> probs = [];
    for (int offset = -5; offset <= 0; offset++) {
      final day = ovulationDate!.add(Duration(days: offset));
      final info = _getDayInfo(day);
      if (info != null) {
        probs.add(MapEntry(offset, info.probability));
      }
    }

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
                '📈 Daily pregnancy probability',
                style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 150,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: probs.map((entry) {
                    final offset = entry.key;
                    final prob = entry.value;
                    String label = offset == 0 ? 'O' : offset.toString();
                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            height: 120 * prob,
                            width: 20,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(label, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                          Text('${(prob * 100).toStringAsFixed(0)}%',
                              style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                        ],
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

  Widget _buildEducationalContent(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '📚 Understanding your fertility',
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
            crossAxisCount: MediaQuery.of(context).size.width > 700 ? 2 : 1,
            childAspectRatio: 3.0,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            children: const [
              _InfoCard(
                title: '🥚 What is ovulation?',
                content: 'Ovulation is the release of an egg from the ovary, usually 14 days before your next period. It’s your most fertile time.',
              ),
              _InfoCard(
                title: '🔍 Signs of ovulation',
                content: 'Changes in cervical mucus (egg‑white consistency), slight rise in basal body temperature, mild cramps.',
              ),
              _InfoCard(
                title: '💪 How to increase fertility',
                content: 'Maintain a healthy weight, eat folate‑rich foods, track your cycle, and have regular intercourse during the fertile window.',
              ),
              _InfoCard(
                title: '👩‍⚕️ When to see a doctor',
                content: 'If you’re under 35 and have been trying for over a year, or over 35 for six months, consult a fertility specialist.',
              ),
            ].asMap().entries.map((entry) {
              int index = entry.key;
              _InfoCard card = entry.value;
              return AnimationConfiguration.staggeredGrid(
                position: index,
                duration: const Duration(milliseconds: 500),
                columnCount: 2,
                child: ScaleAnimation(
                  child: card,
                ),
              );
            }).toList(),
          ),
        ),
      ],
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
          '⚠️ This tool provides estimates only and is not medical advice. Consult a healthcare professional for fertility concerns.',
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------------------
// Reusable info card for educational content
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
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                content,
                style: GoogleFonts.poppins(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}