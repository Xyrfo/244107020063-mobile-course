import 'package:material_ui/material_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CI Demo Week 13',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const CiDemoPage(),
    );
  }
}

class CiDemoPage extends StatefulWidget {
  const CiDemoPage({super.key});

  @override
  State<CiDemoPage> createState() => _CiDemoPageState();
}

class _CiDemoPageState extends State<CiDemoPage> {
  int _counter = 0;

  void _increment() {
    setState(() => _counter++);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CI/CD Demo')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Pipeline: format → analyze → test → APK/AAB'),
            const SizedBox(height: 12),
            Text(
              'Build count: $_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _increment,
              child: const Text('Tambah hitungan'),
            ),
          ],
        ),
      ),
    );
  }
}
