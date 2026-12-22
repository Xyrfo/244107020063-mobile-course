import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'telemetry.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  installCrashHandlers(FirebaseCrashlytics.instance);
  runApp(const MyApp(telemetry: FirebaseBetaTelemetry()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.telemetry});

  final BetaTelemetry telemetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beta Demo Week 14',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: BetaDemoPage(telemetry: telemetry),
    );
  }
}

class BetaDemoPage extends StatefulWidget {
  const BetaDemoPage({super.key, required this.telemetry});

  final BetaTelemetry telemetry;

  @override
  State<BetaDemoPage> createState() => _BetaDemoPageState();
}

class _BetaDemoPageState extends State<BetaDemoPage> {
  int _counter = 0;
  int _feedbackSent = 0;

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
        StateError('Uji error non-fatal Week 14'),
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

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beta Demo Week 14')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Kandidat beta 1.3.0 (17)'),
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
            ],
          ),
        ),
      ),
    );
  }
}
