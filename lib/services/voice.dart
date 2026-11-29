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
  Set<String> _mosClips = {};
  Map<String, String> _mosText = {};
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
      final raw = await rootBundle.loadString('assets/voice/index_mos.json');
      _mosClips = (jsonDecode(raw) as List).map((e) => e.toString()).toSet();
      final txt = await rootBundle.loadString('assets/voice/mos_text.json');
      _mosText = (jsonDecode(txt) as Map).map((k, v) => MapEntry('$k', '$v'));
    } catch (_) {
      _mosClips = {};
      _mosText = {};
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

  /// Mooré translation of a French sentence of the app, if there is one.
  String? mooreText(String french) => _mosText[keyFor(french)];

  /// True if a Mooré recording exists for this French sentence.
  bool hasMoore(String french) => _mosClips.contains(keyFor(french));

  Future<void> say({required String text, String? audioUrl, String lang = 'fr'}) =>
      sayAll([text], audioUrl: audioUrl, lang: lang);

  /// Says the sentences one after the other. A new call cuts the previous one,
  /// so the teacher never talks over herself.
  /// [texts] are always the French sentences: with [lang] 'mos', their Mooré
  /// recordings are played when they exist.
  Future<void> sayAll(List<String> texts, {String? audioUrl, String lang = 'fr'}) async {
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
      if (lang == 'mos' && _mosClips.contains(key)) {
        try {
          final finished = await _playAndWait(AssetSource('voice/mos/$key.mp3'));
          if (!finished) return;
          continue;
        } catch (_) {
          if (turn != _turn) return;
        }
      }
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
    bool bundledMoore = false,
  }) {
    if (language == 'mos') {
      if (audioMos != null && audioMos.isNotEmpty) {
        return Spoken(textFr, audioMos);
      }
      // textFr is kept: the voice looks up its bundled Mooré recording.
      return Spoken(textFr, null, missingLocalAudio: !bundledMoore);
    }
    return Spoken(textFr, audioFr);
  }
}
