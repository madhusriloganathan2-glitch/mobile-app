import 'package:flutter/material.dart';
import 'screens/intro_screen.dart';
import 'services/security_service.dart';
import 'services/language_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Language Service
  final languageService = LanguageService();
  await languageService.init();
  
  bool lockEnabled = false;
  bool authenticated = true;

  try {
    final securityService = SecurityService();
    lockEnabled = await securityService.isLockEnabled();
    
    if (lockEnabled) {
      // Don't await authentication in main() as it might block runApp
      // Start with false and let the widget tree handle it
      authenticated = false;
    }
  } catch (e) {
    debugPrint("Security initialization failed: $e");
  }

  runApp(MyApp(authenticated: authenticated, lockEnabled: lockEnabled));
}

class MyApp extends StatefulWidget {
  final bool authenticated;
  final bool lockEnabled;

  const MyApp({super.key, required this.authenticated, required this.lockEnabled});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late bool _authenticated;
  final SecurityService _securityService = SecurityService();

  @override
  void initState() {
    super.initState();
    _authenticated = widget.authenticated;
    WidgetsBinding.instance.addObserver(this);
    
    // If we need to authenticate at start
    if (!_authenticated && widget.lockEnabled) {
      _authenticateOnStart();
    }
  }

  Future<void> _authenticateOnStart() async {
    // Delay slightly to let the first frame build
    await Future.delayed(const Duration(milliseconds: 500));
    bool auth = await _securityService.authenticate();
    if (auth) {
      setState(() {
        _authenticated = true;
      });
    }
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
        ? LockedScreen(onUnlocked: () {
            setState(() {
              _authenticated = true;
            });
          }) 
        : const IntroScreen(),
    );
  }
}

class LockedScreen extends StatelessWidget {
  final VoidCallback onUnlocked;
  const LockedScreen({super.key, required this.onUnlocked});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 64, color: Colors.orange),
            const SizedBox(height: 24),
            const Text(
              "BrahmAI is Locked",
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () async {
                final securityService = SecurityService();
                bool auth = await securityService.authenticate();
                if (auth) {
                  onUnlocked();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE67E22),
              ),
              child: const Text("Unlock", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
