import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'services/background_music.dart';
import 'services/online_service.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load(); // reads saved progress and settings from the device
  if (SupabaseConfig.configured) {
    await Supabase.initialize(
        url: SupabaseConfig.url, anonKey: SupabaseConfig.anonKey);
    await OnlineService.I.restore();
  }
  runApp(AppScope(state: state, child: const AccelLabApp()));
}

class AccelLabApp extends StatefulWidget {
  const AccelLabApp({super.key});

  @override
  State<AccelLabApp> createState() => _AccelLabAppState();
}

class _AccelLabAppState extends State<AccelLabApp> {
  bool? _musicEnabled;

  @override
  void initState() {
    super.initState();
    BackgroundMusic.instance.attach();
    BackgroundMusic.instance.init();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = AppScope.of(context).sound;
    if (_musicEnabled == enabled) return;
    _musicEnabled = enabled;
    BackgroundMusic.instance.setEnabled(enabled);
  }

  @override
  void dispose() {
    BackgroundMusic.instance.detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return MaterialApp(
      title: 'AccelLab',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(s.textScale)),
        child: child!,
      ),
      home: const SplashScreen(),
    );
  }
}
