import 'package:week15_secure_demo/telemetry.dart';
import 'package:week15_secure_demo/token_store.dart';

class FakeTelemetry implements BetaTelemetry {
  final List<String> events = [];
  final List<Object> errors = [];

  @override
  Future<void> logFeedbackSent({required String screenName}) async {
    events.add('beta_feedback_sent:$screenName');
  }

  @override
  Future<void> recordNonFatal(Object error, StackTrace stackTrace) async {
    errors.add(error);
  }
}

class FakeTokenStore implements TokenStore {
  String? _access;
  String? _refresh;

  String? get savedRefresh => _refresh;

  @override
  Future<void> save(String access, String refresh) async {
    _access = access;
    _refresh = refresh;
  }

  @override
  Future<String?> readAccess() async => _access;

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
  }
}

class FailingTokenStore implements TokenStore {
  @override
  Future<void> save(String access, String refresh) async {
    throw StateError('secure storage gagal');
  }

  @override
  Future<String?> readAccess() async {
    throw StateError('secure storage gagal');
  }

  @override
  Future<void> clear() async {
    throw StateError('secure storage gagal');
  }
}
