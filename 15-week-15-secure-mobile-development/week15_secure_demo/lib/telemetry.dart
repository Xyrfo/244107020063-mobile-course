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

class SanitizingTelemetry implements BetaTelemetry {
  const SanitizingTelemetry(this._inner);

  final BetaTelemetry _inner;

  @override
  Future<void> logFeedbackSent({required String screenName}) {
    return _inner.logFeedbackSent(screenName: screenName);
  }

  @override
  Future<void> recordNonFatal(Object error, StackTrace stackTrace) {
    return _inner.recordNonFatal(sanitizeTelemetryError(error), stackTrace);
  }
}

class SanitizedTelemetryError implements Exception {
  const SanitizedTelemetryError(this.message);

  final String message;

  @override
  String toString() => message;
}

final _bearerPattern = RegExp(
  r'Bearer\s+[A-Za-z0-9._~+/=-]+',
  caseSensitive: false,
);
final _jwtPattern = RegExp(
  r'\beyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\b',
);
final _keyValuePattern = RegExp(
  r'\b(access[_-]?token|refresh[_-]?token|token|password|secret|api[_-]?key)\b(\s*[:=]\s*)([^\s,;]+)',
  caseSensitive: false,
);
final _emailPattern = RegExp(
  r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b',
);

String redactSensitive(String input) {
  return input
      .replaceAllMapped(_bearerPattern, (_) => 'Bearer [REDACTED]')
      .replaceAllMapped(_jwtPattern, (_) => '[REDACTED_JWT]')
      .replaceAllMapped(_keyValuePattern, (match) => '${match[1]}=[REDACTED]')
      .replaceAll(_emailPattern, '[REDACTED_EMAIL]');
}

Object sanitizeTelemetryError(Object error) {
  return SanitizedTelemetryError(redactSensitive(error.toString()));
}

void installCrashHandlers(FirebaseCrashlytics crashlytics) {
  FlutterError.onError = (details) {
    crashlytics.recordFlutterFatalError(
      FlutterErrorDetails(
        exception: sanitizeTelemetryError(details.exception),
        stack: details.stack,
        library: details.library,
        context: details.context,
      ),
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    crashlytics.recordError(sanitizeTelemetryError(error), stack, fatal: true);
    return true;
  };
}
