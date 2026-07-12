import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'firebase_options.dart';
import 'app.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    debugPrint('Firebase initialized successfully');
  } catch (e, st) {
    debugPrint('Firebase initialization failed: $e\n$st');
    // Continue without Firebase for development
  }

  try {
    await Hive.initFlutter();
    debugPrint('Hive initialized successfully');
  } catch (e, st) {
    debugPrint('Hive initialization failed: $e\n$st');
  }

  if (!kIsWeb) {
    try {
      await NotificationService.instance.init();
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
    } catch (e, st) {
      debugPrint('Notification service initialization failed: $e\n$st');
    }
  }

  runApp(const ProviderScope(child: AluInternshipApp()));
}
