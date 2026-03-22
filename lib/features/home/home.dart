import 'package:aarohi/core/routes/routes.dart';
import 'package:aarohi/core/theme/app_theme.dart';
import 'package:aarohi/core/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

// -------------------- Models --------------------
class Service {
  final String emoji;
  final String title;
  final String description;
  const Service({
    required this.emoji,
    required this.title,
    required this.description,
  });
}

class Tool {
  final String emoji;
  final String name;
  final String route;
  const Tool({required this.emoji, required this.name, required this.route});
}

class Article {
  final String emoji;
  final String title;
  final String summary;
  final String category;
  const Article({
    required this.emoji,
    required this.title,
    required this.summary,
    required this.category,
  });
}

class Testimonial {
  final String quote;
  final String author;
  final double rating;
  const Testimonial({
    required this.quote,
    required this.author,
    required this.rating,
  });
}

// -------------------- Data --------------------
class ClinicData {
  static const String clinicName = "Aarohi Women's Care Clinic";
  static const String doctorName = "Dr. R. Rathika MBBS., MS OG";
  static const String doctorTitle = "Consultant Obstetrician & Gynaecologist";
  static const String doctorExperience = "15+ years of experience";
  
  // Updated address
  static const String fullAddress = "47/40, Perumalagaram Salai, Rani Anna Nagar, Thiruverkadu, Chennai, Tamil Nadu 600077";
  
  // Weekly hours
  static const Map<String, String> weeklyHours = {
    'Monday': '9:30 AM – 2:00 PM, 5:00 – 9:00 PM',
    'Tuesday': '9:30 AM – 2:00 PM, 5:00 – 9:00 PM',
    'Wednesday': '9:30 AM – 2:00 PM, 5:00 – 9:00 PM',
    'Thursday': '9:30 AM – 2:00 PM, 5:00 – 9:00 PM',
    'Friday': '9:30 AM – 2:00 PM, 5:00 – 9:00 PM',
    'Saturday': '9:30 AM – 2:00 PM, 5:00 – 9:00 PM',
    'Sunday': 'Closed',
  };
  
  static const String phone = "+91 98765 43210";
  static const String email = "contact@aarohiclinic.com";
  static const String whatsapp = "https://wa.me/919876543210";
  
  // Specific map URL
  static const String mapUrl = "https://www.google.com/maps/place/Aarohi+Women%E2%80%99s+Care+Clinic/data=!4m2!3m1!1s0x0:0xea6bd44a29762161?sa=X&ved=1t:2428&ictx=111";
  
  // Clinic description
  static const String clinicDescription = "Aarohi Women’s Care Clinic is led by Dr. R. Rathika, MBBS., MS (OG), offering compassionate and evidence-based obstetric and gynaecological care. Services include antenatal and postnatal care, infertility evaluation, family planning, menstrual and menopause management. The clinic ensures safe, ethical, affordable, and patient-centered healthcare in a comfortable and confidential environment.";

  static const List<Service> services = [
    Service(
      emoji: '🤰',
      title: 'Pregnancy Care',
      description:
          'Antenatal checkups, monitoring, ultrasound guidance, nutrition advice.',
    ),
    Service(
      emoji: '👶',
      title: 'Delivery & Postpartum',
      description:
          'Normal & C‑section delivery, recovery care, lactation support.',
    ),
    Service(
      emoji: '🧪',
      title: 'Infertility Services',
      description: 'Fertility diagnosis, ovulation tracking, IVF consultation.',
    ),
    Service(
      emoji: '🩸',
      title: 'Menstrual & Hormonal',
      description:
          'PCOS, irregular periods, hormonal imbalance, pain management.',
    ),
    Service(
      emoji: '👨‍👩‍👧',
      title: 'Family Planning',
      description:
          'Contraception, birth spacing, Copper‑T, pregnancy planning.',
    ),
    Service(
      emoji: '👩‍🦳',
      title: 'Adolescent & Menopause',
      description: 'Teen health, menopause symptoms, bone health.',
    ),
    Service(
      emoji: '🩺',
      title: 'General Consultation',
      description: "Women’s health checkups, infections, routine care.",
    ),
  ];

  static const List<Tool> allTools = [
    Tool(emoji: '📅', name: 'Period Calculator', route: '/period'),
    Tool(emoji: '🥚', name: 'Fertile Window', route: '/fertile_window'),
    Tool(emoji: '🔬', name: 'Ovulation Calculator', route: '/ovulation'),
    Tool(emoji: '🧬', name: 'Implantation Calculator', route: '/implantation'),
    Tool(emoji: '📆', name: 'Due Date Calculator', route: '/due_date'),
    Tool(emoji: '📈', name: 'Pregnancy Weight Gain', route: '/weight_gain'),
    Tool(emoji: '⚖️', name: 'BMI Calculator', route: '/bmi'),
    Tool(emoji: '💧', name: 'Water Intake', route: '/water'),
    Tool(emoji: '👶', name: 'Baby Growth', route: '/baby_growth'),
    Tool(emoji: '💉', name: 'Vaccination Reminder', route: '/vaccination'),
    Tool(emoji: '🧪', name: 'IVF Success', route: '/ivf'),
    Tool(emoji: '📊', name: 'Fertility Tracker', route: '/fertility_tracker'),
    Tool(
      emoji: '📝',
      name: 'Fertility Assessment',
      route: '/fertility_assessment',
    ),
    Tool(emoji: '👶', name: 'Baby Gender Predictor', route: '/gender'),
    Tool(emoji: '👣', name: 'Baby Kick Counter', route: '/baby_kick'),
    Tool(emoji: '😴', name: 'Baby Sleep Tracker', route: '/baby_sleep'),
    Tool(emoji: '⚖️', name: 'Newborn Weight', route: '/newborn_weight'),
    Tool(emoji: '🦷', name: 'Teething Calculator', route: '/teething'),
    Tool(emoji: '🤱', name: 'Breastfeeding Tracker', route: '/breastfeeding'),
    Tool(emoji: '🧷', name: 'Diaper Tracker', route: '/diaper'),
    Tool(emoji: '🤱', name: 'Postpartum Recovery', route: '/postpartum'),
    Tool(emoji: '🧳', name: 'Hospital Checklist', route: '/hospital_checklist'),
  ];

  static const List<Article> articles = [
    Article(
      emoji: '🤰',
      title: 'Early Pregnancy Symptoms',
      summary: 'Learn about the first signs.',
      category: 'Pregnancy',
    ),
    Article(
      emoji: '🥦',
      title: 'Foods for Fertility',
      summary: 'Nutrition tips to boost fertility.',
      category: 'Fertility',
    ),
    Article(
      emoji: '🍼',
      title: 'Pregnancy Diet',
      summary: 'What to eat and avoid.',
      category: 'Nutrition',
    ),
    Article(
      emoji: '🧪',
      title: 'IVF Success Tips',
      summary: 'Improve your IVF chances.',
      category: 'Fertility',
    ),
  ];

  static const List<Testimonial> testimonials = [
    Testimonial(
      quote:
          'Dr. Rathika made my pregnancy journey so smooth. Highly recommend!',
      author: '– Priya',
      rating: 5,
    ),
    Testimonial(
      quote:
          'After years of struggle, we conceived with IVF. Thank you, Aarohi team!',
      author: '– Meena',
      rating: 5,
    ),
    Testimonial(
      quote: 'Excellent postpartum support and lactation guidance.',
      author: '– Anjali',
      rating: 4.5,
    ),
  ];
}

// -------------------- Home Page --------------------
class ClinicHomePage extends StatefulWidget {
  const ClinicHomePage({super.key});

  @override
  State<ClinicHomePage> createState() => _ClinicHomePageState();
}

class _ClinicHomePageState extends State<ClinicHomePage>
    with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _sectionKeys = {
    'home': GlobalKey(),
    'services': GlobalKey(),
    'doctor': GlobalKey(),
    'tools': GlobalKey(),
    'articles': GlobalKey(),
    'testimonials': GlobalKey(),
    // 'contact' removed – now part of footer
  };

  bool _isHeaderSolid = false;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fabAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fabAnimation = CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.elasticOut,
    );
    _fabAnimationController.forward();
  }

  void _onScroll() {
    if (_scrollController.offset > 100 && !_isHeaderSolid) {
      setState(() => _isHeaderSolid = true);
    } else if (_scrollController.offset <= 100 && _isHeaderSolid) {
      setState(() => _isHeaderSolid = false);
    }
  }

  void _scrollToSection(String section) {
    final key = _sectionKeys[section];
    if (key == null || key.currentContext == null) return;
    Scrollable.ensureVisible(
      key.currentContext!,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 800;

    return Scaffold(
      key: _scaffoldKey,
      drawer: isMobile ? _buildDrawer() : null,
      floatingActionButton: ScaleTransition(
        scale: _fabAnimation,
        child: FloatingActionButton(
          onPressed: () => _showQuickActions(context),
          backgroundColor: AppColors.primary,
          child: const Icon(Icons.quick_contacts_mail, color: Colors.white),
        ),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (scrollInfo) {
          return false;
        },
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Stack(
            children: [
              // Subtle background pattern
              Positioned.fill(
                child: Opacity(
                  opacity: 0.03,
                  child: Image.network(
                    'https://www.transparenttextures.com/patterns/floral-pattern.png',
                    repeat: ImageRepeat.repeat,
                  ),
                ),
              ),
              Column(
                children: [
                  _buildHeader(isMobile),
                  _buildHero(),
                  _buildDoctorProfile(),
                  // Services section
                  Container(
                    key: _sectionKeys['services'],
                    child: Column(
                      children: [
                        _buildSectionHeader('Our Services'),
                        _buildServices(screenWidth),
                      ],
                    ),
                  ),
                  // Tools section
                  Container(
                    key: _sectionKeys['tools'],
                    child: Column(
                      children: [
                        _buildSectionHeader(
                          'Featured Tools',
                          buttonText: 'View All Tools',
                          onButtonPressed: () {
                            // _showAllTools(context);
                            Navigator.pushNamed(context, Routes.tools).catchError((error) {
              // Handle navigation errors (e.g., route not found)
     
            });
                          },
                        ),
                        _buildFeaturedTools(screenWidth),
                      ],
                    ),
                  ),
                  // Articles section
                  Container(
                    key: _sectionKeys['articles'],
                    child: Column(
                      children: [
                        _buildSectionHeader('Pregnancy Guides'),
                        _buildArticles(screenWidth),
                      ],
                    ),
                  ),
                  // Testimonials section
                  Container(
                    key: _sectionKeys['testimonials'],
                    child: Column(
                      children: [
                        _buildSectionHeader('What Our Patients Say'),
                        _buildTestimonials(),
                      ],
                    ),
                  ),
                  _buildSectionHeader('Book an Appointment'),
                  _buildAppointmentForm(),
                  // Contact section removed – now in footer
                  _buildFooter(), // Enhanced footer with all contact info
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Container(
        color: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.female,
                      color: AppColors.primary,
                      size: 36,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Aarohi',
                    style: GoogleFonts.playfairDisplay(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Text(
                    'Women’s Care',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),
            _drawerItem(Icons.home, 'Home', () {
              Navigator.pop(context);
              _scrollToSection('home');
            }),
            _drawerItem(Icons.medical_services, 'Services', () {
              Navigator.pop(context);
              _scrollToSection('services');
            }),
            _drawerItem(Icons.person, 'Doctor', () {
              Navigator.pop(context);
              _scrollToSection('doctor');
            }),
            _drawerItem(Icons.calculate, 'Tools', () {
              Navigator.pop(context);
              _scrollToSection('tools');
            }),
            _drawerItem(Icons.article, 'Articles', () {
              Navigator.pop(context);
              _scrollToSection('articles');
            }),
            _drawerItem(Icons.star, 'Testimonials', () {
              Navigator.pop(context);
              _scrollToSection('testimonials');
            }),
            // Contact item now scrolls to footer? We'll just keep it as is or remove; but footer has no key.
            // We can add a key to footer if needed, but it's at the bottom.
          ],
        ),
      ),
    );
  }

  ListTile _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: GoogleFonts.poppins()),
      onTap: onTap,
    );
  }

  Widget _buildSectionHeader(
    String title, {
    String? buttonText,
    VoidCallback? onButtonPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          if (buttonText != null && onButtonPressed != null)
            TextButton(
              onPressed: onButtonPressed,
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
              child: Row(
                children: [
                  Text(buttonText, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward, size: 18),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: _isHeaderSolid
            ? Colors.white.withOpacity(0.9)
            : Colors.transparent,
        boxShadow: _isHeaderSolid
            ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]
            : null,
      ),
      child: Row(
        children: [
            InkWell(
          onTap: () {
            Navigator.pushNamed(context, "/");
          },
          child: Row(
            children: [
              const SizedBox(width: 12),
              SizedBox(height: 60, child: Image.asset("assets/image/logo.png")),
            ],
          ),
        ),
          // Row(
          //   children: [
          //     Container(
          //       width: 40,
          //       height: 40,
          //       decoration: BoxDecoration(
          //         gradient: AppColors.primaryGradient,
          //         shape: BoxShape.circle,
          //         boxShadow: [
          //           BoxShadow(
          //             color: AppColors.primary.withOpacity(0.3),
          //             blurRadius: 8,
          //             offset: const Offset(0, 4),
          //           ),
          //         ],
          //       ),
          //       child: const Icon(Icons.female, color: Colors.white, size: 24),
          //     ),
          //     const SizedBox(width: 10),
          //     Text(
          //       "Aarohi",
          //       style: GoogleFonts.playfairDisplay(
          //         fontSize: 22,
          //         fontWeight: FontWeight.w700,
          //         color: AppColors.textPrimary,
          //       ),
          //     ),
          //   ],
          // ),
          const Spacer(),
          if (!isMobile) ...[
            _navLink('Home', () => _scrollToSection('home')),
            _navLink('Services', () => _scrollToSection('services')),
            _navLink('Doctor', () => _scrollToSection('doctor')),
            _navLink('Tools', () => _scrollToSection('tools')),
            const SizedBox(width: 8),
          ],
          ElevatedButton(
            onPressed: () => _showBookingDialog(context),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(130, 42),
              elevation: _isHeaderSolid ? 2 : 8,
            ),
            child: const Text('Book'),
          ),
          if (isMobile)
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
        ],
      ),
    );
  }

  Widget _navLink(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(foregroundColor: AppColors.textPrimary),
        child: Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildHero() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 800;

    return Container(
      key: _sectionKeys['home'],
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 32,
        vertical: isMobile ? 40 : 80,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF1ED), AppColors.background],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(60),
          bottomRight: Radius.circular(60),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.1),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: isMobile
          ? Column(
              children: [
                // Icon on top for mobile
                Container(
                  width: 150,
                  height: 150,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [AppColors.background, AppColors.border],
                      center: Alignment.center,
                      radius: 0.8,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.2),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.health_and_safety,
                      size: 70,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                // Text content
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Aarohi Women’s Care',
                      style: Theme.of(
                        context,
                      ).textTheme.displayLarge?.copyWith(fontSize: 32),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ClinicData.doctorName,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ClinicData.doctorTitle,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Supporting women through every stage – fertility, pregnancy, and beyond with compassionate care and advanced expertise.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.5,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _showBookingDialog(context),
                            child: const Text('Book Appointment'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _scrollToSection('tools'),
                            child: const Text('Explore Tools'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Aarohi Women’s Care',
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ClinicData.doctorName,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 32,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ClinicData.doctorTitle,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Supporting women through every stage – fertility, pregnancy, and beyond with compassionate care and advanced expertise.',
                        style: Theme.of(
                          context,
                        ).textTheme.bodyLarge?.copyWith(height: 1.5),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: () => _showBookingDialog(context),
                            child: const Text('Book Appointment'),
                          ),
                          const SizedBox(width: 16),
                          OutlinedButton(
                            onPressed: () => _scrollToSection('tools'),
                            child: const Text('Explore Tools'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 40),
                Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [AppColors.background, AppColors.border],
                      center: Alignment.center,
                      radius: 0.8,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.2),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.health_and_safety,
                      size: 100,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildDoctorProfile() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 800;

    return Container(
      key: _sectionKeys['doctor'],
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 24,
        vertical: isMobile ? 12 : 20,
      ),
      child: Card(
        elevation: 8,
        shadowColor: AppColors.primary.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 20 : 32),
          child: isMobile
              ? Column(
                  children: [
                    // Doctor image centered on mobile
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.background, AppColors.border],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 15,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 50,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Text content
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          '👩‍⚕️ Meet Your Doctor',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(fontSize: 22),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          ClinicData.doctorName,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ClinicData.doctorTitle,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppColors.textSecondary, fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.peach.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            ClinicData.doctorExperience,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Hours
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.access_time,
                              color: AppColors.primary,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Morning: 9:30 AM – 2:00 PM',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Evening: 5:00 – 9:00 PM',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                )
              : Row(
                  children: [
                    // Doctor image (desktop)
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.background, AppColors.border],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 15,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 80,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 32),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '👩‍⚕️ Meet Your Doctor',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(fontSize: 28),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            ClinicData.doctorName,
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(
                            ClinicData.doctorTitle,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.peach.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              ClinicData.doctorExperience,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time,
                                color: AppColors.primary,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Morning: 9:30 AM – 2:00 PM'),
                                  const SizedBox(height: 4),
                                  Text('Evening: 5:00 – 9:00 PM'),
                                ],
                              ),
                            ],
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

  Widget _buildServices(double screenWidth) {
    final bool isMobile = screenWidth < 600;
    final bool isTablet = screenWidth >= 600 && screenWidth < 1000;
    final int crossAxisCount = isMobile ? 1 : (isTablet ? 2 : 3);

    // Dynamic values based on screen size
    final double emojiSize = isMobile ? 32 : 40;
    final double titleFontSize = isMobile ? 16 : 18;
    final double descFontSize = isMobile ? 12 : 14;
    final double cardPadding = isMobile ? 12 : 20;
    final double aspectRatio = isMobile ? 2.8 : 2.2; // Taller cards on mobile to fit text

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
      child: AnimationLimiter(
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: aspectRatio,
            crossAxisSpacing: isMobile ? 12 : 20,
            mainAxisSpacing: isMobile ? 12 : 20,
          ),
          itemCount: ClinicData.services.length,
          itemBuilder: (context, index) {
            final service = ClinicData.services[index];
            return AnimationConfiguration.staggeredGrid(
              position: index,
              duration: const Duration(milliseconds: 600),
              columnCount: crossAxisCount,
              child: SlideAnimation(
                verticalOffset: 50.0,
                child: FadeInAnimation(
                  child: Card(
                    elevation: 6,
                    shadowColor: AppColors.primary.withOpacity(0.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: InkWell(
                      onTap: () => _showServiceDetails(context, service),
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
                          padding: EdgeInsets.all(cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                service.emoji,
                                style: TextStyle(fontSize: emojiSize),
                              ),
                              SizedBox(height: isMobile ? 8 : 12),
                              Text(
                                service.title,
                                style: GoogleFonts.poppins(
                                  fontSize: titleFontSize,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: isMobile ? 4 : 8),
                              Text(
                                service.description,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontSize: descFontSize),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showServiceDetails(BuildContext context, Service service) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(service.title),
        content: Text(service.description),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _showBookingDialog(context);
            },
            child: const Text('Book Consultation'),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedTools(double screenWidth) {
    final bool isMobile = screenWidth < 600;
    final bool isTablet = screenWidth >= 600 && screenWidth < 1000;
    final int crossAxisCount = screenWidth > 1000 ? 4 : (screenWidth > 600 ? 2 : 1);

    // Dynamic sizes based on screen width
    final double emojiSize = isMobile ? 36 : (isTablet ? 42 : 48);
    final double titleFontSize = isMobile ? 14 : (isTablet ? 15 : 16);
    final double badgeFontSize = isMobile ? 10 : 12;
    final double cardPadding = isMobile ? 12 : (isTablet ? 16 : 20);
    final double spacing = isMobile ? 12 : 20;

    final featured = ClinicData.allTools.take(4).toList();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
      child: AnimationLimiter(
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: screenWidth >= 600 ? 1.5 : 3.0,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
          ),
          itemCount: featured.length,
          itemBuilder: (context, index) {
            final tool = featured[index];
            return AnimationConfiguration.staggeredGrid(
              position: index,
              duration: const Duration(milliseconds: 600),
              columnCount: crossAxisCount,
              child: ScaleAnimation(
                child: Card(
                  elevation: 2,
                  shadowColor: AppColors.primary.withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: InkWell(
                    onTap: () {
                                       Navigator.pushNamed(context, Routes.tools).catchError((error) {
              // Handle navigation errors (e.g., route not found)
     
            });
           
                      // _openTool(context, tool);
                    },
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      // decoration: BoxDecoration(
                      //   gradient: const LinearGradient(
                      //     begin: Alignment.topLeft,
                      //     end: Alignment.bottomRight,
                      //     colors: [AppColors.surface, AppColors.background],
                      //   ),
                      //   borderRadius: BorderRadius.circular(24),
                      // ),
                      child: Padding(
                        padding: EdgeInsets.all(cardPadding),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              tool.emoji,
                              style: TextStyle(fontSize: emojiSize),
                            ),
                            SizedBox(height: isMobile ? 8 : 12),
                            Text(
                              tool.name,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: titleFontSize,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: isMobile ? 6 : 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Try now',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: badgeFontSize,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openTool(BuildContext context, Tool tool) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tool.name),
        content: Text('This will open the ${tool.name} (demo).'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAllTools(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('All Health Tools'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: ClinicData.allTools.length,
            itemBuilder: (ctx, index) {
              final tool = ClinicData.allTools[index];
              return ListTile(
                leading: Text(tool.emoji, style: const TextStyle(fontSize: 28)),
                title: Text(tool.name),
                onTap: () {
                  Navigator.pop(ctx);
                  _openTool(context, tool);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildArticles(double screenWidth) {
    int crossAxisCount = screenWidth > 800 ? 2 : 1;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: AnimationLimiter(
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 3.9,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          itemCount: ClinicData.articles.length,
          itemBuilder: (context, index) {
            final article = ClinicData.articles[index];
            return AnimationConfiguration.staggeredGrid(
              position: index,
              duration: const Duration(milliseconds: 600),
              columnCount: crossAxisCount,
              child: SlideAnimation(
                horizontalOffset: 50.0,
                child: FadeInAnimation(
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: InkWell(
                      onTap: () => _showArticleDialog(context, article),
                      borderRadius: BorderRadius.circular(24),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Center(
                                child: Text(
                                  article.emoji,
                                  style: const TextStyle(fontSize: 32),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    article.category,
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    article.title,
                                    style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    article.summary,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showArticleDialog(BuildContext context, Article article) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(article.title),
        content: Text('Full article content would go here. ${article.summary}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildTestimonials() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        height: 220,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: ClinicData.testimonials.length,
          separatorBuilder: (_, __) => const SizedBox(width: 20),
          itemBuilder: (context, index) {
            final testimonial = ClinicData.testimonials[index];
            return Container(
              width: 320,
              child: Card(
                elevation: 6,
                shadowColor: AppColors.primary.withOpacity(0.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.format_quote,
                        color: AppColors.primary,
                        size: 30,
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Text(
                          testimonial.quote,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontStyle: FontStyle.italic),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            testimonial.author,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          RatingBarIndicator(
                            rating: testimonial.rating,
                            itemBuilder: (context, _) =>
                                const Icon(Icons.star, color: AppColors.peach),
                            itemCount: 5,
                            itemSize: 18,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAppointmentForm() {
    final _formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final dateController = TextEditingController();
    final timeController = TextEditingController();
    final messageController = TextEditingController();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Card(
        elevation: 8,
        shadowColor: AppColors.primary.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: const Icon(
                            Icons.person,
                            color: AppColors.primary,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        validator: (value) =>
                            value == null || value.isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: phoneController,
                        decoration: InputDecoration(
                          labelText: 'Phone',
                          prefixIcon: const Icon(
                            Icons.phone,
                            color: AppColors.primary,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        keyboardType: TextInputType.phone,
                        validator: (value) =>
                            value == null || value.isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: emailController,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          prefixIcon: const Icon(
                            Icons.email,
                            color: AppColors.primary,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Required';
                          if (!value.contains('@')) return 'Invalid email';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: dateController,
                        decoration: InputDecoration(
                          labelText: 'Preferred Date',
                          prefixIcon: const Icon(
                            Icons.calendar_today,
                            color: AppColors.primary,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(
                              const Duration(days: 365),
                            ),
                          );
                          if (date != null) {
                            dateController.text =
                                "${date.day}/${date.month}/${date.year}";
                          }
                        },
                        readOnly: true,
                        validator: (value) =>
                            value == null || value.isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: timeController,
                        decoration: InputDecoration(
                          labelText: 'Preferred Time',
                          prefixIcon: const Icon(
                            Icons.access_time,
                            color: AppColors.primary,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        onTap: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );
                          if (time != null) {
                            timeController.text = time.format(context);
                          }
                        },
                        readOnly: true,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: SizedBox(),
                    ), // placeholder for alignment
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: messageController,
                  decoration: InputDecoration(
                    labelText: 'Message (optional)',
                    prefixIcon: const Icon(
                      Icons.message,
                      color: AppColors.primary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Booking request sent (demo).'),
                        ),
                      );
                    }
                  },
                  child: const Text('Submit Booking'),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () async {
                    final whatsappUrl = Uri.parse(ClinicData.whatsapp);
                    if (await canLaunchUrl(whatsappUrl)) {
                      await launchUrl(whatsappUrl);
                    }
                  },
                  icon: const Icon(Icons.chat, color: Color(0xFF25D366)),
                  label: const Text('Chat on WhatsApp'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF25D366),
                    side: const BorderSide(color: Color(0xFF25D366)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- NEW FOOTER with all contact information ---
  Widget _buildFooter() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1000;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 32,
        vertical: 40,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.accentPurple, Color(0xFF7B2C8C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top section: Logo + description
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row(
                    //   children: [
                    //     Container(
                    //       width: 50,
                    //       height: 50,
                    //       decoration: const BoxDecoration(
                    //         color: Colors.white,
                    //         shape: BoxShape.circle,
                    //       ),
                    //       child: const Icon(
                    //         Icons.female,
                    //         color: AppColors.primary,
                    //         size: 30,
                    //       ),
                    //     ),
                    //     const SizedBox(width: 12),
                    //     Text(
                    //       'Aarohi',
                    //       style: GoogleFonts.playfairDisplay(
                    //         fontSize: 28,
                    //         fontWeight: FontWeight.w700,
                    //         color: Colors.white,
                    //       ),
                    //     ),
                    //   ],
                    // ),
                       InkWell(
          onTap: () {
            Navigator.pushNamed(context, "/");
          },
          child: Row(
            children: [
              const SizedBox(width: 12),
              SizedBox(height: 60, child: Image.asset("assets/image/logo.png")),
            ],
          ),
        ),
                    const SizedBox(height: 16),
                    Text(
                      ClinicData.clinicDescription,
                      style: const TextStyle(
                        color: Colors.white70,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isMobile) const SizedBox(width: 40),
            ],
          ),

          const SizedBox(height: 40),

          // Contact details grid
          isMobile
              ? Column(
                  children: [
                    _buildContactCard(
                      icon: Icons.location_on,
                      title: 'Address',
                      content: ClinicData.fullAddress,
                      onTap: () => _launchMap(),
                    ),
                    const SizedBox(height: 20),
                    _buildContactCard(
                      icon: Icons.access_time,
                      title: 'Consulting Hours',
                      content: _buildHoursText(),
                      isHours: true,
                    ),
                    const SizedBox(height: 20),
                    _buildContactCard(
                      icon: Icons.phone,
                      title: 'Phone',
                      content: ClinicData.phone,
                      onTap: () => _launchPhone(),
                    ),
                    const SizedBox(height: 20),
                    _buildContactCard(
                      icon: Icons.email,
                      title: 'Email',
                      content: ClinicData.email,
                      onTap: () => _launchEmail(),
                    ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                
                                      Expanded(
                      child: Column(
                        children: [
                           _buildContactCard(
                        icon: Icons.location_on,
                        title: 'Address',
                        content: ClinicData.fullAddress,
                        onTap: () => _launchMap(),
                      ),
                          const SizedBox(height: 16),
                          _buildContactCard(
                            icon: Icons.phone,
                            title: 'Phone',
                            content: ClinicData.phone,
                            onTap: () => _launchPhone(),
                          ),
                          const SizedBox(height: 16),
                          _buildContactCard(
                            icon: Icons.email,
                            title: 'Email',
                            content: ClinicData.email,
                            onTap: () => _launchEmail(),
                          ),
                        ],
                      ),
                    ),
  
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildContactCard(
                        icon: Icons.access_time,
                        title: 'Consulting Hours',
                        content: _buildHoursText(),
                        isHours: true,
                      ),
                    ),
                    const SizedBox(width: 20),
  
  
                  ],
                ),

          const SizedBox(height: 40),

          // Map preview
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: _launchMap,
              child: Container(
                width: double.infinity,
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.map,
                      size: 40,
                      color: Colors.white70,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'View on Google Maps',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 40),

          // Social media and copyright
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  // _socialIcon('📘', () {}), // Facebook
                  // const SizedBox(width: 16),
                  // _socialIcon('📷', () {}), // Instagram
                  // const SizedBox(width: 16),
                  // _socialIcon('🐦', () {}), // Twitter
                ],
              ),
              Text(
                '© 2026 Aarohi Women\'s Care Clinic',
                style: GoogleFonts.poppins(
                  color: Colors.white54,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String content,
    bool isHours = false,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Colors.white70, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (isHours)
                      ..._buildHoursList()
                    else
                      Text(
                        content,
                        style: const TextStyle(
                          color: Colors.white70,
                          height: 1.4,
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

  List<Widget> _buildHoursList() {
    return ClinicData.weeklyHours.entries.map((entry) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Row(
          children: [
            SizedBox(
              width: 90,
              child: Text(
                '${entry.key}:',
                style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Expanded(
              child: Text(
                entry.value,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  String _buildHoursText() {
    // Fallback for non-hours card (but we use _buildHoursList for hours card)
    return 'See hours';
  }


  void _launchMap() async {
    final url = Uri.parse(ClinicData.mapUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  void _launchPhone() async {
    final url = Uri.parse('tel:${ClinicData.phone}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  void _launchEmail() async {
    final url = Uri.parse('mailto:${ClinicData.email}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  void _showBookingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Book Appointment'),
        content: const Text(
          'Call us at +91 98765 43210 or use the form above.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showQuickActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.calendar_today,
                color: AppColors.primary,
              ),
              title: const Text('Book Appointment'),
              onTap: () {
                Navigator.pop(ctx);
                _showBookingDialog(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.chat, color: Color(0xFF25D366)),
              title: const Text('WhatsApp'),
              onTap: () async {
                Navigator.pop(ctx);
                final whatsappUrl = Uri.parse(ClinicData.whatsapp);
                if (await canLaunchUrl(whatsappUrl)) {
                  await launchUrl(whatsappUrl);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.phone, color: AppColors.primary),
              title: const Text('Call Clinic'),
              onTap: () {
                Navigator.pop(ctx);
                launchUrl(Uri.parse('tel:${ClinicData.phone}'));
              },
            ),
          ],
        ),
      ),
    );
  }
}
