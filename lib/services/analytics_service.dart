import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AnalyticsService {
  final FirebaseAnalytics _a = FirebaseAnalytics.instance;
  Future<void> logEvent(String name, [Map<String, Object>? params]) =>
      _a.logEvent(name: name, parameters: params);
  Future<void> setUser(String? uid) => _a.setUserId(id: uid);
}

final analyticsProvider = Provider<AnalyticsService>((_) => AnalyticsService());
