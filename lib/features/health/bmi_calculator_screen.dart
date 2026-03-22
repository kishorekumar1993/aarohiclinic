import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and reusable widgets
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader & buildFeaterFooter


enum UnitSystem { metric, imperial }

class HistoryEntry {
  final DateTime timestamp;
  final double heightCm;
  final double weightKg;
  final double waistCm;
  final int age;
  final String gender;
  final double bmi;
  final String category;

  HistoryEntry({
    required this.timestamp,
    required this.heightCm,
    required this.weightKg,
    required this.waistCm,
    required this.age,
    required this.gender,
    required this.bmi,
    required this.category,
  });
}

class HealthCalculatorPage extends StatefulWidget {
  const HealthCalculatorPage({super.key});

  @override
  State<HealthCalculatorPage> createState() => _HealthCalculatorPageState();
}

class _HealthCalculatorPageState extends State<HealthCalculatorPage>
    with SingleTickerProviderStateMixin {
  // Inputs (metric)
  double _heightCm = 170;
  double _weightKg = 70;
  double _waistCm = 0;
  int _age = 30;
  String _gender = 'Male';

  // Results
  double _bmi = 0;
  String _status = "";
  Color _statusColor = Colors.grey;
  double _bmr = 0;
  double _healthyMin = 0;
  double _healthyMax = 0;
  String _advice = "";
  double _bodyFat = 0;
  double _whtr = 0;
  double _waterIntake = 0;

  // Controllers
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _waistController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();

  UnitSystem _unitSystem = UnitSystem.metric;
  final List<HistoryEntry> _history = [];
  static const int _maxHistory = 10;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _updateControllersFromValues();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  void _updateControllersFromValues() {
    if (_unitSystem == UnitSystem.metric) {
      _heightController.text = _heightCm.toStringAsFixed(0);
      _weightController.text = _weightKg.toStringAsFixed(1);
      _waistController.text = _waistCm > 0 ? _waistCm.toStringAsFixed(1) : '';
    } else {
      double inches = _heightCm / 2.54;
      _heightController.text = inches.toStringAsFixed(0);
      double pounds = _weightKg * 2.20462;
      _weightController.text = pounds.toStringAsFixed(1);
      double waistInches = _waistCm / 2.54;
      _waistController.text = _waistCm > 0 ? waistInches.toStringAsFixed(1) : '';
    }
    _ageController.text = _age.toString();
  }

  void _updateFromImperial() {
    double? inches = double.tryParse(_heightController.text);
    double? pounds = double.tryParse(_weightController.text);
    double? waistInches = double.tryParse(_waistController.text);

    if (inches != null && inches > 0) _heightCm = inches * 2.54;
    if (pounds != null && pounds > 0) _weightKg = pounds / 2.20462;
    if (waistInches != null && waistInches > 0) {
      _waistCm = waistInches * 2.54;
    } else {
      _waistCm = 0;
    }
  }

  void _toggleUnit() {
    setState(() {
      if (_unitSystem == UnitSystem.metric) {
        _unitSystem = UnitSystem.imperial;
      } else {
        _updateFromImperial();
        _unitSystem = UnitSystem.metric;
      }
      _updateControllersFromValues();
    });
  }

  void calculateAll() {
    if (_heightCm <= 0 || _weightKg <= 0 || _age <= 0) {
      _showError("Height, weight, and age must be greater than zero.");
      return;
    }

    double heightM = _heightCm / 100;
    _bmi = _weightKg / (heightM * heightM);

    if (_bmi < 18.5) {
      _status = "Underweight";
      _statusColor = Colors.blue;
      _advice = "You may need to gain some weight. Consider a nutrient-rich diet.";
    } else if (_bmi < 25) {
      _status = "Normal weight";
      _statusColor = Colors.green;
      _advice = "Great! Maintain a balanced diet and regular exercise.";
    } else if (_bmi < 30) {
      _status = "Overweight";
      _statusColor = Colors.orange;
      _advice = "Consider a healthier diet and more physical activity.";
    } else {
      _status = "Obese";
      _statusColor = Colors.red;
      _advice = "It's recommended to consult a healthcare provider.";
    }

    _healthyMin = 18.5 * heightM * heightM;
    _healthyMax = 24.9 * heightM * heightM;

    if (_gender == 'Male') {
      _bmr = 10 * _weightKg + 6.25 * _heightCm - 5 * _age + 5;
    } else if (_gender == 'Female') {
      _bmr = 10 * _weightKg + 6.25 * _heightCm - 5 * _age - 161;
    } else {
      _bmr = 10 * _weightKg + 6.25 * _heightCm - 5 * _age - 78;
    }

    double genderFactor;
    if (_gender == 'Male') {
      genderFactor = 1.0;
    } else if (_gender == 'Female') {
      genderFactor = 0.0;
    } else {
      genderFactor = 0.5;
    }
    _bodyFat = (1.20 * _bmi) + (0.23 * _age) - (10.8 * genderFactor) - 5.4;
    if (_bodyFat < 5) _bodyFat = 5;

    if (_waistCm > 0) {
      _whtr = _waistCm / _heightCm;
    } else {
      _whtr = 0;
    }

    _waterIntake = _weightKg * 0.033;

    _addToHistory();
    setState(() {});
    _animationController.forward(from: 0);
  }

  void _addToHistory() {
    final entry = HistoryEntry(
      timestamp: DateTime.now(),
      heightCm: _heightCm,
      weightKg: _weightKg,
      waistCm: _waistCm,
      age: _age,
      gender: _gender,
      bmi: _bmi,
      category: _status,
    );
    setState(() {
      _history.insert(0, entry);
      if (_history.length > _maxHistory) _history.removeLast();
    });
  }

  void _loadFromHistory(HistoryEntry entry) {
    setState(() {
      _heightCm = entry.heightCm;
      _weightKg = entry.weightKg;
      _waistCm = entry.waistCm;
      _age = entry.age;
      _gender = entry.gender;
      _unitSystem = UnitSystem.metric;
      _updateControllersFromValues();
      calculateAll();
    });
  }

  void _showHistory() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        height: 400,
        child: Column(
          children: [
            Text(
              'History',
              style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _history.isEmpty
                  ? Center(child: Text('No history yet', style: GoogleFonts.poppins(color: AppColors.textSecondary)))
                  : ListView.builder(
                      itemCount: _history.length,
                      itemBuilder: (ctx, i) {
                        final e = _history[i];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _getStatusColor(e.category),
                            child: Text(e.bmi.toStringAsFixed(1),
                                style: const TextStyle(color: Colors.white, fontSize: 12)),
                          ),
                          title: Text(
                            DateFormat('yyyy-MM-dd – HH:mm').format(e.timestamp),
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                          ),
                          subtitle: Text(
                            '${e.category} (BMI ${e.bmi.toStringAsFixed(1)})',
                            style: GoogleFonts.poppins(color: AppColors.textSecondary),
                          ),
                          onTap: () {
                            Navigator.pop(ctx);
                            _loadFromHistory(e);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String category) {
    switch (category) {
      case 'Underweight':
        return Colors.blue;
      case 'Normal weight':
        return Colors.green;
      case 'Overweight':
        return Colors.orange;
      case 'Obese':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void resetFields() {
    setState(() {
      _heightCm = 170;
      _weightKg = 70;
      _waistCm = 0;
      _age = 30;
      _gender = 'Male';
      _bmi = 0;
      _status = "";
      _statusColor = Colors.grey;
      _bmr = 0;
      _advice = "";
      _bodyFat = 0;
      _whtr = 0;
      _waterIntake = 0;
      _unitSystem = UnitSystem.metric;
      _updateControllersFromValues();
    });
    _animationController.reset();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _waistController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    final bool isDesktop = screenWidth > 900;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView( // Ensures scrolling on all devices
          child: Center(
            child: Column(
              children: [
                      buildFeaterHeader(isMobile, context),
                Padding(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      _buildPageHeader(isMobile),
                      const SizedBox(height: 24),
                  
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 5, child: _buildInputCard(isMobile)),
                            const SizedBox(width: 24),
                            Expanded(flex: 6, child: _buildResultsCard()),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _buildInputCard(isMobile),
                            const SizedBox(height: 24),
                            if (_bmi > 0) _buildResultsCard(),
                          ],
                        ),
                  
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
          'Health Calculator',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 28 : 36,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Calculate BMI, BMR, body fat, healthy weight range, and daily water intake.',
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
          padding: EdgeInsets.all(isMobile ? 20 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '📋 Your details',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isMobile ? 20 : 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.history, color: AppColors.primary),
                        onPressed: _showHistory,
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh, color: AppColors.primary),
                        onPressed: resetFields,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildUnitToggle(),
              const SizedBox(height: 20),
              _buildGenderSelector(),
              const SizedBox(height: 20),
              _buildSliderField(
                label: "Age",
                value: _age.toDouble(),
                min: 15,
                max: 100,
                unit: "years",
                icon: Icons.cake,
                controller: _ageController,
                onChanged: (val) => setState(() {
                  _age = val.round();
                  _ageController.text = _age.toString();
                }),
                onTextChanged: (val) {
                  final a = int.tryParse(val);
                  if (a != null && a > 0) setState(() => _age = a);
                },
              ),
              const SizedBox(height: 20),
              _buildSliderField(
                label: "Height",
                value: _unitSystem == UnitSystem.metric ? _heightCm : _heightCm / 2.54,
                min: _unitSystem == UnitSystem.metric ? 100 : 39,
                max: _unitSystem == UnitSystem.metric ? 250 : 98,
                unit: _unitSystem == UnitSystem.metric ? "cm" : "in",
                icon: Icons.height,
                controller: _heightController,
                onChanged: (val) {
                  if (_unitSystem == UnitSystem.metric) {
                    setState(() {
                      _heightCm = val;
                      _heightController.text = _heightCm.toStringAsFixed(0);
                    });
                  } else {
                    setState(() {
                      double inches = val;
                      _heightCm = inches * 2.54;
                      _heightController.text = inches.toStringAsFixed(0);
                    });
                  }
                },
                onTextChanged: (val) {
                  if (_unitSystem == UnitSystem.metric) {
                    final h = double.tryParse(val);
                    if (h != null && h > 0) setState(() => _heightCm = h);
                  } else {
                    final h = double.tryParse(val);
                    if (h != null && h > 0) setState(() {
                      _heightCm = h * 2.54;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              _buildSliderField(
                label: "Weight",
                value: _unitSystem == UnitSystem.metric ? _weightKg : _weightKg * 2.20462,
                min: _unitSystem == UnitSystem.metric ? 30 : 66,
                max: _unitSystem == UnitSystem.metric ? 200 : 440,
                unit: _unitSystem == UnitSystem.metric ? "kg" : "lb",
                icon: Icons.fitness_center,
                controller: _weightController,
                onChanged: (val) {
                  if (_unitSystem == UnitSystem.metric) {
                    setState(() {
                      _weightKg = val;
                      _weightController.text = _weightKg.toStringAsFixed(1);
                    });
                  } else {
                    setState(() {
                      double pounds = val;
                      _weightKg = pounds / 2.20462;
                      _weightController.text = pounds.toStringAsFixed(1);
                    });
                  }
                },
                onTextChanged: (val) {
                  if (_unitSystem == UnitSystem.metric) {
                    final w = double.tryParse(val);
                    if (w != null && w > 0) setState(() => _weightKg = w);
                  } else {
                    final w = double.tryParse(val);
                    if (w != null && w > 0) setState(() {
                      _weightKg = w / 2.20462;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              _buildSliderField(
                label: "Waist (optional)",
                value: _waistCm > 0
                    ? (_unitSystem == UnitSystem.metric ? _waistCm : _waistCm / 2.54)
                    : (_unitSystem == UnitSystem.metric ? 70 : 27),
                min: _unitSystem == UnitSystem.metric ? 50 : 20,
                max: _unitSystem == UnitSystem.metric ? 150 : 59,
                unit: _unitSystem == UnitSystem.metric ? "cm" : "in",
                icon: Icons.straighten,
                controller: _waistController,
                onChanged: (val) {
                  if (_unitSystem == UnitSystem.metric) {
                    setState(() {
                      _waistCm = val;
                      _waistController.text = _waistCm > 0 ? _waistCm.toStringAsFixed(1) : '';
                    });
                  } else {
                    setState(() {
                      double inches = val;
                      _waistCm = inches * 2.54;
                      _waistController.text = inches.toStringAsFixed(1);
                    });
                  }
                },
                onTextChanged: (val) {
                  if (val.isEmpty) {
                    setState(() => _waistCm = 0);
                    return;
                  }
                  if (_unitSystem == UnitSystem.metric) {
                    final w = double.tryParse(val);
                    if (w != null && w > 0) setState(() => _waistCm = w);
                  } else {
                    final w = double.tryParse(val);
                    if (w != null && w > 0) setState(() {
                      _waistCm = w * 2.54;
                    });
                  }
                },
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: calculateAll,
                  child: const Text('Calculate'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnitToggle() {
    return Center(
      child: SegmentedButton<UnitSystem>(
        segments: const [
          ButtonSegment(value: UnitSystem.metric, label: Text('Metric'), icon: Icon(Icons.straighten)),
          ButtonSegment(value: UnitSystem.imperial, label: Text('Imperial'), icon: Icon(Icons.height)),
        ],
        selected: {_unitSystem},
        onSelectionChanged: (Set<UnitSystem> newSelection) {
          final newUnit = newSelection.first;
          if (newUnit != _unitSystem) {
            _toggleUnit();
          }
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
    );
  }

  Widget _buildGenderSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.lightPeach.withOpacity(0.5),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildGenderChip('Male', Icons.male),
          const SizedBox(width: 8),
          _buildGenderChip('Female', Icons.female),
          const SizedBox(width: 8),
          _buildGenderChip('Other', Icons.transgender),
        ],
      ),
    );
  }

  Widget _buildGenderChip(String label, IconData icon) {
    final isSelected = _gender == label;
    return ChoiceChip(
      label: Row(
        children: [
          Icon(icon, size: 18, color: isSelected ? Colors.white : AppColors.primary),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _gender = label);
      },
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primary,
      labelStyle: GoogleFonts.poppins(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    );
  }

  Widget _buildSliderField({
    required String label,
    required double value,
    required double min,
    required double max,
    required String unit,
    required IconData icon,
    required TextEditingController controller,
    required Function(double) onChanged,
    required Function(String) onTextChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(label, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
            const Spacer(),
            Container(
              width: 100,
              decoration: BoxDecoration(
                color: AppColors.lightPeach.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.end,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  suffixText: unit,
                  suffixStyle: GoogleFonts.poppins(color: AppColors.primary, fontSize: 12),
                ),
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                onChanged: onTextChanged,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: (max - min).round(),
          label: '${value.toStringAsFixed(1)} $unit',
          onChanged: onChanged,
          activeColor: AppColors.primary,
        ),
      ],
    );
  }

  Widget _buildResultsCard() {
    final tiles = [
      _buildInfoTile(
        icon: Icons.local_fire_department,
        label: "BMR",
        value: "${_bmr.toStringAsFixed(0)} kcal",
        color: Colors.orange,
      ),
      _buildInfoTile(
        icon: Icons.favorite,
        label: "Healthy Weight",
        value: "${_healthyMin.toStringAsFixed(1)} - ${_healthyMax.toStringAsFixed(1)} kg",
        color: Colors.green,
      ),
      if (_waistCm > 0)
        _buildInfoTile(
          icon: Icons.straighten,
          label: "Waist/Height",
          value: _whtr.toStringAsFixed(2),
          color: Colors.purple,
        ),
      _buildInfoTile(
        icon: Icons.percent,
        label: "Body Fat",
        value: "${_bodyFat.toStringAsFixed(1)}%",
        color: AppColors.primary,
      ),
      _buildInfoTile(
        icon: Icons.water_drop,
        label: "Water",
        value: "${_waterIntake.toStringAsFixed(1)} L",
        color: Colors.blue,
      ),
    ];

    return FadeTransition(
      opacity: _fadeAnimation,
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
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Your BMI",
                          style: GoogleFonts.poppins(fontSize: 16, color: AppColors.textSecondary),
                        ),
                        Text(
                          _bmi.toStringAsFixed(1),
                          style: GoogleFonts.poppins(
                            fontSize: 56,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      width: 100,
                      height: 100,
                      child: CustomPaint(
                        painter: BMIGaugePainter(bmi: _bmi, color: _statusColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _statusColor, width: 2),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _status,
                        style: GoogleFonts.poppins(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: _statusColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _advice,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(fontSize: 16, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AnimationLimiter(
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: tiles.asMap().entries.map((entry) {
                      int index = entry.key;
                      Widget tile = entry.value;
                      return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: const Duration(milliseconds: 500),
                        child: ScaleAnimation(
                          child: tile,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile({required IconData icon, required String label, required String value, required Color color}) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 5),
          Text(
            label,
            style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}

class BMIGaugePainter extends CustomPainter {
  final double bmi;
  final Color color;

  BMIGaugePainter({required this.bmi, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.8);
    final radius = size.width * 0.4;
    const startAngle = -math.pi;
    const sweepAngle = math.pi;

    final bgPaint = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      bgPaint,
    );

    const minBMI = 15.0;
    const maxBMI = 40.0;
    final clampedBMI = bmi.clamp(minBMI, maxBMI);
    final progress = (clampedBMI - minBMI) / (maxBMI - minBMI);
    final fillSweep = sweepAngle * progress;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      fillSweep,
      false,
      fillPaint,
    );

    final indicatorAngle = startAngle + fillSweep;
    final indicatorX = center.dx + radius * math.cos(indicatorAngle);
    final indicatorY = center.dy + radius * math.sin(indicatorAngle);
    canvas.drawCircle(Offset(indicatorX, indicatorY), 8, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(indicatorX, indicatorY), 6, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant BMIGaugePainter oldDelegate) {
    return oldDelegate.bmi != bmi || oldDelegate.color != color;
  }
}