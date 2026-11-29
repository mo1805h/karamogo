import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_scope.dart';
import 'config.dart';
import 'screens/home_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/repository.dart';
import 'services/voice.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabaseKey,
  );
  final repo = await Repository.load();
  final voice = Voice();
  await voice.init();
  runApp(KaramogoApp(repo: repo, voice: voice));

  // Refresh in the background; the app already works from the local cache.
  repo.refreshLessons();
  repo.sync().then((_) => repo.refreshProgress());
}

class KaramogoApp extends StatelessWidget {
  final Repository repo;
  final Voice voice;

  const KaramogoApp({super.key, required this.repo, required this.voice});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      repo: repo,
      voice: voice,
      child: MaterialApp(
        title: 'Karamogo',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const _Root(),
      ),
    );
  }
}

/// Shows the welcome screen until a child is signed in, then the lessons.
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context);
    return repo.session == null ? const WelcomeScreen() : const HomeScreen();
  }
}
