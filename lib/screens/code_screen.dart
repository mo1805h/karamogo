import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../services/phrases.dart';
import '../theme.dart';

/// Big number pad to type an existing 4-digit code.
class CodeScreen extends StatefulWidget {
  const CodeScreen({super.key});

  @override
  State<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends State<CodeScreen> {
  String _code = '';
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => AppScope.voiceOf(context).say(text: Phrases.typeCode));
  }

  void _tap(String d) {
    if (_busy || _code.length >= 4) return;
    setState(() {
      _code += d;
      _error = null;
    });
    if (_code.length == 4) _submit();
  }

  void _erase() {
    if (_busy || _code.isEmpty) return;
    setState(() => _code = _code.substring(0, _code.length - 1));
  }

  Future<void> _submit() async {
    final repo = AppScope.read(context);
    final voice = AppScope.voiceOf(context);
    final nav = Navigator.of(context);
    setState(() => _busy = true);
    try {
      final session = await repo.login(_code);
      if (session == null) {
        if (!mounted) return;
        setState(() {
          _error = 'Ce code n\'existe pas. Vérifie et réessaie.';
          _code = '';
        });
        voice.say(text: Phrases.unknownCode);
      } else {
        voice.say(text: Phrases.welcomeBack);
        nav.popUntil((r) => r.isFirst);
        return;
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Pas de connexion internet. Réessaie.';
        _code = '';
      });
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Mon code')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            children: [
              Text('Tape ton code', style: t.headlineSmall),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  final filled = i < _code.length;
                  return Container(
                    width: 60,
                    height: 72,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: filled ? KColors.orange : Colors.black26, width: 3),
                    ),
                    child: Text(filled ? _code[i] : '',
                        style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900)),
                  );
                }),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 28,
                child: _busy
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator())
                    : Text(_error ?? '',
                        style: const TextStyle(color: KColors.red, fontSize: 16)),
              ),
              const Spacer(),
              _pad(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pad() {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', '<'],
    ];
    return Column(
      children: rows
          .map((r) => Row(
                children: r.map((k) {
                  if (k.isEmpty) return const Expanded(child: SizedBox(height: 76));
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: SizedBox(
                        height: 72,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: k == '<' ? KColors.sand : Colors.white,
                            foregroundColor: KColors.ink,
                            side: const BorderSide(color: Colors.black12),
                          ),
                          onPressed: () => k == '<' ? _erase() : _tap(k),
                          child: k == '<'
                              ? const Icon(Icons.backspace_rounded, size: 28)
                              : Text(k, style: const TextStyle(fontSize: 30)),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ))
          .toList(),
    );
  }
}
