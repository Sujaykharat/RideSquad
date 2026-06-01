import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ridesquad/core/widgets/custom_button.dart';
import 'package:ridesquad/core/widgets/custom_text_field.dart';
import 'package:ridesquad/features/ride_session/controllers/session_controller.dart';

class JoinSessionScreen extends ConsumerStatefulWidget {
  const JoinSessionScreen({super.key});

  @override
  ConsumerState<JoinSessionScreen> createState() => _JoinSessionScreenState();
}

class _JoinSessionScreenState extends ConsumerState<JoinSessionScreen> {
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<String?>>(sessionControllerProvider, (previous, next) {
      next.whenOrNull(
        data: (sessionId) {
          if (sessionId != null) {
            context.go('/lobby/' + sessionId);
          }
        },
        error: (err, stack) {
          final msg = err.toString().contains('Session not found')
              ? 'Session not found. Please check the code.'
              : 'Failed to join session: ' + err.toString();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: Colors.red),
          );
        },
      );
    });

    final sessionState = ref.watch(sessionControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('JOIN RIDE')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Enter Session Code', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Ask the ride creator for the 6-digit code.', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 32),
            CustomTextField(
              controller: _codeController,
              hintText: 'e.g. 583912',
              keyboardType: TextInputType.number,
            ),
            const Spacer(),
            CustomButton(
              label: sessionState.isLoading ? 'JOINING...' : 'JOIN SESSION',
              onPressed: sessionState.isLoading
                  ? () {}
                  : () {
                      final code = _codeController.text.trim();
                      if (code.length != 6) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter a valid 6-digit code')),
                        );
                        return;
                      }
                      ref.read(sessionControllerProvider.notifier).joinSession(sessionCode: code);
                    },
            ),
          ],
        ),
      ),
    );
  }
}
