import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
Future<void> _bgHandler(RemoteMessage m) async {
  debugPrint('BG message: ${m.messageId}');
}

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  Future<void> init() async {
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(alert: true, badge: true, sound: true);
    FirebaseMessaging.onBackgroundMessage(_bgHandler);
  }

  Future<String?> getToken() => FirebaseMessaging.instance.getToken();

  Stream<String> tokenStream() => FirebaseMessaging.instance.onTokenRefresh;
}
