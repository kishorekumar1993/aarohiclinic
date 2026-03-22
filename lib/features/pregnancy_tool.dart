
import 'package:aarohi/core/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and colors
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader and buildFeaterFooter

// Tool item model with emoji
class ToolItem {
  final String name;
  final String emoji;
  final String route; // should match a key in Routes
  final String category;

  const ToolItem({
    required this.name,
    required this.emoji,
    required this.route,
    required this.category,
  });
}

// Complete list of tools with categories – using emojis and SEO-friendly routes
const List<ToolItem> allTools = [
  // Period & Ovulation
  ToolItem(name: 'Period Calculator', emoji: '📅', route: Routes.period, category: 'Period & Ovulation'),
  ToolItem(name: 'Fertile Window', emoji: '🥚', route: Routes.fertilityWindow, category: 'Period & Ovulation'),
  ToolItem(name: 'Ovulation Calculator', emoji: '🔬', route: Routes.ovaulationTracker, category: 'Period & Ovulation'), // if you have a route
  ToolItem(name: 'Implantation Calculator', emoji: '🧬', route: Routes.implantation, category: 'Period & Ovulation'),

  // Pregnancy
  ToolItem(name: 'Pregnancy Conception', emoji: '🤰', route: Routes.pregnancyConception, category: 'Pregnancy'),
  ToolItem(name: 'Due Date Calculator', emoji: '📆', route: '/due_date', category: 'Pregnancy'), // update if you have constant
  ToolItem(name: 'Pregnancy Weight Gain', emoji: '📈', route: Routes.pregnancyWeight, category: 'Pregnancy'),
  ToolItem(name: 'Baby Growth', emoji: '👶', route: Routes.babyGrowth, category: 'Pregnancy'),
  ToolItem(name: 'Pregnancy Symptom Checker', emoji: '🤒', route: Routes.pregnancySymptoms, category: 'Pregnancy'),
  ToolItem(name: 'Pregnancy Flow', emoji: '🌊', route: Routes.pregnancyFlow, category: 'Pregnancy'),

  // Fertility & IVF
  ToolItem(name: 'Fertility Tracker', emoji: '📊', route: Routes.fertilityTracker, category: 'Fertility & IVF'),
  ToolItem(name: 'Fertility Assessment', emoji: '📝', route: Routes.fertilityAssessment, category: 'Fertility & IVF'),
  ToolItem(name: 'IVF Success Prediction', emoji: '🧪', route: Routes.ivfPrediction, category: 'Fertility & IVF'),
  ToolItem(name: 'Baby Gender Predictor', emoji: '👶', route: Routes.genderPrediction, category: 'Fertility & IVF'),

  // Health & Lifestyle
  ToolItem(name: 'BMI Calculator', emoji: '⚖️', route: Routes.bmi, category: 'Health & Lifestyle'),
  ToolItem(name: 'Water Intake', emoji: '💧', route: Routes.water, category: 'Health & Lifestyle'),
  ToolItem(name: 'Vaccination Reminder', emoji: '💉', route: Routes.vaccination, category: 'Health & Lifestyle'),
  ToolItem(name: 'Diet Planner', emoji: '🥗', route: Routes.dietPlan, category: 'Health & Lifestyle'),

  // Baby & Child
  ToolItem(name: 'Baby Kick Counter', emoji: '👣', route: Routes.babyKick, category: 'Baby & Child'),
  ToolItem(name: 'Baby Sleep Tracker', emoji: '😴', route: Routes.babySleep, category: 'Baby & Child'),
  ToolItem(name: 'Newborn Weight Tracker', emoji: '⚖️', route: Routes.newbornWeight, category: 'Baby & Child'),
  ToolItem(name: 'Teething Age Calculator', emoji: '🦷', route: '/teething', category: 'Baby & Child'),

  // Postpartum & Care
  ToolItem(name: 'Breastfeeding Tracker', emoji: '🤱', route: Routes.breastfeeding, category: 'Postpartum & Care'),
  ToolItem(name: 'Diaper Tracker', emoji: '🧷', route: Routes.diaperTracker, category: 'Postpartum & Care'),
  ToolItem(name: 'Postpartum Recovery Tracker', emoji: '🤱', route: Routes.postpartum, category: 'Postpartum & Care'),
  ToolItem(name: 'Hospital Bag Checklist', emoji: '🧳', route: Routes.hospitalChecklist, category: 'Postpartum & Care'),
];

class ToolsMenuScreen extends StatefulWidget {
  const ToolsMenuScreen({super.key});

  @override
  State<ToolsMenuScreen> createState() => _ToolsMenuScreenState();
}

class _ToolsMenuScreenState extends State<ToolsMenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  List<String> get categories => allTools.map((t) => t.category).toSet().toList();

  List<ToolItem> get filteredTools {
    if (_searchQuery.isEmpty) return allTools;
    return allTools.where((tool) =>
      tool.name.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }

  Map<String, List<ToolItem>> get groupedTools {
    final map = <String, List<ToolItem>>{};
    for (var tool in filteredTools) {
      if (!map.containsKey(tool.category)) {
        map[tool.category] = [];
      }
      map[tool.category]!.add(tool);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    final int crossAxisCount = screenWidth > 1200 ? 4 : (screenWidth > 800 ? 3 : 2);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          // padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: 10),
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildFeaterHeader(isMobile, context),
                const SizedBox(height: 24),
                Padding(
   padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: 10),
                         child: _buildSearchBar(),
                ),
                const SizedBox(height: 32),
                ...groupedTools.entries.map((entry) {
                  return Padding(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: 10),
                    child: _buildCategorySection(
                      category: entry.key,
                      tools: entry.value,
                      crossAxisCount: crossAxisCount,
                      isMobile: isMobile,
                    ),
                  );
                }).toList(),
                const SizedBox(height: 40),
                buildFeaterFooter(context),
              ],
            ),
          ),
        ),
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
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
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
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildCategorySection({
    required String category,
    required List<ToolItem> tools,
    required int crossAxisCount,
    required bool isMobile,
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
              childAspectRatio: isMobile ? 1.5 : 2.0,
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
                  child: _buildToolCard(tools[index], isMobile),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildToolCard(ToolItem tool, bool isMobile) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Card(
        elevation: 4,
        shadowColor: AppColors.primary.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: InkWell(
          onTap: () {
            // Navigate to the tool's screen using the route from the ToolItem
            Navigator.pushNamed(context, tool.route).catchError((error) {
              // Handle navigation errors (e.g., route not found)
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Route not found: ${tool.route}'),
                  backgroundColor: Colors.red,
                ),
              );
            });
          },
          borderRadius: BorderRadius.circular(24),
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
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(tool.emoji, style: TextStyle(fontSize: isMobile ? 36 : 48)),
                  const SizedBox(height: 8),
                  Text(
                    tool.name,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: isMobile ? 13 : 15,
                      fontWeight: FontWeight.w600,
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
  }
}
