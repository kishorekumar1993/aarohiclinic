import 'package:aarohi/core/routes/routes.dart';
import 'package:aarohi/features/baby/baby_growth_screen.dart';
import 'package:aarohi/features/baby/baby_kick_counter_screen.dart';
import 'package:aarohi/features/baby/baby_sleep_tracker_screen.dart';
import 'package:aarohi/features/baby/breastfeeding_tracker_screen.dart';
import 'package:aarohi/features/baby/diaper_tracker_screen.dart';
import 'package:aarohi/features/baby/newborn_weight_tracker_screen.dart';
import 'package:aarohi/features/baby/teething_stage.dart';
import 'package:aarohi/features/baby/vaccination_reminder_screen.dart';
import 'package:aarohi/features/fertility/fertility_assessment_screen.dart';
import 'package:aarohi/features/fertility/fertility_tracker_screen.dart';
import 'package:aarohi/features/fertility/fertility_window_screen.dart';
import 'package:aarohi/features/fertility/ivf_prediction_screen.dart';
import 'package:aarohi/features/health/bmi_calculator_screen.dart';
import 'package:aarohi/features/health/diet_plan_screen.dart';
import 'package:aarohi/features/health/water_intake_calculator_screen.dart';
import 'package:aarohi/features/home/home.dart';
import 'package:aarohi/features/pregnancy/baby_gender_prediction_screen.dart';
import 'package:aarohi/features/pregnancy/implantation_calculator_screen.dart';
import 'package:aarohi/features/pregnancy/ovlation_calculation.dart';
import 'package:aarohi/features/pregnancy/period_calculator_screen.dart';
import 'package:aarohi/features/pregnancy/postpartum_recovery_tracker.dart';
import 'package:aarohi/features/pregnancy/pregnancy_conception_screen.dart';
import 'package:aarohi/features/pregnancy/pregnancy_flow_screen.dart';
import 'package:aarohi/features/pregnancy/pregnancy_symptom_checker_screen.dart';
import 'package:aarohi/features/pregnancy/pregnancy_weight_gain_calculator.dart';
import 'package:aarohi/features/utilities/hospital_checklist_screen.dart';
import 'package:flutter/material.dart';

import '../../features/pregnancy_tool.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // Home
      case Routes.home:
        return _buildRoute(settings, const ClinicHomePage());
      case Routes.tools:
        return _buildRoute(settings, const ToolsMenuScreen());

      // Period & Ovulation
      case Routes.period:
        return _buildRoute(settings, const PeriodCalculatorScreen(), title: 'Period Calculator');
      case Routes.implantation:
        return _buildRoute(settings, const ImplantationCalculatorScreen(), title: 'Implantation Calculator');
      case Routes.fertilityWindow:
        return _buildRoute(settings, const FertileWindowScreen(), title: 'Fertile Window Calculator');
      case Routes.fertilityAssessment:
        return _buildRoute(settings, const FertilityAssessmentScreen(), title: 'Fertility Assessment');
      case Routes.fertilityTracker:
        return _buildRoute(settings, const OvulationCalculatorApp(), title: 'Fertility Tracker');
      case Routes.ovaulationTracker:
        return _buildRoute(settings, const OvulationCalculatorScreen(), title: 'Fertility Tracker');

      // Pregnancy
      case Routes.pregnancySymptoms:
        return _buildRoute(settings, const PregnancySymptomScreen(), title: 'Pregnancy Symptom Checker');
      case Routes.pregnancyWeight:
        return _buildRoute(settings, const PregnancyWeightGainScreen(), title: 'Pregnancy Weight Gain Calculator');
      case Routes.pregnancyFlow:
        return _buildRoute(settings, const PregnancyDueDateCalculatorScreen(), title: 'Pregnancy Flow Tracker');
      case Routes.pregnancyConception:
        return _buildRoute(settings, const ConceptionCalculatorScreen(), title: 'Conception Calculator');

      // Baby
      case Routes.babyGrowth:
        return _buildRoute(settings, const BabyGrowthScreen(), title: 'Baby Growth Calculator');
      case Routes.babyKick:
        return _buildRoute(settings, const KickCounterScreen(), title: 'Baby Kick Counter');
      case Routes.babySleep:
        return _buildRoute(settings, const BabySleepTrackerScreen(), title: 'Baby Sleep Tracker');
      case Routes.diaperTracker:
        return _buildRoute(settings, const DiaperTrackerScreen(), title: 'Diaper Tracker');
      case Routes.breastfeeding:
        return _buildRoute(settings, const BreastfeedingTrackerScreen(), title: 'Breastfeeding Tracker');
      case Routes.newbornWeight:
        return _buildRoute(settings, const NewbornWeightTrackerScreen(), title: 'Newborn Weight Tracker');
      case Routes.babyteething:
        return _buildRoute(settings, const TeethingCalculatorScreen(), title: 'Newborn Weight Tracker');

      // Health & Lifestyle
      case Routes.bmi:
        return _buildRoute(settings, const HealthCalculatorPage(), title: 'BMI & Health Calculator');
      case Routes.water:
        return _buildRoute(settings, const HydrationApp(), title: 'Water Intake Calculator'); // rename HomePage to WaterIntakeScreen in your code
      case Routes.dietPlan:
        return _buildRoute(settings, const DietPlannerScreen(), title: 'Diet Planner');

      // Medical
      case Routes.vaccination:
        return _buildRoute(settings, const VaccinationReminderScreen(), title: 'Vaccination Reminder');
      case Routes.ivfPrediction:
        return _buildRoute(settings, const IVFSuccessScreen(), title: 'IVF Success Predictor');
      case Routes.genderPrediction:
        return _buildRoute(settings, const BabyGenderScreen(), title: 'Baby Gender Predictor');
      case Routes.postpartum:
        return _buildRoute(settings, const PostpartumTrackerScreen(), title: 'Postpartum Recovery Tracker');

      // Hospital
      case Routes.hospitalChecklist:
        return _buildRoute(settings, const HospitalBagScreen(), title: 'Hospital Bag Checklist');

      default:
        return _buildRoute(settings, const ClinicHomePage(), title: 'Home');
    }
  }

  // Helper to create a MaterialPageRoute with a title
  static MaterialPageRoute _buildRoute(RouteSettings settings, Widget builder, {String? title}) {
    return MaterialPageRoute(
      settings: settings,
      builder: (context) {
        // Optionally set the document title for SEO (web only)
        if (title != null) {
          Future.microtask(() {
            // Use `dart:html` or a package like `universal_html` to set title
            // For Flutter web, you can use `document.title = title` via `dart:js` or a plugin.
          });
        }
        return builder;
      },
    );
  }
}