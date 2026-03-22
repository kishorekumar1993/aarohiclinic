import 'package:aarohi/core/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'dart:async';

import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader and buildFeaterFooter

// Tool item model with improved emoji and description
class ToolItem {
  final String name;
  final String emoji;
  final String description;
  final String route;
  final String category;

  const ToolItem({
    required this.name,
    required this.emoji,
    required this.description,
    required this.route,
    required this.category,
  });
}


const List<ToolItem> allTools = [

  // ---------------- PERIOD & OVULATION ----------------
  ToolItem(
    name: 'Period Calculator',
    emoji: '📆',
    description: 'Calculate and predict your next menstrual cycle.',
    route: Routes.period,
    category: 'Period & Ovulation',
  ),
  ToolItem(
    name: 'Fertile Window',
    emoji: '🌸',
    description: 'Identify your most fertile days for conception.',
    route: Routes.fertilityWindow,
    category: 'Period & Ovulation',
  ),
  ToolItem(
    name: 'Ovulation Calculator',
    emoji: '🥚',
    description: 'Estimate ovulation day based on your cycle.',
    route: Routes.ovaulationTracker,
    category: 'Period & Ovulation',
  ),
  ToolItem(
    name: 'Implantation Calculator',
    emoji: '🌱',
    description: 'Predict possible implantation timing.',
    route: Routes.implantation,
    category: 'Period & Ovulation',
  ),
  ToolItem(
    name: 'Cycle Length Calculator',
    emoji: '📊',
    description: 'Measure and track menstrual cycle length.',
    route: Routes.implantation,
    category: 'Period & Ovulation',
  ),
  ToolItem(
    name: 'PMS Symptom Tracker',
    emoji: '🌙',
    description: 'Track PMS symptoms across cycles.',
    route: Routes.implantation,
    category: 'Period & Ovulation',
  ),

  // ---------------- PREGNANCY ----------------
  ToolItem(
    name: 'Pregnancy Conception',
    emoji: '👶',
    description: 'Estimate likely conception date.',
    route: Routes.pregnancyConception,
    category: 'Pregnancy',
  ),
  ToolItem(
    name: 'Due Date Calculator',
    emoji: '🗓️',
    description: 'Calculate expected baby due date.',
    route: Routes.pregnancyFlow,
    category: 'Pregnancy',
  ),
  ToolItem(
    name: 'Pregnancy Week Calculator',
    emoji: '📅',
    description: 'Find your current pregnancy week.',
    route: Routes.pregnancyFlow,
    category: 'Pregnancy',
  ),
  ToolItem(
    name: 'Pregnancy Weight Gain',
    emoji: '⚖️',
    description: 'Track recommended pregnancy weight gain.',
    route: Routes.pregnancyWeight,
    category: 'Pregnancy',
  ),
  ToolItem(
    name: 'Baby Growth Tracker',
    emoji: '📏',
    description: 'Monitor baby development week by week.',
    route: Routes.babyGrowth,
    category: 'Pregnancy',
  ),
  ToolItem(
    name: 'Pregnancy Symptom Checker',
    emoji: '🌡️',
    description: 'Check common pregnancy symptoms.',
    route: Routes.pregnancySymptoms,
    category: 'Pregnancy',
  ),
  ToolItem(
    name: 'Pregnancy Timeline',
    emoji: '📆',
    description: 'View pregnancy milestones by week.',
    route: Routes.pregnancyFlow,
    category: 'Pregnancy',
  ),
  ToolItem(
    name: 'Trimester Calculator',
    emoji: '🤰',
    description: 'Determine your current trimester.',
    route: Routes.pregnancyFlow,
    category: 'Pregnancy',
  ),

  // ---------------- FERTILITY & IVF ----------------
  ToolItem(
    name: 'Fertility Tracker',
    emoji: '📈',
    description: 'Track ovulation signs and fertility indicators.',
    route: Routes.fertilityTracker,
    category: 'Fertility & IVF',
  ),
  ToolItem(
    name: 'Fertility Assessment',
    emoji: '✅',
    description: 'Evaluate fertility health with questionnaire.',
    route: Routes.fertilityAssessment,
    category: 'Fertility & IVF',
  ),
  ToolItem(
    name: 'IVF Success Prediction',
    emoji: '🔬',
    description: 'Estimate IVF success probability.',
    route: Routes.ivfPrediction,
    category: 'Fertility & IVF',
  ),
  ToolItem(
    name: 'Egg Reserve Estimator',
    emoji: '🥚',
    description: 'Estimate ovarian reserve factors.',
    route: Routes.pregnancyFlow,
    category: 'Fertility & IVF',
  ),
  ToolItem(
    name: 'Conception Probability',
    emoji: '📊',
    description: 'Calculate chance of pregnancy this cycle.',
    route: Routes.pregnancyConception,
    category: 'Fertility & IVF',
  ),
  ToolItem(
    name: 'Baby Gender Predictor',
    emoji: '👶',
    description: 'Fun gender prediction using traditional methods.',
    route: Routes.genderPrediction,
    category: 'Fertility & IVF',
  ),

  // ---------------- HEALTH & LIFESTYLE ----------------
  ToolItem(
    name: 'BMI Calculator',
    emoji: '⚖️',
    description: 'Calculate Body Mass Index.',
    route: Routes.bmi,
    category: 'Health & Lifestyle',
  ),
  ToolItem(
    name: 'Water Intake Calculator',
    emoji: '💧',
    description: 'Estimate daily hydration needs.',
    route: Routes.water,
    category: 'Health & Lifestyle',
  ),
  ToolItem(
    name: 'Calorie Needs Calculator',
    emoji: '🔥',
    description: 'Calculate daily calorie requirements.',
    route: Routes.babyGrowth,
    category: 'Health & Lifestyle',
  ),
  ToolItem(
    name: 'Vaccination Reminder',
    emoji: '💉',
    description: 'Track pregnancy and baby vaccines.',
    route: Routes.vaccination,
    category: 'Health & Lifestyle',
  ),
  ToolItem(
    name: 'Diet Planner',
    emoji: '🥗',
    description: 'Plan healthy pregnancy meals.',
    route: Routes.dietPlan,
    category: 'Health & Lifestyle',
  ),
  ToolItem(
    name: 'Sleep Tracker',
    emoji: '😴',
    description: 'Monitor sleep quality and duration.',
    route: Routes.babySleep,
    category: 'Health & Lifestyle',
  ),

  // ---------------- BABY & CHILD ----------------
  ToolItem(
    name: 'Baby Kick Counter',
    emoji: '👣',
    description: 'Record and track baby kicks.',
    route: Routes.babyKick,
    category: 'Baby & Child',
  ),
  ToolItem(
    name: 'Baby Sleep Tracker',
    emoji: '😴',
    description: 'Track baby sleep schedule.',
    route: Routes.babySleep,
    category: 'Baby & Child',
  ),
  ToolItem(
    name: 'Newborn Weight Tracker',
    emoji: '⚖️',
    description: 'Track newborn weight growth.',
    route: Routes.newbornWeight,
    category: 'Baby & Child',
  ),
  ToolItem(
    name: 'Baby Feeding Tracker',
    emoji: '🍼',
    description: 'Log baby feeding times.',
    route: Routes.breastfeeding,
    category: 'Baby & Child',
  ),
  ToolItem(
    name: 'Teething Age Calculator',
    emoji: '🦷',
    description: 'Estimate baby teething age.',
    route: Routes.babyteething,
    category: 'Baby & Child',
  ),
  ToolItem(
    name: 'Baby Milestone Tracker',
    emoji: '⭐',
    description: 'Track baby development milestones.',
    route: Routes.breastfeeding,
    category: 'Baby & Child',
  ),

  // ---------------- POSTPARTUM ----------------
  ToolItem(
    name: 'Breastfeeding Tracker',
    emoji: '🤱',
    description: 'Track breastfeeding sessions.',
    route: Routes.breastfeeding,
    category: 'Postpartum & Care',
  ),
  ToolItem(
    name: 'Diaper Tracker',
    emoji: '🧷',
    description: 'Track diaper changes.',
    route: Routes.diaperTracker,
    category: 'Postpartum & Care',
  ),
  ToolItem(
    name: 'Postpartum Recovery',
    emoji: '❤️',
    description: 'Monitor postpartum recovery progress.',
    route: Routes.postpartum,
    category: 'Postpartum & Care',
  ),
  ToolItem(
    name: 'Hospital Bag Checklist',
    emoji: '🧳',
    description: 'Checklist for maternity hospital bag.',
    route: Routes.hospitalChecklist,
    category: 'Postpartum & Care',
  ),
  ToolItem(
    name: 'Mood Tracker',
    emoji: '😊',
    description: 'Track emotional wellbeing after birth.',
    route: Routes.breastfeeding,
    category: 'Postpartum & Care',
  ),
  ToolItem(
    name: 'Postpartum Exercise Planner',
    emoji: '🏃‍♀️',
    description: 'Safe exercises after delivery.',
    route: Routes.breastfeeding,
    category: 'Postpartum & Care',
  ),
];

const List<String> categories = [
  'Period & Ovulation',
  'Pregnancy',
  'Fertility & IVF',
  'Health & Lifestyle',
  'Baby & Child',
  'Postpartum & Care',
];

class ToolsMenuScreen extends StatefulWidget {
  const ToolsMenuScreen({super.key});

  @override
  State<ToolsMenuScreen> createState() => _ToolsMenuScreenState();
}

class _ToolsMenuScreenState extends State<ToolsMenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategory;
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        _searchQuery = query;
      });
    });
  }

  List<ToolItem> get filteredTools {
    var tools = allTools;
    if (_searchQuery.isNotEmpty) {
      tools = tools.where((tool) =>
          tool.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          tool.description.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }
    if (_selectedCategory != null) {
      tools = tools.where((tool) => tool.category == _selectedCategory).toList();
    }
    return tools;
  }

  Map<String, List<ToolItem>> get groupedTools {
    final map = <String, List<ToolItem>>{};
    for (var tool in filteredTools) {
      if (!map.containsKey(tool.category)) {
        map[tool.category] = [];
      }
      map[tool.category]!.add(tool);
    }
    final sortedMap = <String, List<ToolItem>>{};
    for (var category in categories) {
      if (map.containsKey(category)) {
        sortedMap[category] = map[category]!;
      }
    }
    return sortedMap;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    // Responsive grid columns
    int crossAxisCount;
    if (screenWidth > 1200) {
      crossAxisCount = 4;
    } else if (screenWidth > 900) {
      crossAxisCount = 3;
    } else if (screenWidth > 600) {
      crossAxisCount = 2;
    } else {
      crossAxisCount = 1;
    }
    final double cardAspectRatio = crossAxisCount == 1 ? 3.2 : 1.8;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.background,
              AppColors.surface.withOpacity(0.5),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildFeaterHeader(isMobile, context),
                  const SizedBox(height: 24),
                  _buildHeroSection(isMobile),
                  const SizedBox(height: 32),
                _buildCategoryChips(),  // _buildCategoryFilter(),
                  const SizedBox(height: 32),
                  ...groupedTools.entries.map((entry) {
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
                      child: _buildCategorySection(
                        category: entry.key,
                        tools: entry.value,
                        crossAxisCount: crossAxisCount,
                        isMobile: isMobile,
                         cardAspectRatio: cardAspectRatio,
                      ),
                    );
                  }).toList(),
                  const SizedBox(height: 40),
                  _buildWhyUseSection(isMobile),
                  const SizedBox(height: 40),
                  buildFeaterFooter(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(bool isMobile) {
    // Use primaryLight if available, otherwise fallback to primary with opacity
    final Color gradientStart = AppColors.primary;
    final Color gradientEnd = AppColors.lightPeach;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [gradientStart, gradientEnd],
                  ).createShader(bounds),
                  child: Text(
                    'Health Tools',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isMobile ? 32 : 48,
                      fontWeight: FontWeight.w700,
                      color: Colors.white, // color is overridden by gradient
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Helpful digital tools designed to support women\'s health, pregnancy tracking, fertility planning, and baby care.',
                  style: GoogleFonts.poppins(
                    fontSize: isMobile ? 14 : 16,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                _buildSearchBar(),
              ],
            ),
          ),
          if (!isMobile) ...[
            const SizedBox(width: 24),
            Expanded(
              flex: 3,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 800),
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.scale(
                      scale: value,
                      child: child,
                    ),
                  );
                },
                child: Image.asset(
                  'assets/images/doctor_hero.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        style: GoogleFonts.poppins(color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Search tools...',
          hintStyle: GoogleFonts.poppins(color: AppColors.textSecondary),
          prefixIcon: const Icon(Icons.search, color: AppColors.primary),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildFilterChip('All', null),
          const SizedBox(width: 8),
          ...categories.map((category) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _buildFilterChip(category, category),
          )),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      children: [
        _buildChip('All', null),
        const SizedBox(width: 8),
        ...categories.map((cat) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: _buildChip(cat, cat),
        )),
        if (_selectedCategory != null)
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: ActionChip(
              label: const Text('Clear'),
              onPressed: () => setState(() => _selectedCategory = null),
              backgroundColor: AppColors.surface,
              labelStyle: GoogleFonts.poppins(color: AppColors.textSecondary),
            ),
          ),
      ],
    ),
  );
}

Widget _buildChip(String label, String? value) {
  final isSelected = (value == null && _selectedCategory == null) ||
                     (value != null && _selectedCategory == value);
  return FilterChip(
    label: Text(label),
    selected: isSelected,
    onSelected: (_) {
      setState(() => _selectedCategory = value);
    },
    backgroundColor: AppColors.surface,
    selectedColor: AppColors.primary,
    checkmarkColor: Colors.white,
    labelStyle: GoogleFonts.poppins(
      color: isSelected ? Colors.white : AppColors.textPrimary,
      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(30),
      side: BorderSide.none,
    ),
    elevation: isSelected ? 4 : 0,
    shadowColor: AppColors.primary.withOpacity(0.4),
  );
}

  Widget _buildFilterChip(String label, String? value) {
    final isSelected = (value == null && _selectedCategory == null) ||
                       (value != null && _selectedCategory == value);
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _selectedCategory = value;
        });
      },
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primary.withOpacity(0.15),
      checkmarkColor: AppColors.primary,
      labelStyle: GoogleFonts.poppins(
        color: isSelected ? AppColors.primary : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
        side: BorderSide(
          color: isSelected ? AppColors.primary : Colors.transparent,
          width: 1,
        ),
      ),
      elevation: 2,
      shadowColor: AppColors.primary.withOpacity(0.2),
    );
  }

  Widget _buildCategorySection({
    required String category,
    required List<ToolItem> tools,
    required int crossAxisCount,
    required bool isMobile,
       required double cardAspectRatio,
  }) {
    if (tools.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            category,
            style: GoogleFonts.playfairDisplay(
              fontSize: isMobile ? 20 : 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
         AnimationLimiter(
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              childAspectRatio: cardAspectRatio,
              crossAxisSpacing: isMobile ? 12 : 20,
              mainAxisSpacing: isMobile ? 12 : 20,
            ),
            itemCount: tools.length,
            itemBuilder: (context, index) {
              return AnimationConfiguration.staggeredGrid(
                position: index,
                duration: const Duration(milliseconds: 500),
                columnCount: crossAxisCount,
                child: ScaleAnimation(
                  child: _buildToolCard(tools[index], isMobile, crossAxisCount),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildToolCard(ToolItem tool, bool isMobile, int crossAxisCount) {
    // Use vertical layout when multiple columns, horizontal for single column
    final bool useVerticalLayout = crossAxisCount > 1;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: ToolCard(
        tool: tool,
        isMobile: isMobile,
        useVerticalLayout: useVerticalLayout,
      ),
    );
  }


  Widget _buildWhyUseSection(bool isMobile) {
    final benefits = [
      'Easy to use – designed for all women',
      'Supports pregnancy planning & tracking',
      'Tracks baby development from conception',
      'Accessible anytime, anywhere',
      'Trusted by thousands of mothers',
    ];

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 32,
        vertical: 32,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.1),
            AppColors.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.2),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Why Use Our Health Tools',
            style: GoogleFonts.playfairDisplay(
              fontSize: isMobile ? 24 : 28,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          ...benefits.map((benefit) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: AppColors.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      benefit,
                      style: GoogleFonts.poppins(
                        fontSize: isMobile ? 14 : 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}

class ToolCard extends StatefulWidget {
  final ToolItem tool;
  final bool isMobile;
  final bool useVerticalLayout;

  const ToolCard({
    super.key,
    required this.tool,
    required this.isMobile,
    required this.useVerticalLayout,
  });

  @override
  State<ToolCard> createState() => _ToolCardState();
}

class _ToolCardState extends State<ToolCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        transform: Matrix4.identity()..scale(_isHovered ? 1.02 : 1.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.surface,
              AppColors.background,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.primary.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  )
                ]
              : null,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.pushNamed(context, widget.tool.route).catchError((error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Route not found: ${widget.tool.route}'),
                  backgroundColor: Colors.red,
                ),
              );
            });
          },
          child: Padding(
            padding: EdgeInsets.all(widget.isMobile ? 12 : 16),
            child: widget.useVerticalLayout
                ? _buildVerticalLayout()
                : _buildHorizontalLayout(),
          ),
        ),
      ),
    );
  }

  Widget _buildHorizontalLayout() {
    return Row(
      children: [
        // Emoji
        Container(
          height: 68,
          width: 58,
          alignment: Alignment.center,
          child: Text(
            widget.tool.emoji,
            style: const TextStyle(fontSize: 46),
          ),
        ),
        const SizedBox(width: 14),
        // Text content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            
            children: [
              Text(
                widget.tool.name,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.tool.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVerticalLayout() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Emoji
        Container(
          height: 68,
          alignment: Alignment.center,
          child: Text(
            widget.tool.emoji,
            style: const TextStyle(fontSize: 46),
          ),
        ),
        const SizedBox(height: 8),
        // Name
        Text(
          widget.tool.name,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        // Description
        Text(
          widget.tool.description,
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}