import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/security/app_lock_provider.dart';
import '../../../widgets/custom_button.dart';

class SetupSecurityScreen extends ConsumerStatefulWidget {
  const SetupSecurityScreen({super.key});

  @override
  ConsumerState<SetupSecurityScreen> createState() => _SetupSecurityScreenState();
}

class _SetupSecurityScreenState extends ConsumerState<SetupSecurityScreen> {
  final _pinController = TextEditingController();
  final _confirmPinController = TextEditingController();
  final _questionController = TextEditingController(text: 'What is your childhood pet name?');
  final _answerController = TextEditingController();

  bool _isSaving = false;

  Future<void> _savePin() async {
    final pin = _pinController.text.trim();
    final confirm = _confirmPinController.text.trim();
    final question = _questionController.text.trim();
    final answer = _answerController.text.trim();

    if (pin.length != 4 || confirm.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN must be exactly 4 digits.')),
      );
      return;
    }

    if (pin != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PINs do not match.')),
      );
      return;
    }

    if (answer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide a security answer for password recovery.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final securityService = ref.read(securityServiceProvider);
    await securityService.setPin(pin, securityQuestion: question, securityAnswer: answer);
    await ref.read(appLockProvider.notifier).checkSecurityStatus();

    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN Lock configured successfully! 🔒')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setup PIN Security')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Set a 4-Digit Passcode', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: _pinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  labelText: 'New 4-Digit PIN',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _confirmPinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  labelText: 'Confirm PIN',
                ),
              ),
              const SizedBox(height: 24),
              const Text('Password Recovery Question', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(
                controller: _questionController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  labelText: 'Security Question',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _answerController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  labelText: 'Security Answer',
                  hintText: 'Answer for password reset',
                ),
              ),
              const SizedBox(height: 32),
              PrimaryGradientButton(
                text: 'Save Security PIN',
                isLoading: _isSaving,
                onPressed: _savePin,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
