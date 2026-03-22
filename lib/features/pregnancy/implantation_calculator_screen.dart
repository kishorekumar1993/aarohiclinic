import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and reusable widgets
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader & buildFeaterFooter

// ----------------------------------------------------------------------------
// Service class for implantation calculations (unchanged)
// ----------------------------------------------------------------------------
class ImplantationService {
  static DateTime normalize(DateTime date) => DateTime(date.year, date.month, date.day);

  static ({DateTime start, DateTime end, DateTime testDate}) natural(DateTime ovulation) {
    final start = normalize(ovulation.add(const Duration(days: 6)));
    final end = normalize(ovulation.add(const Duration(days: 10)));
    final testDate = normalize(ovulation.add(const Duration(days: 14)));
    return (start: start, end: end, testDate: testDate);
  }

  static ({DateTime start, DateTime end, DateTime testDate}) ivf(
    DateTime transferDate,
    String embryoType,
  ) {
    DateTime start, end;
    if (embryoType == 'Day-3 embryo') {
      start = normalize(transferDate.add(const Duration(days: 3)));
      end = normalize(transferDate.add(const Duration(days: 5)));
    } else {
      start = normalize(transferDate.add(const Duration(days: 1)));
      end = normalize(transferDate.add(const Duration(days: 3)));
    }
    final testDate = normalize(transferDate.add(const Duration(days: 10)));
    return (start: start, end: end, testDate: testDate);
  }

  static ({DateTime ovulation, DateTime start, DateTime end, DateTime testDate}) lmp(
    DateTime lmp,
    int cycleLength,
  ) {
    final ovulation = normalize(lmp.add(Duration(days: cycleLength - 14)));
    final natural1 = natural(ovulation);
    return (
      ovulation: ovulation,
      start: natural1.start,
      end: natural1.end,
      testDate: natural1.testDate,
    );
  }
}

// ----------------------------------------------------------------------------
// Main Screen – updated with premium design
// ----------------------------------------------------------------------------
class ImplantationCalculatorScreen extends StatefulWidget {
  const ImplantationCalculatorScreen({super.key});

  @override
  State<ImplantationCalculatorScreen> createState() => _ImplantationCalculatorScreenState();
}

class _ImplantationCalculatorScreenState extends State<ImplantationCalculatorScreen> {
  String _mode = 'natural'; // 'natural', 'ivf', 'lmp'

  // Natural mode
  DateTime? _ovulationDate;

  // IVF mode
  DateTime? _transferDate;
  String _embryoType = 'Day-5 blastocyst';

  // LMP mode
  DateTime? _lmpDate;
  final TextEditingController _cycleController = TextEditingController();
  int _cycleLength = 28;

  // Results
  DateTime? _implantationStart;
  DateTime? _implantationEnd;
  DateTime? _pregnancyTestDate;
  DateTime? _estimatedOvulation;

  @override
  void initState() {
    super.initState();
    _ovulationDate = DateTime.now().subtract(const Duration(days: 7));
    _transferDate = DateTime.now();
    _lmpDate = DateTime.now().subtract(const Duration(days: 28));
    _cycleController.text = '28';
  }

  void _calculate() {
    setState(() {
      if (_mode == 'natural') {
        if (_ovulationDate == null) {
          _showError('Please select an ovulation date.');
          return;
        }
        final result = ImplantationService.natural(_ovulationDate!);
        _implantationStart = result.start;
        _implantationEnd = result.end;
        _pregnancyTestDate = result.testDate;
        _estimatedOvulation = null;
      } else if (_mode == 'ivf') {
        if (_transferDate == null) {
          _showError('Please select an embryo transfer date.');
          return;
        }
        final result = ImplantationService.ivf(_transferDate!, _embryoType);
        _implantationStart = result.start;
        _implantationEnd = result.end;
        _pregnancyTestDate = result.testDate;
        _estimatedOvulation = null;
      } else if (_mode == 'lmp') {
        if (_lmpDate == null) {
          _showError('Please select the first day of your last period.');
          return;
        }
        if (_cycleController.text.isEmpty) {
          _showError('Please enter your cycle length.');
          return;
        }
        final cycle = int.tryParse(_cycleController.text);
        if (cycle == null || cycle < 21 || cycle > 35) {
          _showError('Cycle length must be between 21 and 35 days.');
          return;
        }
        _cycleLength = cycle;
        final result = ImplantationService.lmp(_lmpDate!, _cycleLength);
        _estimatedOvulation = result.ovulation;
        _implantationStart = result.start;
        _implantationEnd = result.end;
        _pregnancyTestDate = result.testDate;
      }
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

  Future<void> _selectDate(BuildContext context, String field) async {
    DateTime initialDate;
    if (field == 'ovulation') initialDate = _ovulationDate ?? DateTime.now();
    else if (field == 'transfer') initialDate = _transferDate ?? DateTime.now();
    else initialDate = _lmpDate ?? DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (field == 'ovulation') _ovulationDate = picked;
        else if (field == 'transfer') _transferDate = picked;
        else _lmpDate = picked;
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
                  
                      // Main input card
                      _buildInputCard(isMobile),
                  
                      const SizedBox(height: 24),
                  
                      // Results card (if any)
                      if (_implantationStart != null) _buildResultCard(isMobile),
                  
                      const SizedBox(height: 40),
                  
                      // Explanation and disclaimer
                      _buildInfoCard(isMobile),
                  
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
          '🧬 Implantation Calculator',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 28 : 32,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Estimate when implantation may occur and when to take a pregnancy test, '
          'based on your ovulation, IVF transfer, or last menstrual period.',
          style: GoogleFonts.poppins(
            fontSize: isMobile ? 14 : 16,
            color: AppColors.textSecondary,
          ),
        ),
      ],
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
                'Select calculation method:',
                style: GoogleFonts.poppins(
                  fontSize: isMobile ? 16 : 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),

              // Mode selection using SegmentedButton for modern look
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'natural', label: Text('🌿 Natural'), icon: Icon(Icons.nature)),
                  ButtonSegment(value: 'ivf', label: Text('🧪 IVF'), icon: Icon(Icons.science)),
                  ButtonSegment(value: 'lmp', label: Text('📆 LMP'), icon: Icon(Icons.calendar_month)),
                ],
                selected: {_mode},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    _mode = newSelection.first;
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

              const SizedBox(height: 24),

              // Dynamic inputs
              if (_mode == 'natural') ...[
                _buildDatePickerField(
                  label: 'Ovulation Date',
                  date: _ovulationDate,
                  icon: Icons.calendar_today,
                  onTap: () => _selectDate(context, 'ovulation'),
                ),
              ] else if (_mode == 'ivf') ...[
                _buildDatePickerField(
                  label: 'Embryo Transfer Date',
                  date: _transferDate,
                  icon: Icons.calendar_today,
                  onTap: () => _selectDate(context, 'transfer'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _embryoType,
                  decoration: InputDecoration(
                    labelText: 'Embryo Type',
                    prefixIcon: const Icon(Icons.science, color: AppColors.primary),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Day-3 embryo', child: Text('Day-3 embryo')),
                    DropdownMenuItem(value: 'Day-5 blastocyst', child: Text('Day-5 blastocyst')),
                  ],
                  onChanged: (val) => setState(() => _embryoType = val!),
                  style: GoogleFonts.poppins(color: AppColors.textPrimary),
                ),
              ] else if (_mode == 'lmp') ...[
                _buildDatePickerField(
                  label: 'Last Menstrual Period',
                  date: _lmpDate,
                  icon: Icons.calendar_today,
                  onTap: () => _selectDate(context, 'lmp'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _cycleController,
                  decoration: InputDecoration(
                    labelText: 'Cycle length (days)',
                    prefixIcon: const Icon(Icons.repeat, color: AppColors.primary),
                  ),
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.poppins(color: AppColors.textPrimary),
                ),
              ],

              const SizedBox(height: 28),

              Center(
                child: ElevatedButton(
                  onPressed: _calculate,
                  child: const Text('🔍 Calculate Implantation Window'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePickerField({
    required String label,
    required DateTime? date,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        InkWell(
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
                  date != null ? DateFormat('MMM d, yyyy').format(date) : 'Select date',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: date != null ? AppColors.textPrimary : AppColors.textSecondary,
                  ),
                ),
                Icon(icon, color: AppColors.primary, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard(bool isMobile) {
    // Prepare result items with icons for staggered animation
    List<Map<String, dynamic>> resultItems = [];
    if (_estimatedOvulation != null) {
      resultItems.add({
        'icon': Icons.calendar_month,
        'label': 'Estimated ovulation',
        'value': DateFormat('dd MMM yyyy').format(_estimatedOvulation!),
      });
    }
    resultItems.add({
      'icon': Icons.play_arrow,
      'label': 'Implantation start',
      'value': DateFormat('dd MMM yyyy').format(_implantationStart!),
    });
    resultItems.add({
      'icon': Icons.stop,
      'label': 'Implantation end',
      'value': DateFormat('dd MMM yyyy').format(_implantationEnd!),
    });
    resultItems.add({
      'icon': Icons.pregnant_woman,
      'label': 'Recommended pregnancy test',
      'value': DateFormat('dd MMM yyyy').format(_pregnancyTestDate!),
    });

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
                '📊 Your Implantation Window',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 20 : 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),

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
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Icon(item['icon'], color: AppColors.primary, size: 24),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    item['label'],
                                    style: GoogleFonts.poppins(color: AppColors.textSecondary),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    item['value'],
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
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
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lightPeach,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Implantation usually occurs 6–10 days after ovulation. '
                  'For IVF, timing depends on embryo age. A pregnancy test is typically reliable 14 days after ovulation or 10 days after embryo transfer.',
                  style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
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
            children: [
              Text(
                'How implantation works',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Implantation is the process where a fertilized egg attaches to the lining of the uterus. '
                'It typically occurs 6–10 days after ovulation. After implantation, the body begins producing hCG, '
                'which pregnancy tests detect. A test taken too early may give a false negative.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 14, height: 1.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  '⚠ This calculator provides estimated timing based on average biological patterns and should not replace professional medical advice.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}