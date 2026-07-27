import 'package:flutter/material.dart';
import 'screens/intro_screen.dart';
import 'screens/main_wrapper.dart';
import 'services/security_service.dart';
import 'services/language_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Language Service
  final languageService = LanguageService();
  await languageService.init();
  
  bool lockEnabled = false;
  bool authenticated = true;
  bool onboarded = false;

  try {
    final securityService = SecurityService();
    lockEnabled = await securityService.isLockEnabled();
    onboarded = await securityService.isOnboarded();
    
    if (lockEnabled) {
      // Don't await authentication in main() as it might block runApp
      // Start with false and let the widget tree handle it
      authenticated = false;
    }
  } catch (e) {
    debugPrint("Security initialization failed: $e");
  }

  runApp(MyApp(authenticated: authenticated, lockEnabled: lockEnabled, onboarded: onboarded));
}

class MyApp extends StatefulWidget {
  final bool authenticated;
  final bool lockEnabled;
  final bool onboarded;

  const MyApp({super.key, required this.authenticated, required this.lockEnabled, required this.onboarded});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late bool _authenticated;
  late bool _onboarded;
  final SecurityService _securityService = SecurityService();

  @override
  void initState() {
    super.initState();
    _authenticated = widget.authenticated;
    _onboarded = widget.onboarded;
    WidgetsBinding.instance.addObserver(this);
    
    // If we need to authenticate at start
    if (!_authenticated && widget.lockEnabled) {
      _authenticateOnStart();
    }
  }

  Future<void> _authenticateOnStart() async {
    // Delay slightly to let the first frame build
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Check if we can authenticate biometrically or if we need PIN
    String method = await _securityService.getLockMethod();
    if (method == 'biometric') {
      bool auth = await _securityService.authenticate();
      if (auth) {
        setState(() {
          _authenticated = true;
        });
        _checkOnboarding();
      }
    }
    // If PIN, LockedScreen will handle it
  }

  Future<void> _checkOnboarding() async {
    bool onboarded = await _securityService.isOnboarded();
    setState(() {
      _onboarded = onboarded;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.paused) {
      await _securityService.updateLastActive();
    } else if (state == AppLifecycleState.resumed) {
      bool shouldLock = await _securityService.shouldLock();
      if (shouldLock) {
        setState(() {
          _authenticated = false;
        });
        _authenticateOnStart();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BrahmAI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: !_authenticated && widget.lockEnabled 
        ? LockedScreen(onUnlocked: () async {
            bool onboarded = await _securityService.isOnboarded();
            setState(() {
              _authenticated = true;
              _onboarded = onboarded;
            });
          }) 
        : (_onboarded ? const MainWrapper() : const IntroScreen()),
    );
  }
}

class LockedScreen extends StatefulWidget {
  final VoidCallback onUnlocked;
  const LockedScreen({super.key, required this.onUnlocked});

  @override
  State<LockedScreen> createState() => _LockedScreenState();
}

class _LockedScreenState extends State<LockedScreen> {
  final SecurityService _securityService = SecurityService();
  String _enteredPin = "";
  String _errorMessage = "";
  String _lockMethod = 'biometric';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkLockMethod();
  }

  Future<void> _checkLockMethod() async {
    String method = await _securityService.getLockMethod();
    setState(() {
      _lockMethod = method;
      _isLoading = false;
    });
    
    if (_lockMethod == 'biometric') {
      _authenticateBiometric();
    }
  }

  void _tryAnotherWay() {
    setState(() {
      _lockMethod = 'pin';
      _errorMessage = "";
      _enteredPin = "";
    });
  }

  Future<void> _authenticateBiometric() async {
    bool auth = await _securityService.authenticate();
    if (auth) {
      widget.onUnlocked();
    }
  }

  void _onKeyPress(String value) {
    if (_enteredPin.length < 4) {
      setState(() {
        _enteredPin += value;
        _errorMessage = ""; // Clear error when typing
      });
    }
  }

  void _onDelete() {
    if (_enteredPin.isNotEmpty) {
      setState(() {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
      });
    }
  }

  Future<void> _verifyPin() async {
    bool valid = await _securityService.verifyPin(_enteredPin);
    if (valid) {
      widget.onUnlocked();
    } else {
      setState(() {
        _enteredPin = "";
        _errorMessage = "Incorrect PIN. Please try again.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(backgroundColor: Colors.black);

    if (_lockMethod == 'biometric') {
      const bgColor = Color(0xFF0B1019);
      const accentColor = Color(0xFF00E5FF);

      return Scaffold(
        backgroundColor: bgColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shield_outlined, size: 64, color: accentColor),
              const SizedBox(height: 24),
              const Text(
                "Vault Security",
                style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                "App is locked",
                style: TextStyle(color: Color(0xFF8B949E), fontSize: 16),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: _authenticateBiometric,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4DB6AC),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  "Unlock with Biometrics", 
                  style: TextStyle(color: Color(0xFF0B1019), fontWeight: FontWeight.bold)
                ),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: _tryAnotherWay,
                child: const Text(
                  "Try another way",
                  style: TextStyle(color: accentColor, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // PIN Unlock UI
    const bgColor = Color(0xFF0B1019);
    const accentColor = Color(0xFF00E5FF);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 100),
                    const Icon(Icons.shield_outlined, color: accentColor, size: 48),
                    const SizedBox(height: 24),
                    const Text(
                      "Enter PIN",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Please enter your 4-digit code to unlock",
                      style: TextStyle(
                        color: Color(0xFF8B949E),
                        fontSize: 16,
                      ),
                    ),
                    if (_errorMessage.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    const SizedBox(height: 44), // Adjusted from 60 to compensate for error text
                    // PIN Dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (index) {
                        bool filled = index < _enteredPin.length;
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: filled ? accentColor : Colors.transparent,
                            border: Border.all(
                              color: filled ? accentColor : Colors.white.withValues(alpha: 0.2),
                              width: 2,
                            ),
                          ),
                        );
                      }),
                    ),
                    const Spacer(),
                    _buildNumericPad(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumericPad() {
    return Column(
      children: [
        _buildRow(["1", "2", "3"]),
        const SizedBox(height: 12),
        _buildRow(["4", "5", "6"]),
        const SizedBox(height: 12),
        _buildRow(["7", "8", "9"]),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildKey("delete", isAction: true),
            const SizedBox(width: 12),
            _buildKey("0"),
            const SizedBox(width: 12),
            _buildKey("submit", isAction: true),
          ],
        ),
      ],
    );
  }

  Widget _buildRow(List<String> keys) {
    return Row(
      children: keys.map((key) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: _buildKey(key),
        ),
      )).toList(),
    );
  }

  Widget _buildKey(String key, {bool isAction = false}) {
    const keyColor = Color(0xFF161B22);
    const actionColor = Color(0xFF4DB6AC);

    Widget content;
    if (key == "delete") {
      content = const Icon(Icons.backspace_outlined, color: Color(0xFF0B1019));
    } else if (key == "submit") {
      content = const Icon(Icons.check, color: Color(0xFF0B1019));
    } else {
      content = Text(
        key,
        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
      );
    }

    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (key == "delete") {
            _onDelete();
          } else if (key == "submit") {
            _verifyPin();
          } else {
            _onKeyPress(key);
          }
        },
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: isAction ? actionColor : keyColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(child: content),
        ),
      ),
    );
  }
}
