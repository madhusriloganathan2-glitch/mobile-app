import 'package:flutter/material.dart';
import '../services/security_service.dart';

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
  bool _appLockEnabled = false;
  int _inactivityThreshold = 0;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  /// Asynchronously loads current security and app lock preferences from storage
  Future<void> _loadSettings() async {
    bool enabled = await _securityService.isLockEnabled();
    int threshold = await _securityService.getThreshold();
    setState(() {
      _appLockEnabled = enabled;
      _inactivityThreshold = threshold;
    });
  }

  /// Updates the inactivity threshold duration for application locking
  Future<void> _updateThreshold(int value) async {
    await _securityService.setThreshold(value);
    setState(() {
      _inactivityThreshold = value;
    });
  }

  /// Handles toggling the application lock state with biometric/device authentication checks
  Future<void> _toggleAppLock(bool value) async {
    if (value) {
      bool authenticated = await _securityService.authenticate();
      if (authenticated) {
        await _securityService.setLockEnabled(true);
        setState(() {
          _appLockEnabled = true;
        });
      }
    } else {
      bool authenticated = await _securityService.authenticate();
      if (authenticated) {
        await _securityService.setLockEnabled(false);
        setState(() {
          _appLockEnabled = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Security",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle("Log in"),
            _buildSecurityCard(
              title: "Security keys & passkeys",
              trailingText: "Add",
              onTap: () {},
            ),
            _buildDescription("Use passkeys or hardware security keys to sign in. These phishing-resistant methods provide stronger protection than passwords."),

            const SizedBox(height: 24),
            _buildSectionTitle("App Access"),
            _buildLockToggleCard(),
            if (_appLockEnabled) ...[
              const SizedBox(height: 8),
              _buildThresholdCard(),
            ],
            _buildDescription("Require biometric authentication (Face ID/Fingerprint) or device PIN every time you open the app."),

            const SizedBox(height: 24),
            _buildSectionTitle("Multi Factor Authentication"),
            _buildSecurityCard(
              title: "Authenticator app",
              trailingText: "Off",
              onTap: () {},
            ),
            const SizedBox(height: 8),
            _buildSecurityCard(
              title: "Text message",
              trailingText: "Off",
              onTap: () {},
            ),
            _buildDescription("Require an extra security challenge when logging in. If you are unable to pass this challenge, you will have the option to recover your account."),

            const SizedBox(height: 24),
            _buildSectionTitle("Sessions"),
            _buildSecurityCard(
              title: "Active sessions",
              trailingText: "3",
              onTap: () {},
            ),
            _buildDescription("View all devices and sessions that have accessed your account. You can review active sessions, remove trusted devices, or use Log out all to end sessions."),

            const SizedBox(height: 24),
            _buildSectionTitle("Advanced security"),
            _buildSecurityCard(
              title: "Advanced account security",
              onTap: () {},
            ),
            const SizedBox(height: 8),
            _buildSecurityCard(
              title: "Lockdown mode",
              onTap: () {},
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  /// Helper widget to build section category title headings
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, left: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  /// Helper widget to build explanatory text descriptions under security groups
  Widget _buildDescription(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 12.0, left: 4, right: 4),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 13,
          height: 1.4,
        ),
      ),
    );
  }

  /// Helper widget to build the inactivity threshold selector card
  Widget _buildThresholdCard() {
    String label;
    switch (_inactivityThreshold) {
      case 0: label = "Immediately"; break;
      case 1: label = "After 1 minute"; break;
      case 5: label = "After 5 minutes"; break;
      case 15: label = "After 15 minutes"; break;
      default: label = "Immediately";
    }

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: const Color(0xFF1E1E1E),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildThresholdOption("Immediately", 0),
              _buildThresholdOption("After 1 minute", 1),
              _buildThresholdOption("After 5 minutes", 5),
              _buildThresholdOption("After 15 minutes", 15),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                "Lock after inactivity",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Color(0xFFE67E22), fontSize: 14),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
          ],
        ),
      ),
    );
  }

  /// Helper widget to build individual duration option items inside the bottom sheet
  Widget _buildThresholdOption(String title, int value) {
    bool isSelected = _inactivityThreshold == value;
    return ListTile(
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: isSelected ? const Icon(Icons.check, color: Color(0xFFE67E22)) : null,
      onTap: () {
        _updateThreshold(value);
        Navigator.pop(context);
      },
    );
  }

  /// Helper widget to build individual security option card elements
  Widget _buildSecurityCard({required String title, String? trailingText, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            if (trailingText != null)
              Text(
                trailingText,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
          ],
        ),
      ),
    );
  }

  /// Helper widget to build the Application Lock toggle card container
  Widget _buildLockToggleCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              "Application Lock",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          Switch(
            value: _appLockEnabled,
            onChanged: _toggleAppLock,
            activeThumbColor: const Color(0xFFE67E22),
            activeTrackColor: const Color(0xFFE67E22).withValues(alpha: 0.5),
            inactiveThumbColor: Colors.grey,
            inactiveTrackColor: Colors.grey.shade800,
          ),
        ],
      ),
    );
  }
}