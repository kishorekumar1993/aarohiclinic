import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Import your app's theme and reusable widgets
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/core/widget/appbar.dart'; // for buildFeaterHeader & buildFeaterFooter


// ----------------------------------------------------------------------------
// Models (unchanged)
// ----------------------------------------------------------------------------
class Symptom {
  final String id;
  final String name;
  final String category;

  const Symptom({required this.id, required this.name, this.category = ''});
}

class SymptomRule {
  final int priority;
  final List<String> requiredSymptoms;
  final String condition;
  final String severity;
  final String advice;
  final bool isEmergency;
  final int? minWeek;
  final int? maxWeek;

  SymptomRule({
    required this.priority,
    required this.requiredSymptoms,
    required this.condition,
    required this.severity,
    required this.advice,
    this.isEmergency = false,
    this.minWeek,
    this.maxWeek,
  });
}

// ----------------------------------------------------------------------------
// Symptom Checker Logic – Expanded dataset (unchanged)
// ----------------------------------------------------------------------------
class SymptomCheckerService {
  static const List<Symptom> allSymptoms = [
    Symptom(id: 'nausea', name: 'Nausea'),
    Symptom(id: 'vomiting', name: 'Vomiting'),
    Symptom(id: 'fatigue', name: 'Fatigue'),
    Symptom(id: 'backpain', name: 'Back Pain'),
    Symptom(id: 'headache', name: 'Headache'),
    Symptom(id: 'swelling', name: 'Swelling (hands/feet)'),
    Symptom(id: 'bleeding', name: 'Vaginal bleeding'),
    Symptom(id: 'pain', name: 'Abdominal pain'),
    Symptom(id: 'dizziness', name: 'Dizziness'),
    Symptom(id: 'vision', name: 'Blurred vision'),
    Symptom(id: 'shortness', name: 'Shortness of breath'),
    Symptom(id: 'fever', name: 'Fever'),
    Symptom(id: 'chestpain', name: 'Chest pain'),
    Symptom(id: 'pressure', name: 'Pelvic pressure'),
    Symptom(id: 'frequent', name: 'Frequent urination'),
    Symptom(id: 'heartburn', name: 'Heartburn'),
    Symptom(id: 'constipation', name: 'Constipation'),
  ];

  static final List<SymptomRule> _rules = [
    // EMERGENCY RULES (priority 1)
    SymptomRule(
      priority: 1,
      requiredSymptoms: ['swelling', 'headache'],
      condition: 'Possible preeclampsia',
      severity: 'High',
      advice: 'Seek emergency medical care immediately. Monitor blood pressure.',
      isEmergency: true,
      minWeek: 20,
    ),
    SymptomRule(
      priority: 1,
      requiredSymptoms: ['bleeding', 'pain'],
      condition: 'Possible miscarriage or ectopic pregnancy',
      severity: 'High',
      advice: 'Seek emergency medical care immediately.',
      isEmergency: true,
    ),
    SymptomRule(
      priority: 1,
      requiredSymptoms: ['chestpain', 'shortness'],
      condition: 'Possible pulmonary embolism',
      severity: 'High',
      advice: 'Call emergency services immediately.',
      isEmergency: true,
    ),
    SymptomRule(
      priority: 1,
      requiredSymptoms: ['fever', 'pain'],
      condition: 'Possible infection',
      severity: 'High',
      advice: 'Seek medical attention urgently.',
      isEmergency: true,
    ),
    SymptomRule(
      priority: 1,
      requiredSymptoms: ['vision', 'headache'],
      condition: 'Severe preeclampsia warning',
      severity: 'High',
      advice: 'Go to the emergency room immediately.',
      isEmergency: true,
      minWeek: 20,
    ),
    SymptomRule(
      priority: 1,
      requiredSymptoms: ['bleeding'],
      condition: 'Vaginal bleeding',
      severity: 'High',
      advice: 'Contact your healthcare provider immediately.',
      isEmergency: true,
    ),

    // High priority but not emergency (priority 2)
    SymptomRule(
      priority: 2,
      requiredSymptoms: ['dizziness'],
      condition: 'Possible dehydration or low blood pressure',
      severity: 'Moderate',
      advice: '• Lie down on your left side\n• Drink fluids\n• Stand up slowly',
      minWeek: 1,
    ),
    SymptomRule(
      priority: 2,
      requiredSymptoms: ['fever'],
      condition: 'Fever',
      severity: 'Moderate',
      advice: '• Rest\n• Stay hydrated\n• Consult doctor if persists',
    ),

    // Common symptom combinations (priority 3)
    SymptomRule(
      priority: 3,
      requiredSymptoms: ['nausea', 'fatigue'],
      condition: 'Morning sickness',
      severity: 'Mild',
      advice: '• Eat small, frequent meals\n• Avoid strong smells\n• Ginger tea may help',
    ),
    SymptomRule(
      priority: 3,
      requiredSymptoms: ['backpain', 'fatigue'],
      condition: 'Muscle strain / Normal pregnancy discomfort',
      severity: 'Mild',
      advice: '• Maintain good posture\n• Light stretching\n• Use a pregnancy pillow',
    ),
    SymptomRule(
      priority: 3,
      requiredSymptoms: ['headache'],
      condition: 'Dehydration or stress',
      severity: 'Mild',
      advice: '• Increase water intake\n• Rest in a quiet, dark room\n• Apply a cool compress',
    ),
    SymptomRule(
      priority: 3,
      requiredSymptoms: ['swelling'],
      condition: 'Normal fluid retention',
      severity: 'Mild',
      advice: '• Elevate legs\n• Reduce salt intake\n• Stay hydrated',
      minWeek: 1,
    ),
    SymptomRule(
      priority: 3,
      requiredSymptoms: ['nausea'],
      condition: 'Nausea',
      severity: 'Mild',
      advice: '• Eat dry crackers before getting up\n• Avoid greasy foods\n• Get fresh air',
    ),
    SymptomRule(
      priority: 3,
      requiredSymptoms: ['fatigue'],
      condition: 'Normal pregnancy fatigue',
      severity: 'Mild',
      advice: '• Prioritize rest\n• Take short naps\n• Maintain a balanced diet',
    ),
    SymptomRule(
      priority: 3,
      requiredSymptoms: ['backpain'],
      condition: 'Back pain',
      severity: 'Mild',
      advice: '• Gentle prenatal yoga\n• Warm bath\n• Avoid heavy lifting',
    ),
    SymptomRule(
      priority: 3,
      requiredSymptoms: ['frequent'],
      condition: 'Frequent urination',
      severity: 'Mild',
      advice: '• Normal in pregnancy\n• Empty bladder completely\n• Limit fluids before bed',
    ),
    SymptomRule(
      priority: 3,
      requiredSymptoms: ['heartburn'],
      condition: 'Heartburn',
      severity: 'Mild',
      advice: '• Eat smaller meals\n• Avoid spicy foods\n• Sit upright after eating',
    ),
    SymptomRule(
      priority: 3,
      requiredSymptoms: ['constipation'],
      condition: 'Constipation',
      severity: 'Mild',
      advice: '• Increase fiber intake\n• Drink plenty of water\n• Gentle exercise',
    ),
  ];

  static List<({SymptomRule rule, int matchCount})> evaluate(
    Set<String> selectedSymptoms,
    int? pregnancyWeek,
  ) {
    if (selectedSymptoms.isEmpty) return [];

    List<({SymptomRule rule, int matchCount})> matches = [];

    for (final rule in _rules) {
      if (pregnancyWeek != null) {
        if (rule.minWeek != null && pregnancyWeek < rule.minWeek!) continue;
        if (rule.maxWeek != null && pregnancyWeek > rule.maxWeek!) continue;
      }

      int matchCount = rule.requiredSymptoms
          .where((s) => selectedSymptoms.contains(s))
          .length;

      if (matchCount > 0) {
        matches.add((rule: rule, matchCount: matchCount));
      }
    }

    matches.sort((a, b) {
      if (a.rule.priority != b.rule.priority) {
        return a.rule.priority.compareTo(b.rule.priority);
      }
      return b.matchCount.compareTo(a.matchCount);
    });

    return matches.take(3).toList();
  }
}

// ----------------------------------------------------------------------------
// Main Screen – updated with premium design
// ----------------------------------------------------------------------------
class PregnancySymptomScreen extends StatefulWidget {
  const PregnancySymptomScreen({super.key});

  @override
  State<PregnancySymptomScreen> createState() => _PregnancySymptomScreenState();
}

class _PregnancySymptomScreenState extends State<PregnancySymptomScreen> {
  final Set<String> _selectedSymptoms = {};
  final TextEditingController _weekController = TextEditingController();
  int? _pregnancyWeek;
  List<({SymptomRule rule, int matchCount})> _matches = [];

  @override
  void initState() {
    super.initState();
    _weekController.text = '20';
    _pregnancyWeek = 20;
  }

  void _checkSymptoms() {
    if (_weekController.text.isNotEmpty) {
      final week = int.tryParse(_weekController.text);
      if (week == null || week < 1 || week > 40) {
        _showError('Pregnancy week must be between 1 and 40.');
        return;
      }
      _pregnancyWeek = week;
    } else {
      _pregnancyWeek = null;
    }

    if (_selectedSymptoms.isEmpty) {
      _showError('Please select at least one symptom.');
      return;
    }

    final matches = SymptomCheckerService.evaluate(_selectedSymptoms, _pregnancyWeek);
    setState(() {
      _matches = matches;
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

  void _toggleSymptom(String id) {
    setState(() {
      if (_selectedSymptoms.contains(id)) {
        _selectedSymptoms.remove(id);
      } else {
        _selectedSymptoms.add(id);
      }
    });
  }

  Future<void> _contactDoctor() async {
    final Uri telUri = Uri(scheme: 'tel', path: '112');
    if (await canLaunchUrl(telUri)) {
      await launchUrl(telUri);
    } else {
      _showError('Could not launch dialer. Please call emergency services.');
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
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildFeaterHeader(isMobile, context),
                  const SizedBox(height: 16),
                  _buildPageHeader(isMobile),
                  const SizedBox(height: 24),

                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: _buildSymptomCard()),
                        const SizedBox(width: 24),
                        Expanded(flex: 2, child: _buildResultCard()),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildSymptomCard(),
                        const SizedBox(height: 24),
                        _buildResultCard(),
                      ],
                    ),

                  const SizedBox(height: 40),
                  _buildDisclaimer(),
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

  Widget _buildPageHeader(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pregnancy Symptom Checker',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 28 : 36,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Check common pregnancy symptoms and get guidance.',
          style: GoogleFonts.poppins(
            fontSize: isMobile ? 14 : 16,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildSymptomCard() {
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
                '📋 Select your symptoms',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),

              // Symptom checkboxes
              ...SymptomCheckerService.allSymptoms.map((symptom) {
                return CheckboxListTile(
                  title: Text(
                    symptom.name,
                    style: GoogleFonts.poppins(color: AppColors.textPrimary),
                  ),
                  value: _selectedSymptoms.contains(symptom.id),
                  onChanged: (val) => _toggleSymptom(symptom.id),
                  activeColor: AppColors.primary,
                  checkColor: Colors.white,
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                );
              }).toList(),

              const SizedBox(height: 16),
              const Divider(color: AppColors.border),
              const SizedBox(height: 16),

              // Optional pregnancy week
              TextFormField(
                controller: _weekController,
                decoration: InputDecoration(
                  labelText: '📅 Pregnancy week (optional)',
                  hintText: '1–40',
                  prefixIcon: const Icon(Icons.calendar_today, color: AppColors.primary),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
              ),

              const SizedBox(height: 28),

              Center(
                child: ElevatedButton(
                  onPressed: _checkSymptoms,
                  child: const Text('🔍 Check Symptoms'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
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
                '📊 Your results',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),

              if (_matches.isNotEmpty)
                AnimationLimiter(
                  child: Column(
                    children: _matches.asMap().entries.map((entry) {
                      int index = entry.key;
                      final match = entry.value;
                      final rule = match.rule;
                      return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: const Duration(milliseconds: 500),
                        child: SlideAnimation(
                          verticalOffset: 50.0,
                          child: FadeInAnimation(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (index > 0) const Divider(height: 24, color: AppColors.border),
                                if (rule.isEmergency)
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade50,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: Colors.red),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.warning_amber_rounded, color: Colors.red),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            '⚠ Emergency: ${rule.condition}',
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w600,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                if (!rule.isEmergency) ...[
                                  _resultRow('Possible Condition', rule.condition),
                                  const SizedBox(height: 8),
                                  _resultRow('Severity', rule.severity),
                                ],
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.lightPeach,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Advice:',
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        rule.advice,
                                        style: GoogleFonts.poppins(color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                if (rule.isEmergency) ...[
                                  const SizedBox(height: 12),
                                  ElevatedButton.icon(
                                    onPressed: _contactDoctor,
                                    icon: const Icon(Icons.phone),
                                    label: const Text('Contact Doctor'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                )
              else if (_selectedSymptoms.isNotEmpty) ...[
                Center(
                  child: Text(
                    'No matching conditions.',
                    style: GoogleFonts.poppins(color: AppColors.textSecondary),
                  ),
                ),
              ] else ...[
                Center(
                  child: Text(
                    'Select symptoms and tap "Check Symptoms".',
                    style: GoogleFonts.poppins(color: AppColors.textSecondary),
                  ),
                ),
              ],

              if (_pregnancyWeek != null && _matches.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Pregnancy week: $_pregnancyWeek',
                  style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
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
          '⚠ This tool provides informational guidance only and does not replace professional medical advice. If symptoms are severe, persistent, or you are concerned, consult a healthcare provider immediately.',
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}