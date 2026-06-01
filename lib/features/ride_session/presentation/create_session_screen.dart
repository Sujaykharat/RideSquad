import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ridesquad/core/widgets/custom_button.dart';
import 'package:ridesquad/core/widgets/custom_text_field.dart';
import 'package:ridesquad/features/ride_session/controllers/session_controller.dart';

class CreateSessionScreen extends ConsumerStatefulWidget {
  const CreateSessionScreen({super.key});

  @override
  ConsumerState<CreateSessionScreen> createState() => _CreateSessionScreenState();
}

class _CreateSessionScreenState extends ConsumerState<CreateSessionScreen> {
  final TextEditingController _nameController = TextEditingController();
  String _selectedRideType = 'Motorcycle';

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<String?>>(sessionControllerProvider, (previous, next) {
      next.when(
        data: (sessionId) {
          if (sessionId != null) {
            context.go('/lobby/' + sessionId);
          }
        },
        error: (err, stack) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to create session: ' + err.toString())),
          );
        },
        loading: () {},
      );
    });

    final sessionState = ref.watch(sessionControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('CREATE RIDE')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Session Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            CustomTextField(
              controller: _nameController,
              hintText: 'Ride Name (e.g. Sunday Morning Run)',
            ),
            const SizedBox(height: 24),
            const Text('Ride Type'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).inputDecorationTheme.fillColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedRideType,
                  isExpanded: true,
                  items: ['Motorcycle', 'Bicycle', 'Off-road']
                      .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _selectedRideType = value);
                  },
                ),
              ),
            ),
            const Spacer(),
            CustomButton(
              label: sessionState.isLoading ? 'CREATING...' : 'CREATE SESSION',
              onPressed: sessionState.isLoading
                  ? () {}
                  : () {
                      if (_nameController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter a ride name')),
                        );
                        return;
                      }
                      ref.read(sessionControllerProvider.notifier).createSession(
                            rideName: _nameController.text.trim(),
                            rideType: _selectedRideType,
                          );
                    },
            ),
          ],
        ),
      ),
    );
  }
}
