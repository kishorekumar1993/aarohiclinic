import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and colors
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader and buildFeaterFooter


// ----------------------------------------------------------------------------
// Baby Growth Data Service – unchanged (data only)
// ----------------------------------------------------------------------------
class BabyGrowthData {
  final int week;
  final double lengthCm;
  final double weightG;
  final String fruit;
  final String development;

  BabyGrowthData({
    required this.week,
    required this.lengthCm,
    required this.weightG,
    required this.fruit,
    required this.development,
  });
}

class BabyGrowthService {
  static final Map<int, BabyGrowthData> _baseData = {
    4: BabyGrowthData(
      week: 4,
      lengthCm: 0.1,
      weightG: 0.1,
      fruit: 'Poppy seed',
      development: '• Implantation complete\n• Embryo forms three layers',
    ),
    5: BabyGrowthData(
      week: 5,
      lengthCm: 0.2,
      weightG: 0.2,
      fruit: 'Sesame seed',
      development: '• Heart begins to beat\n• Neural tube forms',
    ),
    6: BabyGrowthData(
      week: 6,
      lengthCm: 0.4,
      weightG: 0.5,
      fruit: 'Lentil',
      development: '• Limb buds appear\n• Heartbeat visible on ultrasound',
    ),
    7: BabyGrowthData(
      week: 7,
      lengthCm: 1.0,
      weightG: 0.8,
      fruit: 'Blueberry',
      development: '• Brain hemispheres grow\n• Arms and legs extend',
    ),
    8: BabyGrowthData(
      week: 8,
      lengthCm: 1.6,
      weightG: 1,
      fruit: 'Raspberry',
      development: '• Fingers and toes start to form\n• Eyelids begin to cover eyes',
    ),
    9: BabyGrowthData(
      week: 9,
      lengthCm: 2.3,
      weightG: 2,
      fruit: 'Olive',
      development: '• Nipples and hair follicles form\n• Baby can move',
    ),
    10: BabyGrowthData(
      week: 10,
      lengthCm: 3.1,
      weightG: 4,
      fruit: 'Prune',
      development: '• Vital organs developed\n• Fingernails appear',
    ),
    11: BabyGrowthData(
      week: 11,
      lengthCm: 4.1,
      weightG: 7,
      fruit: 'Fig',
      development: '• Genitals begin to differentiate\n• Baby yawns and stretches',
    ),
    12: BabyGrowthData(
      week: 12,
      lengthCm: 5.4,
      weightG: 14,
      fruit: 'Lime',
      development: '• Reflexes appear\n• Intestines move into abdomen',
    ),
    13: BabyGrowthData(
      week: 13,
      lengthCm: 7.4,
      weightG: 23,
      fruit: 'Pea pod',
      development: '• Vocal cords form\n• Baby can swallow',
    ),
    14: BabyGrowthData(
      week: 14,
      lengthCm: 8.7,
      weightG: 43,
      fruit: 'Lemon',
      development: '• Lanugo covers skin\n• Liver produces bile',
    ),
    15: BabyGrowthData(
      week: 15,
      lengthCm: 10.1,
      weightG: 70,
      fruit: 'Apple',
      development: '• Baby can hear muffled sounds\n• Hair pattern forms',
    ),
    16: BabyGrowthData(
      week: 16,
      lengthCm: 11.6,
      weightG: 100,
      fruit: 'Avocado',
      development: '• Eyes move slowly\n• Skeleton hardens',
    ),
    17: BabyGrowthData(
      week: 17,
      lengthCm: 13.0,
      weightG: 140,
      fruit: 'Pear',
      development: '• Fat begins to form\n• Umbilical cord thickens',
    ),
    18: BabyGrowthData(
      week: 18,
      lengthCm: 14.2,
      weightG: 190,
      fruit: 'Bell pepper',
      development: '• Baby can hiccup\n• Myelin forms around nerves',
    ),
    19: BabyGrowthData(
      week: 19,
      lengthCm: 15.3,
      weightG: 240,
      fruit: 'Tomato',
      development: '• Vernix caseosa coats skin\n• Baby kicks harder',
    ),
    20: BabyGrowthData(
      week: 20,
      lengthCm: 16.4,
      weightG: 300,
      fruit: 'Banana',
      development: '• Hair and nails grow\n• Baby can hear sounds',
    ),
    21: BabyGrowthData(
      week: 21,
      lengthCm: 27.0,
      weightG: 360,
      fruit: 'Carrot',
      development: '• Taste buds form\n• Swallows amniotic fluid',
    ),
    22: BabyGrowthData(
      week: 22,
      lengthCm: 28.0,
      weightG: 430,
      fruit: 'Spaghetti squash',
      development: '• Eyebrows and eyelids fully formed',
    ),
    23: BabyGrowthData(
      week: 23,
      lengthCm: 29.0,
      weightG: 500,
      fruit: 'Mango',
      development: '• Lungs produce surfactant',
    ),
    24: BabyGrowthData(
      week: 24,
      lengthCm: 30.0,
      weightG: 600,
      fruit: 'Corn',
      development: '• Baby can hear loud noises\n• Brain grows rapidly',
    ),
    25: BabyGrowthData(
      week: 25,
      lengthCm: 34.6,
      weightG: 660,
      fruit: 'Rutabaga',
      development: '• Nostrils open\n• Hand reflexes develop',
    ),
    26: BabyGrowthData(
      week: 26,
      lengthCm: 35.6,
      weightG: 760,
      fruit: 'Zucchini',
      development: '• Eyes open\n• Responds to light',
    ),
    27: BabyGrowthData(
      week: 27,
      lengthCm: 36.6,
      weightG: 875,
      fruit: 'Cauliflower',
      development: '• Lung blood vessels mature',
    ),
    28: BabyGrowthData(
      week: 28,
      lengthCm: 37.6,
      weightG: 1000,
      fruit: 'Eggplant',
      development: '• Brain wave patterns mature\n• Baby can dream (REM)',
    ),
    29: BabyGrowthData(
      week: 29,
      lengthCm: 38.6,
      weightG: 1150,
      fruit: 'Butternut squash',
      development: '• Bones harden\n• Baby moves frequently',
    ),
    30: BabyGrowthData(
      week: 30,
      lengthCm: 39.9,
      weightG: 1310,
      fruit: 'Coconut',
      development: '• Baby can grasp\n• More fat under skin',
    ),
    31: BabyGrowthData(
      week: 31,
      lengthCm: 41.1,
      weightG: 1500,
      fruit: 'Cantaloupe',
      development: '• Baby can turn head\n• Lanugo begins to shed',
    ),
    32: BabyGrowthData(
      week: 32,
      lengthCm: 42.4,
      weightG: 1700,
      fruit: 'Squash',
      development: '• Toenails visible\n• Sleep cycles established',
    ),
    33: BabyGrowthData(
      week: 33,
      lengthCm: 43.7,
      weightG: 1900,
      fruit: 'Pineapple',
      development: '• Pupils react to light',
    ),
    34: BabyGrowthData(
      week: 34,
      lengthCm: 45.0,
      weightG: 2100,
      fruit: 'Cantaloupe',
      development: '• Central nervous system matures',
    ),
    35: BabyGrowthData(
      week: 35,
      lengthCm: 46.2,
      weightG: 2300,
      fruit: 'Honeydew melon',
      development: '• Kidneys fully developed',
    ),
    36: BabyGrowthData(
      week: 36,
      lengthCm: 47.4,
      weightG: 2600,
      fruit: 'Papaya',
      development: '• Lungs mature\n• Baby may drop lower',
    ),
    37: BabyGrowthData(
      week: 37,
      lengthCm: 48.6,
      weightG: 2850,
      fruit: 'Swiss chard',
      development: '• Baby practices breathing',
    ),
    38: BabyGrowthData(
      week: 38,
      lengthCm: 49.8,
      weightG: 3050,
      fruit: 'Leek',
      development: '• Strong grip\n• Head engaged',
    ),
    39: BabyGrowthData(
      week: 39,
      lengthCm: 50.7,
      weightG: 3250,
      fruit: 'Pumpkin',
      development: '• Immune system strengthens',
    ),
    40: BabyGrowthData(
      week: 40,
      lengthCm: 51.2,
      weightG: 3400,
      fruit: 'Watermelon',
      development: '• Full term\n• Ready for birth',
    ),
  };

  static BabyGrowthData? getDataForWeek(int week) {
    if (week < 1 || week > 40) return null;
    if (_baseData.containsKey(week)) return _baseData[week]!;

    int? lowerWeek, higherWeek;
    for (int w = week - 1; w >= 1; w--) {
      if (_baseData.containsKey(w)) {
        lowerWeek = w;
        break;
      }
    }
    for (int w = week + 1; w <= 40; w++) {
      if (_baseData.containsKey(w)) {
        higherWeek = w;
        break;
      }
    }

    if (lowerWeek != null && higherWeek != null) {
      final lower = _baseData[lowerWeek]!;
      final higher = _baseData[higherWeek]!;
      final fraction = (week - lowerWeek) / (higherWeek - lowerWeek);

      final length = lower.lengthCm + fraction * (higher.lengthCm - lower.lengthCm);
      final weight = lower.weightG + fraction * (higher.weightG - lower.weightG);
      final fruit = fraction < 0.5 ? lower.fruit : higher.fruit;
      final development = fraction < 0.5 ? lower.development : higher.development;

      return BabyGrowthData(
        week: week,
        lengthCm: length,
        weightG: weight,
        fruit: fruit,
        development: development,
      );
    }

    if (lowerWeek != null) return _baseData[lowerWeek]!;
    if (higherWeek != null) return _baseData[higherWeek]!;
    return null;
  }

  static int weekFromLMP(DateTime lmp) {
    final today = DateTime.now();
    final diff = today.difference(lmp).inDays;
    if (diff < 0) return 0;
    return (diff / 7).floor() + 1;
  }

  static String getTrimester(int week) {
    if (week <= 12) return 'First Trimester';
    if (week <= 27) return 'Second Trimester';
    return 'Third Trimester';
  }
}

// ----------------------------------------------------------------------------
// Main Screen – updated with premium design
// ----------------------------------------------------------------------------
class BabyGrowthScreen extends StatefulWidget {
  const BabyGrowthScreen({super.key});

  @override
  State<BabyGrowthScreen> createState() => _BabyGrowthScreenState();
}

class _BabyGrowthScreenState extends State<BabyGrowthScreen> {
  String _inputMode = 'week';
  final TextEditingController _weekController = TextEditingController();
  DateTime? _lmpDate;
  final TextEditingController _lmpController = TextEditingController();
  int? _week;
  BabyGrowthData? _data;
  String? _trimester;

  @override
  void initState() {
    super.initState();
    _weekController.text = '20';
    _week = 20;
    _updateData();
  }

  void _updateData() {
    if (_week == null) {
      setState(() {
        _data = null;
        _trimester = null;
      });
      return;
    }
    _data = BabyGrowthService.getDataForWeek(_week!);
    _trimester = BabyGrowthService.getTrimester(_week!);
    setState(() {});
  }

  void _calculate() {
    if (_inputMode == 'week') {
      final text = _weekController.text;
      if (text.isEmpty) {
        _showError('Please enter a pregnancy week.');
        return;
      }
      final week = int.tryParse(text);
      if (week == null || week < 1 || week > 40) {
        _showError('Please enter a valid week between 1 and 40.');
        return;
      }
      setState(() => _week = week);
      _updateData();
    } else {
      if (_lmpDate == null) {
        _showError('Please select your last menstrual period date.');
        return;
      }
      if (_lmpDate!.isAfter(DateTime.now())) {
        _showError('LMP cannot be in the future.');
        return;
      }
      final week = BabyGrowthService.weekFromLMP(_lmpDate!);
      if (week < 1 || week > 40) {
        _showError('Pregnancy week out of range (1–40). Please check your LMP.');
        return;
      }
      setState(() {
        _week = week;
        _weekController.text = week.toString();
      });
      _updateData();
    }
  }

  Future<void> _selectLmpDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _lmpDate ?? DateTime.now().subtract(const Duration(days: 140)),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _lmpDate = picked;
        _lmpController.text = DateFormat('MMM d, yyyy').format(picked);
      });
    }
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
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: 24),
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildFeaterHeader(isMobile, context), // Reusable header
                const SizedBox(height: 24),
            
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: _buildFormCard(isMobile)),
                      const SizedBox(width: 24),
                      Expanded(flex: 2, child: _buildResultsCard(isMobile)),
                    ],
                  )
                else
                  Column(
                    children: [
                      _buildFormCard(isMobile),
                      const SizedBox(height: 24),
                      _buildResultsCard(isMobile),
                    ],
                  ),
            
                const SizedBox(height: 40),
                if (_week != null) _buildProgressCard(isMobile),
                const SizedBox(height: 40),
                if (_data != null) _buildDevelopmentCard(isMobile),
                const SizedBox(height: 40),
                buildFeaterFooter(context), // Reusable footer
              ],
            ),
          ),
        ),
      ),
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
                '📋 Enter details',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 20 : 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),

              Wrap(
                spacing: 16,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Radio<String>(
                        value: 'week',
                        groupValue: _inputMode,
                        onChanged: (val) => setState(() => _inputMode = val!),
                        activeColor: AppColors.primary,
                      ),
                      const Text('📅 Week'),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Radio<String>(
                        value: 'lmp',
                        groupValue: _inputMode,
                        onChanged: (val) => setState(() => _inputMode = val!),
                        activeColor: AppColors.primary,
                      ),
                      const Text('📆 Last Period'),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              if (_inputMode == 'week')
                TextFormField(
                  controller: _weekController,
                  decoration: InputDecoration(
                    labelText: 'Pregnancy Week (1–40)',
                    prefixIcon: const Icon(Icons.calendar_today, color: AppColors.primary),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: GoogleFonts.poppins(color: AppColors.textPrimary),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Last Menstrual Period:', style: TextStyle(fontWeight: FontWeight.w600)),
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
                              _lmpController.text.isEmpty ? 'Select date' : _lmpController.text,
                              style: GoogleFonts.poppins(
                                color: _lmpController.text.isEmpty ? AppColors.textSecondary : AppColors.textPrimary,
                              ),
                            ),
                            const Icon(Icons.calendar_today, color: AppColors.primary, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

              const SizedBox(height: 28),

              Center(
                child: ElevatedButton(
                  onPressed: _calculate,
                  child: const Text('👶 Check Baby Growth'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsCard(bool isMobile) {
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
                '📏 Baby size',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 20 : 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),

              if (_data != null) ...[
                Text(
                  _week! <= 14 ? '(CRL length)' : '(Total length)',
                  style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                _resultRow('📏 Length', '${_data!.lengthCm.toStringAsFixed(1)} cm'),
                _resultRow('⚖️ Weight', '${_data!.weightG} g'),
                _resultRow('🍎 Fruit', _data!.fruit),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lightPeach,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Text('💡', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Your baby is about the size of a ${_data!.fruit}.',
                          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (_week == null) ...[
                Center(
                  child: Text(
                    'Enter a week to see results.',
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

  Widget _resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(width: 12),
          Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildProgressCard(bool isMobile) {
    final double progress = (_week! / 40).clamp(0.0, 1.0);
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
                '📊 Pregnancy progress',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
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
                  Text('Week $_week', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  Text('Week 40', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightPeach,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Text('🤰', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Current Trimester: $_trimester',
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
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

  Widget _buildDevelopmentCard(bool isMobile) {
    final developmentLines = _data!.development.split('\n');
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
                '🧬 Baby development',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Week $_week',
                style: GoogleFonts.poppins(
                  fontSize: isMobile ? 16 : 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              AnimationLimiter(
                child: Column(
                  children: developmentLines.asMap().entries.map((entry) {
                    int index = entry.key;
                    String line = entry.value;
                    return AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 500),
                      child: SlideAnimation(
                        verticalOffset: 30.0,
                        child: FadeInAnimation(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              line,
                              style: GoogleFonts.poppins(fontSize: isMobile ? 13 : 14, height: 1.6, color: AppColors.textSecondary),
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
}