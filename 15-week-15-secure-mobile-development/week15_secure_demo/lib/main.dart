import 'dart:convert';
import 'dart:math';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'telemetry.dart';
import 'token_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  installCrashHandlers(FirebaseCrashlytics.instance);
  runApp(
    MyApp(
      telemetry: const SanitizingTelemetry(FirebaseBetaTelemetry()),
      tokenStore: SecureTokenStore(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.telemetry, required this.tokenStore});

  final BetaTelemetry telemetry;
  final TokenStore tokenStore;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Secure Demo Week 15',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: SecureDemoPage(telemetry: telemetry, tokenStore: tokenStore),
    );
  }
}

class SecureDemoPage extends StatefulWidget {
  const SecureDemoPage({
    super.key,
    required this.telemetry,
    required this.tokenStore,
  });

  final BetaTelemetry telemetry;
  final TokenStore tokenStore;

  @override
  State<SecureDemoPage> createState() => _SecureDemoPageState();
}

class _SecureDemoPageState extends State<SecureDemoPage> {
  static const _rawSensitiveError =
      'Permintaan gagal untuk uji@example.com dengan Authorization: '
      'Bearer demo-rahasia-123';

  int _counter = 0;
  int _feedbackSent = 0;
  bool? _hasSession;
  String? _redactionPreview;

  @override
  void initState() {
    super.initState();
    _refreshSessionStatus();
  }

  Future<void> _refreshSessionStatus() async {
    try {
      final access = await widget.tokenStore.readAccess();
      if (!mounted) return;
      setState(() => _hasSession = access != null);
    } catch (_) {
      if (!mounted) return;
      setState(() => _hasSession = false);
    }
  }

  String _createDemoToken(String kind) {
    final random = Random.secure();
    final bytes = List<int>.generate(18, (_) => random.nextInt(256));
    return 'demo-$kind-${base64Url.encode(bytes)}';
  }

  Future<void> _startDemoSession() async {
    try {
      await widget.tokenStore.save(
        _createDemoToken('access'),
        _createDemoToken('refresh'),
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage('Gagal menyimpan token demo');
      return;
    }
    if (!mounted) return;
    setState(() => _hasSession = true);
    _showMessage('Token demo disimpan di secure storage');
  }

  Future<void> _logout() async {
    try {
      await widget.tokenStore.clear();
    } catch (_) {
      if (!mounted) return;
      _showMessage('Gagal menghapus sesi demo');
      return;
    }
    if (!mounted) return;
    setState(() => _hasSession = false);
    _showMessage('Sesi demo dihapus dari secure storage');
  }

  void _increment() {
    setState(() => _counter++);
  }

  Future<void> _sendBetaFeedback() async {
    try {
      await widget.telemetry.logFeedbackSent(screenName: 'home');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Gagal mencatat event beta_feedback_sent');
      return;
    }
    if (!mounted) return;
    setState(() => _feedbackSent++);
    _showMessage('Event beta_feedback_sent terkirim');
  }

  Future<void> _sendTestError() async {
    try {
      await widget.telemetry.recordNonFatal(
        StateError('Uji error non-fatal Week 15'),
        StackTrace.current,
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage('Gagal mengirim error non-fatal');
      return;
    }
    if (!mounted) return;
    _showMessage('Error non-fatal buatan dikirim ke Crashlytics');
  }

  Future<void> _sendRedactedTestError() async {
    try {
      await widget.telemetry.recordNonFatal(
        StateError(_rawSensitiveError),
        StackTrace.current,
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage('Gagal mengirim error uji redaksi');
      return;
    }
    if (!mounted) return;
    setState(() {
      _redactionPreview = redactSensitive(_rawSensitiveError);
    });
    _showMessage('Error uji terkirim dengan data sensitif tersamarkan');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Secure Demo Week 15')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Kandidat aman 1.4.0 (18)'),
          const SizedBox(height: 12),
          Text(
            'Build count: $_counter',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Text('Feedback terkirim: $_feedbackSent'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _increment,
            child: const Text('Tambah hitungan'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _sendBetaFeedback,
            child: const Text('Kirim umpan balik beta'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _sendTestError,
            child: const Text('Uji error non-fatal'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _sendRedactedTestError,
            child: const Text('Uji redaksi log sensitif'),
          ),
          if (_redactionPreview != null) ...[
            const SizedBox(height: 8),
            Text('Pratinjau redaksi: $_redactionPreview'),
          ],
          const Divider(height: 32),
          Text(
            'Sesi demo aman',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(switch (_hasSession) {
            true => 'Status sesi: aktif',
            false => 'Status sesi: tidak ada',
            null => 'Status sesi: memeriksa...',
          }),
          const Text('Nilai token tidak ditampilkan di layar maupun log.'),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _hasSession == false ? _startDemoSession : null,
            child: const Text('Masuk sesi demo'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _hasSession == true ? _logout : null,
            child: const Text('Logout dan hapus token'),
          ),
        ],
      ),
    );
  }
}
