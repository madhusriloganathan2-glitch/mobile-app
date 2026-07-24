import 'package:flutter/material.dart';
import 'security_screen.dart';
import 'language_selection_screen.dart';
import '../services/language_service.dart';
import '../services/localization_service.dart';

/// [ProfileScreen] acts as the "You" tab of the application wrapper, letting users manage
/// their configuration, preferences (such as language selection, security settings, privacy tiers,
/// storage purge, and ephemeral modes), view the application build details, and reset the prototype.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final languageService = LanguageService();

    return ListenableBuilder(
      listenable: languageService,
      builder: (context, _) {
        final lang = languageService.selectedLanguage;
        String t(String key) => LocalizationService.translate(lang, key);

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F0),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // Section Title Header
                  Text(
                    t('you'),
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 32,
                      fontWeight: FontWeight.w400,
                      fontFamily: 'Serif',
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Subtitle Information Label
                  Text(
                    t('settings_pref'),
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // User Profile Summary Card Widget
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE9D0),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        // User Profile Avatar Initial Circle
                        Container(
                          width: 60,
                          height: 60,
                          decoration: const BoxDecoration(
                            color: Color(0xFFD35400),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              "R",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Profile Metadata Column (Name & Active Language/Tier Summary)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t('you'),
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "${languageService.selectedLanguage} · 2 tiers",
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Preferences Group Header Label
                  Text(
                    t('preferences'),
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Language Selection Setting Item
                  _buildPreferenceItem(
                    Icons.language,
                    t('language'),
                    languageService.selectedLanguage,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LanguageSelectionScreen(isSettingsMode: true),
                        ),
                      );
                    },
                  ),

                  // Security Settings Item
                  _buildPreferenceItem(
                    Icons.security_outlined,
                    t('security'),
                    t('security_sub'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SecurityScreen()),
                      );
                    },
                  ),

                  // Privacy Tiers Setting Item
                  _buildPreferenceItem(
                    Icons.track_changes,
                    t('privacy_tiers'),
                    t('privacy_tiers_sub'),
                    onTap: () {},
                  ),

                  // Storage & Purge Configuration Setting Item
                  _buildPreferenceItem(
                    Icons.storage_outlined,
                    t('storage_purge'),
                    t('storage_purge_sub'),
                    onTap: () {},
                  ),

                  // Ephemeral Mode Setting Item
                  _buildPreferenceItem(
                    Icons.waves,
                    t('ephemeral_mode'),
                    t('ephemeral_sub'),
                    onTap: () {},
                  ),

                  const SizedBox(height: 40),

                  // About Group Header Label
                  Text(
                    t('about'),
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // About BrahmAI Application Details Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE9D0),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.black, width: 1),
                              ),
                              child: const Center(
                                child: Icon(Icons.wb_sunny_outlined, size: 24, color: Colors.orange),
                              ),
                            ),
                            const SizedBox(width: 16),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "BrahmAI",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w400,
                                    fontFamily: 'Serif',
                                  ),
                                ),
                                Text(
                                  "v0.1 · sovereign · on-device",
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "\"${t('built_in_india')}\"",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Prototype Reset Action Button
                  Center(
                    child: TextButton(
                      onPressed: () {
                        // TODO: Implement prototype reset state logic here
                      },
                      child: Text(
                        t('reset_prototype'),
                        style: const TextStyle(
                          color: Color(0xFFA93226),
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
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

  /// Helper widget to construct individual preference menu option rows consistently
  Widget _buildPreferenceItem(IconData icon, String title, String subtitle, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24.0),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFEBEBE0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.black87),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
          ],
        ),
      ),
    );
  }
}