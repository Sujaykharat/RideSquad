import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridesquad/features/notifications/services/local_notification_service.dart';

final localNotificationServiceProvider = Provider((ref) => LocalNotificationService());
