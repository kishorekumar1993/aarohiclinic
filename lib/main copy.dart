// import 'package:aarohi/core/routes/app_pages.dart';
// import 'package:aarohi/core/routes/routes.dart' as routes;
// import 'package:aarohi/core/theme/app_theme.dart';

// import 'package:flutter/material.dart';
// import 'package:flutter_web_plugins/url_strategy.dart';


// void main() {
//   usePathUrlStrategy();   // Removes #

//   runApp(const AarohiClinicApp());
// }


// // -------------------- Main App --------------------
// class AarohiClinicApp extends StatelessWidget {
//   const AarohiClinicApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: "Aarohi Women's Care",
//       debugShowCheckedModeBanner: false,
//       theme: buildTheme(),
//         initialRoute: routes.Routes.home,
//       onGenerateRoute: AppRouter.generateRoute,
//       // You can also set default title for all pages
//       onGenerateTitle: (context) => 'Aarohi Women\'s Care',
//       // home: 
//       // ConceptionCalculatorScreen(),

      
//       // const ClinicHomePage(),
//     );
//   }
// }




import 'package:flutter/material.dart';
import 'package:aarohi/core/routes/routes.dart'  as routes;

void main() {
  runApp(const ClinicApp());
}

class ClinicApp extends StatelessWidget {
  const ClinicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clinic Website',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Poppins',
        primaryColor: const Color(0xff2c7da0),
      ),
      home: const HomePage(),
    );
  }
}




class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const Header(),
            const HeroSection(),
            const SizedBox(height: 40),
            ServiceCards(),
            const SizedBox(height: 40),
            const EmergencyBanner(),
            const Footer(),
          ],
        ),
      ),
    );
  }
}

class ServiceCards extends StatelessWidget {
  const ServiceCards({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children:  [
          ServiceCard(
            icon: Icons.medical_services,
            title: "Our Services",
            desc: "Comprehensive medical care for all your needs",
            onTap: () {
              
            },
          ),
          SizedBox(width: 20),
          ServiceCard(
            icon: Icons.person,
            title: "Meet Our Doctors",
            desc: "Experienced and caring medical professionals",
            onTap: () {
              
            },
          ),
          SizedBox(width: 20),
          ServiceCard(
            icon: Icons.folder_open,
            title: "Patient Resources",
            desc: "Insurance info, forms & health resources",
            onTap: () {
              
            },
          ),
        ],
      ),
    );
  }
}


class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      color: const Color(0xff2c7da0).withOpacity(0.1),
      child: const Center(
        child: Text(
          '© 2025 Aarohi Women\'s Care. All rights reserved.',
          style: TextStyle(fontSize: 14),
        ),
      ),
    );
  }
}


// Hero section with appointment button
class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  void _bookAppointment(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Book Appointment'),
        content: const Text('Booking flow goes here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 420,
      padding: const EdgeInsets.symmetric(horizontal: 60),
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: NetworkImage(
            "https://images.unsplash.com/photo-1584982751601-97dcc096659c",
          ),
          fit: BoxFit.cover,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              color: Colors.white.withOpacity(0.8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Your Health\nis Our Priority",
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Compassionate care for you and your family.",
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () => _bookAppointment(context),
                        child: const Text("Book Appointment"),
                      ),
                      const SizedBox(width: 16),
                      OutlinedButton(
                        onPressed: () {
                          Navigator.pushNamed(context, routes.Routes.tools);
                        },
                        child: const Text("Learn More"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class EmergencyBanner extends StatelessWidget {
  const EmergencyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30),
      color: const Color(0xff2c7da0),
      child: const Center(
        child: Text(
          "Need Emergency Help? Call Us Now   123-456-7890",
          style: TextStyle(
            fontSize: 22,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  final VoidCallback onTap;

  const ServiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.desc,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 10)
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: const Color(0xff2c7da0)),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              desc,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class Header extends StatelessWidget {
  const Header({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 900) {
            // Mobile view: show drawer
            return Row(
              children: [
                const Icon(Icons.local_hospital, color: Color(0xff2c7da0), size: 32),
                const SizedBox(width: 10),
                const Text(
                  "Aarohi Clinic",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(Icons.menu),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                ),
              ],
            );
          }
          // Desktop view
          return Row(
            children: [
              const Icon(Icons.local_hospital, color: Color(0xff2c7da0), size: 32),
              const SizedBox(width: 10),
              const Text(
                "Aarohi Clinic",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              _navItem(context, "Home", routes.Routes.tools),
              _navItem(context, "About", routes.Routes.tools),
              _navItem(context, "Services", routes.Routes.tools),
              _navItem(context, "Doctors", routes.Routes.tools),
              _navItem(context, "Blog", routes.Routes.tools),
              _navItem(context, "Contact", routes.Routes.tools),
              const SizedBox(width: 20),
              ElevatedButton(
                onPressed: () => _bookAppointment(context),
                child: const Text("Book Appointment"),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _navItem(BuildContext context, String title, String route) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        child: Text(
          title,
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  void _bookAppointment(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Book Appointment'),
        content: const Text('Booking flow goes here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

