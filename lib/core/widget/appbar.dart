import 'package:aarohi/core/routes/routes.dart';
import 'package:aarohi/core/theme/colors.dart';
import 'package:aarohi/features/home/home.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:url_launcher/url_launcher.dart';

// Widget buildFeaterHeader(bool isMobile, BuildContext context) {
//     return Row(
//       children: [

// SizedBox(
//   height: 100,
//   child: Image.asset("assets/image/logo.png")),

//         const Spacer(),
//         TextButton(
//           onPressed: () => Navigator.pop(context),
//           child: const Text('← Back to Home'),
//         ),
//       ],
//     );
//   }

bool _isHeaderSolid = false;

Widget buildFeaterHeader(bool isMobile, BuildContext context) {
  return AnimatedContainer(
    duration: const Duration(milliseconds: 200),
    padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 32, vertical: 12),
    decoration: BoxDecoration(
      color: _isHeaderSolid
          ? Colors.white.withOpacity(0.95)
          : Colors.transparent,
      boxShadow: _isHeaderSolid
          ? [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ]
          : [],
    ),
    child: Row(
      children: [
        /// LOGO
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

        const Spacer(),

        /// DESKTOP NAVIGATION
        if (!isMobile)
          Row(
            children: [
              _navLink(context, "Home", "/"),
              const SizedBox(width: 24),

              _navLink(context, "Services", "/services"),
              const SizedBox(width: 24),

              _navLink(context, "Doctor", "/doctor"),
              const SizedBox(width: 24),

              _navLink(context, "Tools", "/tools"),
              const SizedBox(width: 30),
            ],
          ),

        /// BOOK BUTTON
        ElevatedButton.icon(
          onPressed: () {
            // _showBookingDialog(context);
          },
          icon: const Icon(Icons.calendar_today, size: 18),
          label: const Text("Book Appointment"),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            elevation: _isHeaderSolid ? 2 : 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _navLink(BuildContext context, String title, String route) {
  return InkWell(
    onTap: () {
      Navigator.pushNamed(context, route);
    },
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
    ),
  );
}

// --- NEW FOOTER with all contact information ---
Widget buildFeaterFooter(BuildContext context) {
  final screenWidth = MediaQuery.of(context).size.width;
  final isMobile = screenWidth < 600;
  final isTablet = screenWidth >= 600 && screenWidth < 1000;

  return Container(
    padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 32, vertical: 40),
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
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.female,
                          color: AppColors.primary,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Aarohi',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    ClinicData.clinicDescription,
                    style: const TextStyle(color: Colors.white70, height: 1.5),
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
                    onTap: () async {
                      // _launchMap();
                      final url = Uri.parse(ClinicData.mapUrl);
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url);
                      }
                    },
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
                    onTap: () async {
                      final url = Uri.parse('tel:${ClinicData.phone}');
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url);
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildContactCard(
                    icon: Icons.email,
                    title: 'Email',
                    content: ClinicData.email,
                    onTap: () async {
                      final url = Uri.parse('mailto:${ClinicData.email}');
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url);
                      }
                      // _launchEmail();
                    },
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
                          // onTap: () => _launchMap(),
                          onTap: () async {
                            // _launchMap();
                            final url = Uri.parse(ClinicData.mapUrl);
                            if (await canLaunchUrl(url)) {
                              await launchUrl(url);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildContactCard(
                          icon: Icons.phone,
                          title: 'Phone',
                          content: ClinicData.phone,
                          onTap: () async {
                            final url = Uri.parse('tel:${ClinicData.phone}');
                            if (await canLaunchUrl(url)) {
                              await launchUrl(url);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildContactCard(
                          icon: Icons.email,
                          title: 'Email',
                          content: ClinicData.email,
                          onTap: () async {
                            final url = Uri.parse('mailto:${ClinicData.email}');
                            if (await canLaunchUrl(url)) {
                              await launchUrl(url);
                            }
                          },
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
            onTap: () async {
                 final url = Uri.parse(ClinicData.mapUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
            },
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
                  const Icon(Icons.map, size: 40, color: Colors.white70),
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
              style: GoogleFonts.poppins(color: Colors.white54, fontSize: 14),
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
// Widget buildFeatureFooter(BuildContext context) {
//   return Container(
//     width: double.infinity,
//     padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 24),
//     decoration: const BoxDecoration(
//       gradient: LinearGradient(
//         colors: [
//           AppColors.accentPurple,
//           Color(0xFF7B2C8C),
//         ],
//         begin: Alignment.topLeft,
//         end: Alignment.bottomRight,
//       ),
//       borderRadius: BorderRadius.vertical(
//         top: Radius.circular(32),
//       ),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [

//         /// Logo + Clinic Name
//         Column(
//           children: [
//             Image.asset(
//               "assets/image/logo.png",
//               height: 60,
//             ),
//             const SizedBox(height: 8),
//             Text(
//               "Aarohi Women's Care Clinic",
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.white,
//               ),
//             ),
//             const SizedBox(height: 6),
//             Text(
//               "Comprehensive care for women’s health and pregnancy",
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.white70,
//               ),
//             ),
//           ],
//         ),

//         const SizedBox(height: 40),

//         /// Navigation Links
//         Wrap(
//           alignment: WrapAlignment.center,
//           spacing: 30,
//           runSpacing: 16,
//           children: [
//             _footerLink(context, "Home", "/"),
//             _footerLink(context, "Pregnancy Tools", "/pregnancy-tools"),
//             _footerLink(context, "Fertility Tools", "/fertility-tools"),
//             _footerLink(context, "Baby Tools", "/baby-tools"),
//             _footerLink(context, "Privacy Policy", "/privacy-policy"),
//             _footerLink(context, "Contact", "/contact"),
//           ],
//         ),

//         const SizedBox(height: 40),

//         /// Social Media
//         Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [

//             _socialIcon(Icons.facebook, () {}),

//             const SizedBox(width: 20),

//             _socialIcon(Icons.camera_alt, () {}),

//             const SizedBox(width: 20),

//             _socialIcon(Icons.flutter_dash, () {}),

//             const SizedBox(width: 20),

//             _socialIcon(Icons.email, () {}),

//           ],
//         ),

//         const SizedBox(height: 40),

//         /// Divider
//         Container(
//           width: 600,
//           height: 1,
//           color: Colors.white24,
//         ),

//         const SizedBox(height: 20),

//         /// Copyright
//         Text(
//           "© 2026 Aarohi Women's Care Clinic. All rights reserved.",
//           style: GoogleFonts.poppins(
//             fontSize: 13,
//             color: Colors.white60,
//           ),
//         ),
//       ],
//     ),
//   );
// }

// Widget _socialIcon(IconData icon, VoidCallback onTap) {
//   return InkWell(
//     onTap: onTap,
//     borderRadius: BorderRadius.circular(50),
//     child: Container(
//       padding: const EdgeInsets.all(10),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.1),
//         shape: BoxShape.circle,
//       ),
//       child: Icon(
//         icon,
//         color: Colors.white,
//         size: 22,
//       ),
//     ),
//   );
// }

// Widget _footerLink(BuildContext context, String title, String route) {
//   return InkWell(
//     onTap: () {
//       Navigator.pushNamed(context, route);
//     },
//     child: Text(
//       title,
//       style: GoogleFonts.poppins(
//         color: Colors.white70,
//         fontSize: 14,
//         fontWeight: FontWeight.w500,
//       ),
//     ),
//   );
// }

// Widget buildFeaterFooter(BuildContext context) {
//   return Container(
//     width: double.infinity,
//     padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 24),
//     decoration: const BoxDecoration(
//       gradient: LinearGradient(
//         colors: [
//           AppColors.accentPurple,
//           Color(0xFF7B2C8C),
//         ],
//         begin: Alignment.topLeft,
//         end: Alignment.bottomRight,
//       ),
//       borderRadius: BorderRadius.vertical(
//         top: Radius.circular(32),
//       ),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [

//         /// Logo + Clinic Name
//         Column(
//           children: [
//             Image.asset(
//               "assets/image/logo.png",
//               height: 60,
//             ),
//             const SizedBox(height: 8),
//             Text(
//               "Aarohi Women's Care Clinic",
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.white,
//               ),
//             ),
//             const SizedBox(height: 6),
//             Text(
//               "Comprehensive care for women’s health and pregnancy",
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.white70,
//               ),
//             ),
//           ],
//         ),

//         const SizedBox(height: 40),

//         /// Navigation Links
//         Wrap(
//           alignment: WrapAlignment.center,
//           spacing: 30,
//           runSpacing: 16,
//           children: [
//             _footerLink(context, "Home", "/"),
//             _footerLink(context, "Pregnancy Tools", "/pregnancy-tools"),
//             _footerLink(context, "Fertility Tools", "/fertility-tools"),
//             _footerLink(context, "Baby Tools", "/baby-tools"),
//             _footerLink(context, "Privacy Policy", "/privacy-policy"),
//             _footerLink(context, "Contact", "/contact"),
//           ],
//         ),

//         const SizedBox(height: 40),

//         /// Social Media
//         Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [

//             _socialIcon(Icons.facebook, () {}),

//             const SizedBox(width: 20),

//             _socialIcon(Icons.camera_alt, () {}),

//             const SizedBox(width: 20),

//             _socialIcon(Icons.flutter_dash, () {}),

//             const SizedBox(width: 20),

//             _socialIcon(Icons.email, () {}),

//           ],
//         ),

//         const SizedBox(height: 40),

//         /// Divider
//         Container(
//           width: 600,
//           height: 1,
//           color: Colors.white24,
//         ),

//         const SizedBox(height: 20),

//         /// Copyright
//         Text(
//           "© 2026 Aarohi Women's Care Clinic. All rights reserved.",
//           style: GoogleFonts.poppins(
//             fontSize: 13,
//             color: Colors.white60,
//           ),
//         ),
//       ],
//     ),
//   );
// }
