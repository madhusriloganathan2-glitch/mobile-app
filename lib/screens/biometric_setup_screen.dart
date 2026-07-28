import 'package:flutter/material.dart';

class BiometricSetupScreen extends StatelessWidget {
  const BiometricSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setup Biometrics')),
      body: const Center(child: Text('Biometric Setup Placeholder')),
    );
  }
}
