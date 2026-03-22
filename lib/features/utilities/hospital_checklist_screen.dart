import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and reusable widgets
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader & buildFeaterFooter


// ----------------------------------------------------------------------------
// Data models for checklist items (unchanged)
// ----------------------------------------------------------------------------
class ChecklistItem {
  final String id;
  final String name;
  final String emoji;
  bool isChecked;

  ChecklistItem({
    required this.id,
    required this.name,
    required this.emoji,
    this.isChecked = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'isChecked': isChecked,
      };

  static ChecklistItem fromJson(Map<String, dynamic> json, String name, String emoji) {
    return ChecklistItem(
      id: json['id'],
      name: name,
      emoji: emoji,
      isChecked: json['isChecked'] ?? false,
    );
  }
}

class Category {
  final String name;
  final String emoji;
  final List<ChecklistItem> items;

  Category({required this.name, required this.emoji, required this.items});
}

// ----------------------------------------------------------------------------
// Main Screen – updated with premium design
// ----------------------------------------------------------------------------
class HospitalBagScreen extends StatefulWidget {
  const HospitalBagScreen({super.key});

  @override
  State<HospitalBagScreen> createState() => _HospitalBagScreenState();
}

class _HospitalBagScreenState extends State<HospitalBagScreen> {
  late List<Category> _categories;

  int get totalItems => _categories.fold(0, (sum, cat) => sum + cat.items.length);
  int get checkedItems => _categories.fold(
        0,
        (sum, cat) => sum + cat.items.where((item) => item.isChecked).length,
      );
  double get progress => totalItems == 0 ? 0 : checkedItems / totalItems;

  @override
  void initState() {
    super.initState();
    _initializeCategories();
    _loadSavedState();
  }

  void _initializeCategories() {
    _categories = [
      Category(
        name: 'Mother',
        emoji: '🤰',
        items: [
          ChecklistItem(id: 'nightgown', name: 'Comfortable nightgown', emoji: '👗'),
          ChecklistItem(id: 'going_home', name: 'Loose clothes for going home', emoji: '👚'),
          ChecklistItem(id: 'nursing_bra', name: 'Nursing bras', emoji: '🩱'),
          ChecklistItem(id: 'maternity_underwear', name: 'Maternity underwear', emoji: '🩲'),
          ChecklistItem(id: 'socks', name: 'Socks', emoji: '🧦'),
          ChecklistItem(id: 'slippers', name: 'Slippers', emoji: '🩴'),
          ChecklistItem(id: 'toiletries', name: 'Toiletries (toothbrush, etc.)', emoji: '🧴'),
          ChecklistItem(id: 'phone_charger', name: 'Phone and charger', emoji: '📱'),
          ChecklistItem(id: 'documents', name: 'ID, insurance, medical records', emoji: '📄'),
          ChecklistItem(id: 'snacks', name: 'Snacks', emoji: '🍫'),
          ChecklistItem(id: 'water_bottle', name: 'Water bottle', emoji: '💧'),
          ChecklistItem(id: 'pillow', name: 'Pillow (optional)', emoji: '🛏️'),
        ],
      ),
      Category(
        name: 'Baby',
        emoji: '👶',
        items: [
          ChecklistItem(id: 'newborn_outfits', name: '2–3 newborn outfits', emoji: '🧸'),
          ChecklistItem(id: 'blanket', name: 'Baby blanket', emoji: '🛏️'),
          ChecklistItem(id: 'diapers', name: 'Newborn diapers', emoji: '🧷'),
          ChecklistItem(id: 'wipes', name: 'Baby wipes', emoji: '🧻'),
          ChecklistItem(id: 'hat', name: 'Baby hat', emoji: '🧢'),
          ChecklistItem(id: 'socks_baby', name: 'Socks', emoji: '🧦'),
          ChecklistItem(id: 'swaddle', name: 'Swaddle cloth', emoji: '🎀'),
          ChecklistItem(id: 'mittens', name: 'Baby mittens (optional)', emoji: '🧤'),
          ChecklistItem(id: 'towel', name: 'Baby towel (optional)', emoji: '🧺'),
        ],
      ),
      Category(
        name: 'Partner',
        emoji: '👨‍👩‍👧',
        items: [
          ChecklistItem(id: 'change_clothes', name: 'Change of clothes', emoji: '👕'),
          ChecklistItem(id: 'toiletries_partner', name: 'Toiletries', emoji: '🧴'),
          ChecklistItem(id: 'phone_charger_partner', name: 'Phone charger', emoji: '📱'),
          ChecklistItem(id: 'snacks_partner', name: 'Snacks', emoji: '🍪'),
          ChecklistItem(id: 'cash', name: 'Cash / cards', emoji: '💳'),
          ChecklistItem(id: 'camera', name: 'Camera', emoji: '📷'),
        ],
      ),
      Category(
        name: 'Documents',
        emoji: '📋',
        items: [
          ChecklistItem(id: 'id_proof', name: 'ID proof', emoji: '🪪'),
          ChecklistItem(id: 'medical_records', name: 'Medical records', emoji: '📁'),
          ChecklistItem(id: 'insurance_papers', name: 'Insurance papers', emoji: '📄'),
          ChecklistItem(id: 'prescriptions', name: 'Doctor prescriptions', emoji: '📝'),
          ChecklistItem(id: 'hospital_reg', name: 'Hospital registration', emoji: '🏥'),
        ],
      ),
    ];
  }

  Future<void> _loadSavedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedIds = prefs.getStringList('checked_items') ?? [];
      setState(() {
        for (var cat in _categories) {
          for (var item in cat.items) {
            item.isChecked = savedIds.contains(item.id);
          }
        }
      });
    } catch (e) {
      debugPrint('Could not load saved state: $e');
    }
  }

  Future<void> _saveState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final checkedIds = _categories
          .expand((cat) => cat.items)
          .where((item) => item.isChecked)
          .map((item) => item.id)
          .toList();
      await prefs.setStringList('checked_items', checkedIds);
    } catch (e) {
      debugPrint('Could not save state: $e');
    }
  }

  void _toggleItem(ChecklistItem item) {
    setState(() {
      item.isChecked = !item.isChecked;
      _saveState();
    });
  }

  void _resetAll() {
    setState(() {
      for (var cat in _categories) {
        for (var item in cat.items) {
          item.isChecked = false;
        }
      }
      _saveState();
    });
  }

  void _downloadSimulate() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('📥 Downloading checklist PDF (simulated)...', style: GoogleFonts.poppins()),
        backgroundColor: AppColors.primary,
      ),
    );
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
                  
                      // Progress bar + stats
                      _buildProgressCard(isMobile),
                  
                      const SizedBox(height: 24),
                  
                      // Checklist categories – responsive layout with animations
                      _buildCategoriesList(isMobile),
                  
                      const SizedBox(height: 24),
                  
                      // Action buttons
                      _buildActionButtons(),
                  
                      const SizedBox(height: 24),
                  
                      // Completion message
                      if (progress == 1.0) _buildCompletionMessage(),
                  
                      const SizedBox(height: 24),
                  
                      // Disclaimer
                      _buildDisclaimer(),
                  
                      const SizedBox(height: 24),
                  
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
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🧳 Hospital Bag Checklist',
            style: GoogleFonts.playfairDisplay(
              fontSize: isMobile ? 28 : 36,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Get ready for delivery! Prepare your bag around week 34–36 of pregnancy.',
            style: GoogleFonts.poppins(
              fontSize: isMobile ? 14 : 16,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(bool isMobile) {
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '📊 Packing Progress',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isMobile ? 18 : 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '$checkedItems / $totalItems packed',
                    style: GoogleFonts.poppins(
                      fontSize: isMobile ? 14 : 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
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
                  Text(
                    '${(progress * 100).toStringAsFixed(0)}% complete',
                    style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
                  ),
                  Text(
                    'Remaining: ${totalItems - checkedItems}',
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesList(bool isMobile) {
    if (!isMobile) {
      // Desktop: two columns
      return Wrap(
        spacing: 20,
        runSpacing: 20,
        children: _categories.map((cat) => SizedBox(
          width: (MediaQuery.of(context).size.width - 210) / 2,
          child: _buildCategoryCard(cat, isMobile),
        )).toList(),
      );
    } else {
      // Mobile: single column with animations
      return AnimationLimiter(
        child: Column(
          children: _categories.asMap().entries.map((entry) {
            int index = entry.key;
            Category cat = entry.value;
            return AnimationConfiguration.staggeredList(
              position: index,
              duration: const Duration(milliseconds: 500),
              child: SlideAnimation(
                verticalOffset: 50.0,
                child: FadeInAnimation(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildCategoryCard(cat, isMobile),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    }
  }

  Widget _buildCategoryCard(Category category, bool isMobile) {
    final checkedInCategory = category.items.where((i) => i.isChecked).length;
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
              Row(
                children: [
                  Text(category.emoji, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 8),
                  Text(
                    category.name,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isMobile ? 20 : 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.lightPeach,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$checkedInCategory / ${category.items.length}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...category.items.map((item) => _buildCheckboxTile(item, isMobile)).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckboxTile(ChecklistItem item, bool isMobile) {
    return CheckboxListTile(
      title: Row(
        children: [
          Text(item.emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              item.name,
              style: GoogleFonts.poppins(
                fontSize: isMobile ? 13 : 14,
                color: AppColors.textPrimary,
                decoration: item.isChecked ? TextDecoration.lineThrough : null,
                decorationColor: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
      value: item.isChecked,
      onChanged: (_) => _toggleItem(item),
      activeColor: AppColors.primary,
      checkColor: Colors.white,
      controlAffinity: ListTileControlAffinity.leading,
      dense: true,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ElevatedButton.icon(
          onPressed: _downloadSimulate,
          icon: const Icon(Icons.download),
          label: const Text('📥 Download PDF'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.primary,
          ),
        ),
        const SizedBox(width: 16),
        TextButton.icon(
          onPressed: _resetAll,
          icon: const Icon(Icons.refresh),
          label: const Text('🔄 Reset All'),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildCompletionMessage() {
    return Card(
      elevation: 4,
      shadowColor: AppColors.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Icon(Icons.celebration, color: Colors.green),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '🎉 Your hospital bag is fully packed! You\'re ready to go.',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.green.shade800,
                ),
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
          '⚠️ This checklist is a general guide. Please follow your doctor\'s specific instructions.',
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}