import 'package:aarohi/about.dart';
import 'package:aarohi/core/routes/app_pages.dart';
import 'package:aarohi/core/routes/routes.dart' as routes;
import 'package:aarohi/core/theme/app_theme.dart';
import 'package:aarohi/features/pregnancy/pmssymptoms.dart';

import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';


void main() {
  usePathUrlStrategy();   // Removes #

  runApp(const AarohiClinicApp());
}


// -------------------- Main App --------------------
class AarohiClinicApp extends StatelessWidget {
  const AarohiClinicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Aarohi Women's Care",
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
        // initialRoute: routes.Routes.home,
      onGenerateRoute: AppRouter.generateRoute,
      // You can also set default title for all pages
      onGenerateTitle: (context) => 'Aarohi Women\'s Care',
      home:PmsSymptomTrackerScreen(), 
      // ConceptionCalculatorScreen(),

      
      // const ClinicHomePage(),
    );
  }
}

