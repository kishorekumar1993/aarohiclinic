import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

void main() {
  runApp(const FoodApp());
}

class FoodApp extends StatelessWidget {
  const FoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Food Nutrition',
      theme: ThemeData(
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFFF8FAF5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2A5C4E),
          primary: const Color(0xFF2A5C4E),
          secondary: const Color(0xFFF4A261),
          surface: Colors.white,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontFamily: 'Playfair Display', fontWeight: FontWeight.bold, letterSpacing: -0.02, color: Color(0xFF1A3B32)),
          headlineMedium: TextStyle(fontFamily: 'Playfair Display', fontWeight: FontWeight.w600, letterSpacing: -0.01, color: Color(0xFF1A3B32)),
          titleLarge: TextStyle(fontFamily: 'Playfair Display', fontWeight: FontWeight.w600, color: Color(0xFF1A3B32)),
          bodyLarge: TextStyle(fontFamily: 'Poppins', fontSize: 16, height: 1.6, color: Color(0xFF4A5C54)),
          bodyMedium: TextStyle(fontFamily: 'Poppins', fontSize: 14, height: 1.5, color: Color(0xFF5E6E66)),
        ),
        useMaterial3: true,
      ),
      home: const DietPlannerScreen(),
    );
  }
}

// ------------------- Data Models (same as before, plus imageUrl) -------------------
class FoodData {
  final String name;
  final String description;
  final String imageUrl;
  final String category1;
  final String category2;
  final List<String> tags;
  final bool pregnancySafe;
  final List<TimeChipData> bestTimeToEat;
  final bool recommended;
  final List<NutritionData> nutrition;
  final List<String> allergens;
  final List<MineralData> minerals;
  final List<HealthBenefitData> healthBenefits;
  final List<String> servingIdeas;

  FoodData({
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.category1,
    required this.category2,
    required this.tags,
    required this.pregnancySafe,
    required this.bestTimeToEat,
    required this.recommended,
    required this.nutrition,
    required this.allergens,
    required this.minerals,
    required this.healthBenefits,
    required this.servingIdeas,
  });

  factory FoodData.fromJson(Map<String, dynamic> json) {
    return FoodData(
      name: json['name'],
      description: json['description'],
      imageUrl: json['imageUrl'],
      category1: json['category1'],
      category2: json['category2'],
      tags: List<String>.from(json['tags']),
      pregnancySafe: json['pregnancySafe'],
      bestTimeToEat: (json['bestTimeToEat'] as List)
          .map((e) => TimeChipData.fromJson(e))
          .toList(),
      recommended: json['recommended'],
      nutrition: (json['nutrition'] as List)
          .map((e) => NutritionData.fromJson(e))
          .toList(),
      allergens: List<String>.from(json['allergens']),
      minerals: (json['minerals'] as List)
          .map((e) => MineralData.fromJson(e))
          .toList(),
      healthBenefits: (json['healthBenefits'] as List)
          .map((e) => HealthBenefitData.fromJson(e))
          .toList(),
      servingIdeas: List<String>.from(json['servingIdeas']),
    );
  }
}

class TimeChipData {
  final String label;
  final String icon;
  final Color color;
  TimeChipData({required this.label, required this.icon, required this.color});
  factory TimeChipData.fromJson(Map<String, dynamic> json) {
    return TimeChipData(
      label: json['label'],
      icon: json['icon'],
      color: _hexToColor(json['color']),
    );
  }
}

class NutritionData {
  final String title;
  final String value;
  final String icon;
  final double progress;
  final Color color;
  NutritionData({required this.title, required this.value, required this.icon, required this.progress, required this.color});
  factory NutritionData.fromJson(Map<String, dynamic> json) {
    return NutritionData(
      title: json['title'],
      value: json['value'],
      icon: json['icon'],
      progress: json['progress'].toDouble(),
      color: _hexToColor(json['color']),
    );
  }
}

class MineralData {
  final String label;
  final String value;
  final String icon;
  final Color color;
  MineralData({required this.label, required this.value, required this.icon, required this.color});
  factory MineralData.fromJson(Map<String, dynamic> json) {
    return MineralData(
      label: json['label'],
      value: json['value'],
      icon: json['icon'],
      color: _hexToColor(json['color']),
    );
  }
}

class HealthBenefitData {
  final String text;
  final String icon;
  final Color color;
  HealthBenefitData({required this.text, required this.icon, required this.color});
  factory HealthBenefitData.fromJson(Map<String, dynamic> json) {
    return HealthBenefitData(
      text: json['text'],
      icon: json['icon'],
      color: _hexToColor(json['color']),
    );
  }
}

Color _hexToColor(String hex) {
  hex = hex.replaceFirst('#', '');
  return Color(int.parse('FF$hex', radix: 16));
}

// ------------------- Load JSON (now returns list) -------------------
Future<List<FoodData>> loadFoods() async {
  final String jsonString = await rootBundle.loadString('assets/data/foods.json');
  final Map<String, dynamic> jsonMap = json.decode(jsonString);
  final List<dynamic> foodsJson = jsonMap['foods'];
  return foodsJson.map((e) => FoodData.fromJson(e)).toList();
}

// ------------------- Home Page with Search and Grid -------------------
class DietPlannerScreen extends StatefulWidget {
  const DietPlannerScreen({super.key});

  @override
  State<DietPlannerScreen> createState() => _DietPlannerScreenState();
}

class _DietPlannerScreenState extends State<DietPlannerScreen> {
  late Future<List<FoodData>> _foodsFuture;
  List<FoodData> _allFoods = [];
  List<FoodData> _filteredFoods = [];
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';

  final List<String> _categories = ['All', '🥗 Healthy Choice', '🌾 Cereals & Grains'];

  @override
  void initState() {
    super.initState();
    _foodsFuture = loadFoods().then((foods) {
      _allFoods = foods;
      _filteredFoods = foods;
      return foods;
    });
  }

  void _filterFoods(String query) {
    setState(() {
      _filteredFoods = _allFoods.where((food) {
        final nameLower = food.name.toLowerCase();
        final queryLower = query.toLowerCase();
        final categoryMatch = _selectedCategory == 'All' ||
            food.category1 == _selectedCategory ||
            food.category2 == _selectedCategory;
        return (nameLower.contains(queryLower) || food.tags.any((tag) => tag.toLowerCase().contains(queryLower))) && categoryMatch;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Discover Healthy Foods',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 42),
              ),
              const SizedBox(height: 8),
              Text(
                'Explore nutritious options for your diet',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),

              // Search Bar
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search foods...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
                onChanged: _filterFoods,
              ),
              const SizedBox(height: 20),

              // Category Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((cat) {
                    final isSelected = cat == _selectedCategory;
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = cat;
                            _filterFoods(_searchController.text);
                          });
                        },
                        backgroundColor: Colors.grey.shade100,
                        selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
                        labelStyle: TextStyle(
                          color: isSelected ? Theme.of(context).primaryColor : Colors.grey.shade700,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // Food Grid
              Expanded(
                child: FutureBuilder<List<FoodData>>(
                  future: _foodsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('No foods found'));
                    }

                    // Use filtered list
                    if (_filteredFoods.isEmpty) {
                      return const Center(child: Text('No matching foods'));
                    }

                    return GridView.builder(
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 400,
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                        childAspectRatio: 0.8, // Adjust for card height
                      ),
                      itemCount: _filteredFoods.length,
                      itemBuilder: (context, index) {
                        final food = _filteredFoods[index];
                        return _FoodCard(food: food);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------- Food Card for Home Page -------------------
class _FoodCard extends StatelessWidget {
  final FoodData food;
  const _FoodCard({required this.food});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FoodDetailsPage(foodData: food),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: Image.network(
                food.imageUrl,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  height: 180,
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.broken_image, size: 50),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A3B32),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    food.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: food.tags.take(3).map((tag) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4A261).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                      ),
                    )).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------- Food Details Page (modified to accept FoodData) -------------------
class FoodDetailsPage extends StatelessWidget {
  final FoodData foodData;
  const FoodDetailsPage({super.key, required this.foodData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1400),
            padding: const EdgeInsets.all(24),
            child: ListView(
              children: [
                _Breadcrumb(foodName: foodData.name),
                const SizedBox(height: 24),
                _HeroSection(foodData: foodData),
                const SizedBox(height: 80),
                _NutritionCards(nutritionList: foodData.nutrition),
                const SizedBox(height: 80),
                _AllergenSection(
                  allergens: foodData.allergens,
                  minerals: foodData.minerals,
                ),
                const SizedBox(height: 80),
                _HealthBenefits(benefits: foodData.healthBenefits),
                const SizedBox(height: 80),
                _ServingIdeas(ideas: foodData.servingIdeas),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


// ------------------- Breadcrumb (now uses food name) -------------------
class _Breadcrumb extends StatelessWidget {
  final String foodName;
  const _Breadcrumb({required this.foodName});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.home, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 4),
        Text('Home', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
        const SizedBox(width: 4),
        Icon(Icons.chevron_right, size: 16, color: Colors.grey.shade500),
        const SizedBox(width: 4),
        Text('Cereals & Grains', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
        const SizedBox(width: 4),
        Icon(Icons.chevron_right, size: 16, color: Colors.grey.shade500),
        const SizedBox(width: 4),
        Text(foodName, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Theme.of(context).primaryColor)),
      ],
    );
  }
}

// ------------------- Hero Section (data-driven) -------------------
class _HeroSection extends StatelessWidget {
  final FoodData foodData;
  const _HeroSection({required this.foodData});

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 800;

    return isSmallScreen
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeroContent(context, foodData),
              const SizedBox(height: 32),
              _buildHeroImage(context, foodData),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 5, child: _buildHeroContent(context, foodData)),
              const SizedBox(width: 48),
              Expanded(flex: 4, child: _buildHeroImage(context, foodData)),
            ],
          );
  }

  Widget _buildHeroContent(BuildContext context, FoodData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          children: [
            _CategoryChip(label: data.category1, color: const Color(0xFFF4A261)),
            _CategoryChip(label: data.category2, color: const Color(0xFF2A5C4E)),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          data.name,
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: 76,
                height: 0.9,
                shadows: [Shadow(color: Colors.black.withOpacity(0.05), offset: const Offset(2, 2), blurRadius: 8)],
              ),
        ),
        const SizedBox(height: 16),
        Text(
          data.description,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade700),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: data.tags.map((tag) => _TagChip(label: tag)).toList(),
        ),
        const SizedBox(height: 24),
        if (data.pregnancySafe) const _PregnancyCard(),
        const SizedBox(height: 32),
        _BestTimeSection(
          times: data.bestTimeToEat,
          recommended: data.recommended,
        ),
      ],
    );
  }

  Widget _buildHeroImage(BuildContext context,FoodData data) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: Stack(
        children: [
          Image.network(
            data.imageUrl,
            height: 500,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              height: 500,
              color: Colors.grey.shade300,
              child: const Center(child: Icon(Icons.broken_image, size: 60)),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.4)],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 5))
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified, color: Color(0xFF2A5C4E), size: 18),
                  SizedBox(width: 6),
                  Text('Premium Quality', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final Color color;
  const _CategoryChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: color.withOpacity(0.4), width: 1.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: color,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  const _TagChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF4A261).withOpacity(0.1),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF4A5C54), fontSize: 13),
      ),
    );
  }
}

// ------------------- Pregnancy Safe Card -------------------
class _PregnancyCard extends StatelessWidget {
  const _PregnancyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF2A5C4E).withOpacity(0.1),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: const Color(0xFF2A5C4E).withOpacity(0.4), width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF2A5C4E), size: 26),
          const SizedBox(width: 12),
          Text(
            'Pregnancy Safe',
            style: TextStyle(fontWeight: FontWeight.w600, color: const Color(0xFF2A5C4E), fontSize: 16),
          ),
        ],
      ),
    );
  }
}

// ------------------- Best Time Section -------------------
class _BestTimeSection extends StatelessWidget {
  final List<TimeChipData> times;
  final bool recommended;
  const _BestTimeSection({required this.times, required this.recommended});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Best Time to Eat',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: times.map((t) => _TimeChip(data: t)).toList(),
        ),
        if (recommended) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF2A5C4E).withOpacity(0.1),
              borderRadius: BorderRadius.circular(50),
              border: Border.all(color: const Color(0xFF2A5C4E).withOpacity(0.4), width: 2),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.thumb_up_alt, color: Color(0xFF2A5C4E), size: 24),
                SizedBox(width: 12),
                Text(
                  'Yes, Recommended',
                  style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF2A5C4E), fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _TimeChip extends StatelessWidget {
  final TimeChipData data;
  const _TimeChip({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: data.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: data.color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(data.icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 6),
          Text(
            data.label,
            style: TextStyle(fontWeight: FontWeight.w500, color: const Color(0xFF1A3B32), fontSize: 14),
          ),
        ],
      ),
    );
  }
}

// ------------------- Nutrition Cards -------------------
class _NutritionCards extends StatelessWidget {
  final List<NutritionData> nutritionList;
  const _NutritionCards({required this.nutritionList});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Nutrition Facts',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 48),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF4A261).withOpacity(0.2),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text(
                'per 100g',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF4A5C54)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 40),
        LayoutBuilder(
          builder: (context, constraints) {
            int crossAxisCount = 4;
            if (constraints.maxWidth < 600) crossAxisCount = 1;
            else if (constraints.maxWidth < 900) crossAxisCount = 2;
            else if (constraints.maxWidth < 1200) crossAxisCount = 3;

            return GridView.builder(
              itemCount: nutritionList.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: 3.0,
              ),
              itemBuilder: (context, index) {
                final item = nutritionList[index];
                return _NutritionCard(item: item);
              },
            );
          },
        ),
      ],
    );
  }
}

class _NutritionCard extends StatefulWidget {
  final NutritionData item;
  const _NutritionCard({required this.item});

  @override
  State<_NutritionCard> createState() => _NutritionCardState();
}

class _NutritionCardState extends State<_NutritionCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final color = item.color;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        transform: _isHovered ? (Matrix4.identity()..scale(1.02)) : Matrix4.identity(),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
              if (_isHovered)
                BoxShadow(
                  color: color.withOpacity(0.2),
                  blurRadius: 25,
                  offset: const Offset(0, 15),
                ),
            ],
          ),
          child: Row(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(
                      value: item.progress,
                      strokeWidth: 3.5,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: Text(
                      item.icon,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        item.value,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Color(0xFF1A3B32),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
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
}

// ------------------- Allergen Section -------------------
class _AllergenSection extends StatelessWidget {
  final List<String> allergens;
  final List<MineralData> minerals;
  const _AllergenSection({required this.allergens, required this.minerals});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4A261).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFF4A261), size: 32),
              ),
              const SizedBox(width: 16),
              Text(
                'Allergens & Minerals',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 28),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ...allergens.map((allergen) => Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE8D6),
              borderRadius: BorderRadius.circular(50),
              border: Border.all(color: const Color(0xFFF4A261).withOpacity(0.5), width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.grain, color: Color(0xFFF4A261), size: 22),
                const SizedBox(width: 12),
                Text(
                  allergen,
                  style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF7C5E3A), fontSize: 16),
                ),
              ],
            ),
          )),
          const SizedBox(height: 28),
          Wrap(
            spacing: 20,
            runSpacing: 20,
            children: minerals.map((m) => _MineralChip(data: m)).toList(),
          ),
        ],
      ),
    );
  }
}

class _MineralChip extends StatelessWidget {
  final MineralData data;
  const _MineralChip({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: data.color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: data.color.withOpacity(0.3), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(data.icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              '${data.label}: ${data.value}',
              style: TextStyle(fontWeight: FontWeight.w600, color: const Color(0xFF1A3B32), fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------- Health Benefits -------------------
class _HealthBenefits extends StatelessWidget {
  final List<HealthBenefitData> benefits;
  const _HealthBenefits({required this.benefits});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Health Benefits',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 48),
        ),
        const SizedBox(height: 40),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 600) {
              return Column(
                children: benefits.map((b) => _BenefitCard(benefit: b)).toList(),
              );
            } else {
              return Wrap(
                spacing: 20,
                runSpacing: 20,
                children: benefits.map((b) => _BenefitCard(benefit: b)).toList(),
              );
            }
          },
        ),
      ],
    );
  }
}

class _BenefitCard extends StatefulWidget {
  final HealthBenefitData benefit;
  const _BenefitCard({required this.benefit});

  @override
  State<_BenefitCard> createState() => _BenefitCardState();
}

class _BenefitCardState extends State<_BenefitCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.of(context).size.width < 600;
    final color = widget.benefit.color;
    final icon = widget.benefit.icon;
    final text = widget.benefit.text;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        transform: _isHovered ? (Matrix4.identity()..scale(1.02)) : Matrix4.identity(),
        child: Container(
          width: isSmall ? double.infinity : 280,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
              if (_isHovered)
                BoxShadow(
                  color: color.withOpacity(0.2),
                  blurRadius: 25,
                  offset: const Offset(0, 15),
                ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(icon, style: const TextStyle(fontSize: 32)),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1A3B32)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------- Serving Ideas -------------------
class _ServingIdeas extends StatelessWidget {
  final List<String> ideas;
  const _ServingIdeas({required this.ideas});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Serving Ideas',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 48),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: ideas.map((e) => _ServingChip(label: e)).toList(),
        ),
      ],
    );
  }
}

class _ServingChip extends StatelessWidget {
  final String label;
  const _ServingChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFFF4A261).withOpacity(0.2), const Color(0xFFF4A261).withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: const Color(0xFFF4A261).withOpacity(0.4), width: 2),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF7C5E3A), fontSize: 16),
      ),
    );
  }
}