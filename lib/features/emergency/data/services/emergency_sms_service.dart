import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import 'dart:developer' as dev;

class EmergencySmsService {
  Future<void> sendSms({
    required List<String> phoneNumbers,
    required String message,
  }) async {
    if (phoneNumbers.isEmpty) return;

    // Use platform specific separators for multiple contacts
    final String separator = Platform.isAndroid ? ';' : ',';
    final String recipients = phoneNumbers.join(separator);
    
    // Construct URI. Note: Body parameter is often finicky in URIs for SMS
    final Uri smsUri = Uri(
      scheme: 'sms',
      path: recipients,
      queryParameters: <String, String>{
        'body': message,
      },
    );

    dev.log('Attempting to launch SMS URI: $smsUri');

    try {
      bool launched = await launchUrl(smsUri);
      if (!launched) {
        // Fallback approach for Android specifically
        final String encodedMsg = Uri.encodeComponent(message);
        final String url = "sms:$recipients?body=$encodedMsg";
        final Uri fallbackUri = Uri.parse(url);
        
        if (await canLaunchUrl(fallbackUri)) {
          await launchUrl(fallbackUri);
        } else {
           throw 'Could not launch SMS application';
        }
      }
    } catch (e) {
      dev.log('Error launching SMS', error: e);
      rethrow;
    }
  }

  Future<void> makeCall(String phoneNumber) async {
    final Uri telUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      await launchUrl(telUri);
    } catch (e) {
      dev.log('Error launching dialer', error: e);
      rethrow;
    }
  }
}
