import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_tts/flutter_tts.dart';

/// Plays what the teacher says, in this order of preference:
/// 1. a recording uploaded for the lesson (for example in Mooré),
/// 2. the natural French voice generated for every sentence of the app
///    (assets/voice/fr, made by tools/generate_voice.py during the build),
/// 3. the phone's own French voice, as a last resort.
class Voice {
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer();
  Set<String> _clips = {};
  int _turn = 0;
  Completer<void>? _interrupt;

  Future<void> init() async {
    try {
      final raw = await rootBundle.loadString('assets/voice/index.json');
      _clips = (jsonDecode(raw) as List).map((e) => e.toString()).toSet();
    } catch (_) {
      _clips = {};
    }
    try {
      await _tts.setLanguage('fr-FR');
      await _tts.setSpeechRate(0.45);
      await _tts.awaitSpeakCompletion(true);
      await _pickFrenchVoice();
    } catch (_) {}
  }

  /// Some browsers (Safari on iPhone) ignore the language and keep an English
  /// voice: choose a French voice explicitly.
  Future<void> _pickFrenchVoice() async {
    final voices = await _tts.getVoices;
    if (voices is! List) return;
    final french = voices
        .whereType<Map>()
        .where((v) => '${v['locale'] ?? v['lang'] ?? ''}'.toLowerCase().startsWith('fr'))
        .toList();
    if (french.isEmpty) return;
    french.sort((a, b) => _score(b).compareTo(_score(a)));
    final v = french.first;
    await _tts.setVoice({
      'name': '${v['name']}',
      'locale': '${v['locale'] ?? v['lang']}',
    });
  }

  int _score(Map v) {
    final locale = '${v['locale'] ?? v['lang'] ?? ''}'.toLowerCase();
    final name = '${v['name'] ?? ''}'.toLowerCase();
    var s = locale.startsWith('fr-fr') ? 2 : 0;
    if (name.contains('premium') || name.contains('enhanced') || name.contains('natural')) s += 3;
    return s;
  }

  static String keyFor(String text) =>
      sha1.convert(utf8.encode(text)).toString().substring(0, 16);

  Future<void> say({required String text, String? audioUrl}) =>
      sayAll([text], audioUrl: audioUrl);

  /// Says the sentences one after the other. A new call cuts the previous one,
  /// so the teacher never talks over herself.
  Future<void> sayAll(List<String> texts, {String? audioUrl}) async {
    await stop();
    final turn = ++_turn;
    if (audioUrl != null && audioUrl.isNotEmpty) {
      try {
        await _playAndWait(UrlSource(audioUrl));
        return;
      } catch (_) {
        if (turn != _turn) return;
      }
    }
    for (final text in texts) {
      if (turn != _turn) return;
      final key = keyFor(text);
      if (_clips.contains(key)) {
        try {
          final finished = await _playAndWait(AssetSource('voice/fr/$key.mp3'));
          if (!finished) return;
          continue;
        } catch (_) {
          if (turn != _turn) return;
        }
      }
      try {
        await _tts.speak(text);
      } catch (_) {}
    }
  }

  /// Returns false if the sound was cut by [stop].
  Future<bool> _playAndWait(Source source) async {
    final interrupt = Completer<void>();
    _interrupt = interrupt;
    final done = _player.onPlayerComplete.first;
    await _player.play(source);
    await Future.any([done, interrupt.future]).timeout(const Duration(seconds: 40));
    return !interrupt.isCompleted;
  }

  Future<void> stop() async {
    _turn++;
    final i = _interrupt;
    if (i != null && !i.isCompleted) i.complete();
    try {
      await _player.stop();
      await _tts.stop();
    } catch (_) {}
  }

  void dispose() {
    _player.dispose();
    _tts.stop();
  }
}

/// Picks the text and recording for the child's language.
/// Mooré text and recordings are added later; until then French is used.
class Spoken {
  final String text;
  final String? audioUrl;
  final bool missingLocalAudio;

  const Spoken(this.text, this.audioUrl, {this.missingLocalAudio = false});

  factory Spoken.pick({
    required String language,
    required String textFr,
    String? textMos,
    String? audioFr,
    String? audioMos,
  }) {
    if (language == 'mos') {
      if (audioMos != null && audioMos.isNotEmpty) {
        return Spoken(textMos ?? textFr, audioMos);
      }
      return Spoken(textFr, audioFr, missingLocalAudio: true);
    }
    return Spoken(textFr, audioFr);
  }
}
