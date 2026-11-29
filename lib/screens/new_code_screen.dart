import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../services/phrases.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Shows the child's new 4-digit code so an adult can write it down.
class NewCodeScreen extends StatefulWidget {
  final String code;

  const NewCodeScreen({super.key, required this.code});

  @override
  State<NewCodeScreen> createState() => _NewCodeScreenState();
}

class _NewCodeScreenState extends State<NewCodeScreen> {
  void _speak() => AppScope.voiceOf(context).sayAll([
        Phrases.yourCodeIs,
        ...Phrases.spokenCode(widget.code),
        Phrases.keepCode,
      ], lang: AppScope.read(context).session?.language ?? 'fr');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speak());
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Voici ton code', textAlign: TextAlign.center, style: t.headlineSmall),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: widget.code.split('').map((d) => Container(
                      width: 68,
                      height: 84,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: KColors.orange, width: 3),
                      ),
                      child: Text(d,
                          style: const TextStyle(
                              fontSize: 44, fontWeight: FontWeight.w900, color: KColors.ink)),
                    )).toList(),
              ),
              const SizedBox(height: 20),
              Center(child: ListenButton(onPressed: _speak)),
              const SizedBox(height: 20),
              Text(
                'Demande à un adulte d\'écrire ce code sur ton cahier. '
                'Avec ce code, tu retrouves tes leçons sur n\'importe quel téléphone.',
                textAlign: TextAlign.center,
                style: t.bodyLarge,
              ),
              const Spacer(),
              FilledButton(
                onPressed: () {
                  AppScope.voiceOf(context).stop();
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
                child: const Text("C'est parti !"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
