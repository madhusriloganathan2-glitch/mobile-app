import 'package:flutter/material.dart';
import '../services/security_service.dart';
import 'pin_setup_screen.dart';
import 'biometric_setup_screen.dart';
import 'pin_management_screen.dart';

/// [SecurityScreen] provides the security settings panel for the application.
/// It allows users to configure passkeys, toggle biometric application locking,
/// adjust inactivity timeout thresholds, manage multi-factor authentication, view active sessions,
/// and access advanced security or lockdown modes.
class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  final SecurityService _securityService = SecurityService();
  bool _globalSecurityEnabled = false;
  bool _biometricsEnrolled = false;
  bool _hasPin = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  /// Asynchronously loads current security and app lock preferences from storage
  Future<void> _loadSettings() async {
    bool enabled = await _securityService.isLockEnabled();
    String method = await _securityService.getLockMethod();
    String? pin = await _securityService.getPin();
    
    // Auto-sync logic: If lock is enabled but no methods exist, or vice versa
    bool anyActive = pin != null || (method == 'biometric' && enabled);
    
    setState(() {
      _globalSecurityEnabled = enabled && anyActive;
      _biometricsEnrolled = method == 'biometric' && enabled;
      _hasPin = pin != null;
    });

    // Ensure the underlying storage reflects this if it drifted
    if (enabled && !anyActive) {
      await _securityService.setLockEnabled(false);
    }
  }

  /// Handles toggling the global application lock state
  Future<void> _toggleGlobalSecurity(bool value) async {
    if (value) {
      String? pin = await _securityService.getPin();
      bool biometricsAllowed = await _securityService.isLockEnabled() && (await _securityService.getLockMethod() == 'biometric');
      
      if (pin == null && !biometricsAllowed) {
        // Nothing setup, guide to PIN setup as a primary choice
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Please set up a PIN or enable biometrics first.")),
          );
        }
        return;
      }
      
      await _securityService.setLockEnabled(true);
      setState(() {
        _globalSecurityEnabled = true;
      });
    } else {
      bool authenticated = await _securityService.authenticate();
      if (authenticated) {
        await _securityService.setLockEnabled(false);
        setState(() {
          _globalSecurityEnabled = false;
        });
      }
    }
  }

  void _showEnableBiometricsDialog() {
    const cardColor = Color(0xFF161B22);
    const accentColor = Color(0xFF00E5FF);
    const textSecondary = Color(0xFF8B949E);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Shield Icon in square container
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accentColor.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.shield_outlined, color: accentColor, size: 40),
              ),
              const SizedBox(height: 32),
              const Text(
                "Enable Biometrics",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "Authenticate to allow access for\nFaceID and fingerprint sign-in.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textSecondary,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 40),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        "Cancel",
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        bool authenticated = await _securityService.authenticate();
                        if (authenticated) {
                          await _securityService.setLockMethod('biometric');
                          await _securityService.setLockEnabled(true);
                          _loadSettings();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4DB6AC), // Cyan/Teal as per image
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        "Authenticate",
                        style: TextStyle(color: Color(0xFF0B1019), fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleBiometricTap() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const BiometricSetupScreen()),
    ).then((_) => _loadSettings());
  }

  void _handlePinCardTap() {
    if (_hasPin) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const PinManagementScreen()),
      ).then((_) => _loadSettings());
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const PinSetupScreen()),
      ).then((_) => _loadSettings());
    }
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFF0B1019);
    const cardColor = Color(0xFF161B22);
    const accentColor = Color(0xFF00E5FF);
    const textSecondary = Color(0xFF8B949E);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Custom Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "App Security",
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.notifications_outlined, color: Color(0xFF8B949E)),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    _buildSectionTitle("GLOBAL PROTECTION", accentColor),
                    const SizedBox(height: 16),
                    // Global Toggle Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "App Security",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  "Enable global locking for all vault access",
                                  style: TextStyle(
                                    color: textSecondary,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _globalSecurityEnabled,
                            onChanged: _toggleGlobalSecurity,
                            activeColor: Colors.white,
                            activeTrackColor: const Color(0xFF4DB6AC),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),
                    _buildSectionTitle("AUTHENTICATION METHODS", accentColor),
                    const SizedBox(height: 16),

                    // Device Biometrics Card
                    _buildMethodCard(
                      icon: Icons.fingerprint,
                      title: "Device Biometrics",
                      subtitle: "Use FaceID or Fingerprint for Instant access",
                      cardColor: cardColor,
                      accentColor: accentColor,
                      onTap: _handleBiometricTap,
                    ),
                    const SizedBox(height: 12),

                    // App-Specific PIN Card
                    _buildMethodCard(
                      icon: Icons.grid_view,
                      title: "App-Specific PIN",
                      subtitle: "Set a unique 4-digit code for this vault",
                      cardColor: cardColor,
                      accentColor: accentColor,
                      onTap: _handlePinCardTap,
                    ),

                    const SizedBox(height: 48),

                    // Why use App Security Box
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardColor.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.1)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.info_outline, color: accentColor, size: 20),
                              const SizedBox(width: 12),
                              const Text(
                                "Why use App Security?",
                                style: TextStyle(
                                  color: accentColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            "App-level locking adds an extra layer of sovereign protection even if your device is already unlocked. Our \"Scientific Calm\" approach ensures that while security is robust, the interruption to your workflow is minimal and seamless.",
                            style: TextStyle(
                              color: textSecondary,
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 48),
                    // Centered Shield Icon
                    const Center(
                      child: Icon(Icons.shield_outlined, color: Colors.white10, size: 48),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          canvasColor: bgColor,
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: bgColor,
          currentIndex: 3, // "You" tab
          selectedItemColor: accentColor,
          unselectedItemColor: textSecondary,
          selectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          onTap: (index) {
            if (index != 3) Navigator.pop(context);
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: "Chat"),
            BottomNavigationBarItem(icon: Icon(Icons.library_books_outlined), label: "Library"),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "You"),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Text(
      title,
      style: TextStyle(
        color: color,
        fontSize: 10,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildMethodCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color cardColor,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accentColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF8B949E),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Color(0xFF8B949E), size: 16),
          ],
        ),
      ),
    );
  }
}
