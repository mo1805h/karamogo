import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'code_screen.dart';
import 'new_code_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  String _language = 'fr';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppScope.voiceOf(context).say(
          text: 'Bonjour ! Je suis Karamogo, ton professeur. Choisis ta langue.');
    });
  }

  Future<void> _start() async {
    final repo = AppScope.read(context);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final session = await repo.register(_language);
      nav.push(MaterialPageRoute(builder: (_) => NewCodeScreen(code: session.code)));
    } catch (e) {
      messenger.showSnackBar(const SnackBar(
        content: Text('Pas de connexion internet. Réessaie.', style: TextStyle(fontSize: 16)),
      ));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          children: [
            const Text('🧑🏾‍🏫', textAlign: TextAlign.center, style: TextStyle(fontSize: 84)),
            const SizedBox(height: 8),
            Text('Karamogo', textAlign: TextAlign.center, style: t.headlineLarge),
            const SizedBox(height: 4),
            Text('Ton professeur, dans ta langue',
                textAlign: TextAlign.center, style: t.bodyLarge),
            const SizedBox(height: 36),
            Text('Choisis ta langue', style: t.titleLarge),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _languageCard('fr')),
                const SizedBox(width: 12),
                Expanded(child: _languageCard('mos')),
              ],
            ),
            const SizedBox(height: 36),
            FilledButton.icon(
              onPressed: _busy ? null : _start,
              icon: _busy
                  ? const SizedBox(
                      width: 22, height: 22,
                      child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
                  : const Icon(Icons.play_arrow_rounded, size: 30),
              label: const Text('Je commence'),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const CodeScreen())),
              icon: const Icon(Icons.pin_rounded),
              label: const Text("J'ai déjà un code"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _languageCard(String code) {
    final selected = _language == code;
    return Material(
      color: selected ? KColors.orange : Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          setState(() => _language = code);
          AppScope.voiceOf(context).say(text: languageName(code));
        },
        child: Container(
          height: 96,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? KColors.orange : Colors.black26, width: 2),
          ),
          child: Text(
            languageName(code),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : KColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
