import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../services/phrases.dart';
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
      AppScope.voiceOf(context).say(text: Phrases.welcome);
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
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
          children: [
            const Center(child: EmojiBadge(emoji: '🧑🏾‍🏫', color: KColors.saffron, size: 132)),
            const SizedBox(height: 18),
            Text('Karamogo', textAlign: TextAlign.center, style: t.headlineLarge),
            const SizedBox(height: 6),
            Text('Ton professeur, dans ta langue.\nLire, compter et découvrir le monde.',
                textAlign: TextAlign.center,
                style: t.bodyLarge?.copyWith(color: KColors.muted)),
            const SizedBox(height: 34),
            Text('Choisis ta langue', style: t.titleLarge),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _languageCard('fr')),
                const SizedBox(width: 12),
                Expanded(child: _languageCard('mos')),
              ],
            ),
            const SizedBox(height: 34),
            Chunky(
              onTap: _busy ? null : _start,
              color: KColors.terracotta,
              padding: const EdgeInsets.symmetric(vertical: 17),
              radius: 18,
              child: _busy
                  ? const Center(
                      child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white)))
                  : const Text('Je commence',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 12),
            Chunky(
              onTap: _busy
                  ? null
                  : () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const CodeScreen())),
              padding: const EdgeInsets.symmetric(vertical: 15),
              radius: 18,
              child: const Text("J'ai déjà un code",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: KColors.indigo)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _languageCard(String code) {
    final selected = _language == code;
    return Chunky(
      onTap: () {
        setState(() => _language = code);
        AppScope.voiceOf(context).say(text: code == 'mos' ? Phrases.welcome : languageName(code), lang: code);
      },
      color: selected ? KColors.tint(KColors.indigo, 0.85) : Colors.white,
      border: selected ? KColors.indigo : null,
      edge: selected ? KColors.indigo : null,
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: Column(
        children: [
          Text(code == 'fr' ? 'Bonjour' : 'Ne y yibeoogo',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: selected ? KColors.indigo : KColors.muted)),
          const SizedBox(height: 4),
          Text(languageName(code),
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: selected ? KColors.indigo : KColors.ink)),
        ],
      ),
    );
  }
}
