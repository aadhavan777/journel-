import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/security/app_lock_provider.dart';
import '../../../widgets/custom_button.dart';

class PasswordRecoveryScreen extends ConsumerStatefulWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  ConsumerState<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState extends ConsumerState<PasswordRecoveryScreen> {
  final _answerController = TextEditingController();
  String? _question;
  bool _isLoading = true;
  bool _isResetting = false;

  @override
  void initState() {
    super.initState();
    _loadQuestion();
  }

  Future<void> _loadQuestion() async {
    final securityService = ref.read(securityServiceProvider);
    final q = await securityService.getSecurityQuestion();
    setState(() {
      _question = q;
      _isLoading = false;
    });
  }

  Future<void> _verifyAndReset() async {
    final answer = _answerController.text.trim();
    if (answer.isEmpty) return;

    setState(() => _isResetting = true);
    final securityService = ref.read(securityServiceProvider);
    final isValid = await securityService.verifySecurityAnswer(answer);

    if (isValid) {
      await securityService.removePin();
      await ref.read(appLockProvider.notifier).checkSecurityStatus();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PIN successfully reset! You can now access Chronicle.')),
        );
        Navigator.of(context).pop();
      }
    } else {
      if (mounted) {
        setState(() => _isResetting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Incorrect security answer.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset PIN')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('PIN Recovery', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Text(_question ?? 'What is your security answer?'),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _answerController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      labelText: 'Your Answer',
                    ),
                  ),
                  const SizedBox(height: 24),
                  PrimaryGradientButton(
                    text: 'Verify & Reset PIN',
                    isLoading: _isResetting,
                    onPressed: _verifyAndReset,
                  ),
                ],
              ),
            ),
    );
  }
}
