import 'dart:developer' as dev;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridesquad/core/theme/app_theme.dart';
import 'package:ridesquad/firebase_options.dart';
import 'package:ridesquad/routes/app_router.dart';
import 'package:ridesquad/features/notifications/services/local_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Initialize Local Notifications
    await LocalNotificationService().init();
    
    dev.log('RideSquad Services Initialized', name: 'App');
  } catch (e, stackTrace) {
    dev.log(
      'Failed to initialize Services',
      error: e,
      stackTrace: stackTrace,
      name: 'Init',
    );
  }

  runApp(
    const ProviderScope(
      child: RideSquadApp(),
    ),
  );
}

class RideSquadApp extends ConsumerWidget {
  const RideSquadApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'RideSquad',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
