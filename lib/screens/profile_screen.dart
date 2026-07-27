import 'package:flutter/material.dart';
import 'security_screen.dart';
import 'language_selection_screen.dart';
import '../services/language_service.dart';
import '../services/localization_service.dart';
import '../services/security_service.dart';

/// [ProfileScreen] acts as the "You" tab of the application wrapper, letting users manage
/// their configuration, preferences (such as language selection, security settings, privacy tiers,
/// storage purge, and ephemeral modes), view the application build details, and reset the prototype.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final SecurityService _securityService = SecurityService();
  bool _appSecurityEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadSecurityStatus();
  }

  Future<void> _loadSecurityStatus() async {
    bool enabled = await _securityService.isLockEnabled();
    setState(() {
      _appSecurityEnabled = enabled;
    });
  }

  Future<void> _toggleSecurity(bool value) async {
    if (value) {
      // Navigate to security screen to set up or just enable if already set
      bool authenticated = await _securityService.authenticate();
      if (authenticated) {
        await _securityService.setLockEnabled(true);
        setState(() {
          _appSecurityEnabled = true;
        });
      }
    } else {
      bool authenticated = await _securityService.authenticate();
      if (authenticated) {
        await _securityService.setLockEnabled(false);
        setState(() {
          _appSecurityEnabled = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageService = LanguageService();
    const bgColor = Color(0xFF0B1019);
    const cardColor = Color(0xFF161B22);
    const accentColor = Color(0xFF00E5FF);
    const textSecondary = Color(0xFF8B949E);

    return ListenableBuilder(
      listenable: languageService,
      builder: (context, _) {
        final lang = languageService.selectedLanguage;
        String t(String key) => LocalizationService.translate(lang, key);

        return Scaffold(
          backgroundColor: bgColor,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // Header
                  const Text(
                    "You",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Sub-navigation
                  Row(
                    children: [
                      _buildSubNavItem("SETTINGS", true, accentColor),
                      const SizedBox(width: 24),
                      _buildSubNavItem("PREFERENCES", false, textSecondary),
                      const SizedBox(width: 24),
                      _buildSubNavItem("ABOUT", false, textSecondary),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // User Profile Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: Color(0xFF4DB6AC),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              "R",
                              style: TextStyle(color: bgColor, fontSize: 28, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "You",
                              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "हिन्दी • 1 tier security active",
                              style: TextStyle(color: textSecondary, fontSize: 14),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Section Label
                  const Text(
                    "PREFERENCES & SECURITY",
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 12,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Language Item
                  _buildPreferenceCard(
                    icon: Icons.language,
                    title: "Language",
                    subtitle: "हिन्दी (Hindi)",
                    accentColor: accentColor,
                    cardColor: cardColor,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LanguageSelectionScreen(isSettingsMode: true),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  // App Security Item
                  _buildPreferenceCard(
                    icon: Icons.security_outlined,
                    title: "App Security",
                    subtitle: "Biometric or PIN requirement",
                    accentColor: accentColor,
                    cardColor: cardColor,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SecurityScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  // Privacy Tiers Item
                  _buildPreferenceCard(
                    icon: Icons.shield_outlined,
                    title: "Privacy tiers",
                    subtitle: "1 active • BrahmAI listening mode",
                    accentColor: accentColor,
                    cardColor: cardColor,
                  ),
                  const SizedBox(height: 12),

                  // Storage Item
                  _buildPreferenceCard(
                    icon: Icons.storage_outlined,
                    title: "Storage & purge",
                    subtitle: "184 KB on device",
                    accentColor: accentColor,
                    cardColor: cardColor,
                  ),
                  const SizedBox(height: 12),

                  // Ephemeral Item
                  _buildPreferenceCard(
                    icon: Icons.face_outlined,
                    title: "Ephemeral mode",
                    subtitle: "Speak with no digital trace",
                    accentColor: accentColor,
                    cardColor: cardColor,
                  ),

                  const SizedBox(height: 48),
                  // System Info Section Label
                  const Text(
                    "SYSTEM INFO",
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 12,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // BrahmAI Info Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: bgColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                              ),
                              child: const Center(
                                child: Icon(Icons.wb_sunny_outlined, color: Colors.white, size: 24),
                              ),
                            ),
                            const SizedBox(width: 16),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "BrahmAI",
                                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  "V0.1 • SOVEREIGN • ON-DEVICE",
                                  style: TextStyle(color: accentColor, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.only(left: 16),
                          decoration: const BoxDecoration(
                            border: Border(left: BorderSide(color: accentColor, width: 2)),
                          ),
                          child: const Text(
                            "\"Built in India. For the World.\"",
                            style: TextStyle(
                              color: Colors.white,
                              fontStyle: FontStyle.italic,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 48),
                  // Reset Button
                  Center(
                    child: OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF161B22)),
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text(
                        "RESET PROTOTYPE",
                        style: TextStyle(color: Color(0xFFF44336), fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSubNavItem(String label, bool active, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        if (active)
          Container(
            margin: const EdgeInsets.only(top: 4),
            width: 4,
            height: 4,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          ),
      ],
    );
  }

  Widget _buildPreferenceCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color accentColor,
    required Color cardColor,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF0B1019),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: accentColor, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Color(0xFF8B949E), fontSize: 12),
                  ),
                ],
              ),
            ),
            if (trailing != null)
              trailing
            else
              const Icon(Icons.arrow_forward_ios, color: Color(0xFF8B949E), size: 14),
          ],
        ),
      ),
    );
  }
}
