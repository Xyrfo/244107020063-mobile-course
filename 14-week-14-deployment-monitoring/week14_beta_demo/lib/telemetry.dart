import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

abstract interface class BetaTelemetry {
  Future<void> logFeedbackSent({required String screenName});

  Future<void> recordNonFatal(Object error, StackTrace stackTrace);
}

class FirebaseBetaTelemetry implements BetaTelemetry {
  const FirebaseBetaTelemetry({this.analytics, this.crashlytics});

  final FirebaseAnalytics? analytics;
  final FirebaseCrashlytics? crashlytics;

  @override
  Future<void> logFeedbackSent({required String screenName}) {
    return (analytics ?? FirebaseAnalytics.instance).logEvent(
      name: 'beta_feedback_sent',
      parameters: {'screen_name': screenName},
    );
  }

  @override
  Future<void> recordNonFatal(Object error, StackTrace stackTrace) {
    return (crashlytics ?? FirebaseCrashlytics.instance).recordError(
      error,
      stackTrace,
      fatal: false,
      reason: 'beta_telemetry_test',
    );
  }
}

void installCrashHandlers(FirebaseCrashlytics crashlytics) {
  FlutterError.onError = crashlytics.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    crashlytics.recordError(error, stack, fatal: true);
    return true;
  };
}
