import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Plays what the teacher says.
///
/// If a recorded audio file exists for the child's language (for example a
/// Mooré recording uploaded to the `audio` bucket), it is played. Otherwise the
/// phone's own French voice reads the text (free and works offline).
class Voice {
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    _ready = true;
    try {
      await _tts.setLanguage('fr-FR');
      await _tts.setSpeechRate(0.42); // slow and clear for children
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(true);
    } catch (_) {
      // No French voice installed: the text stays visible on screen.
    }
  }

  /// [audioUrl] wins over [text] when it is not null.
  Future<void> say({required String text, String? audioUrl}) async {
    await stop();
    if (audioUrl != null && audioUrl.isNotEmpty) {
      try {
        await _player.play(UrlSource(audioUrl));
        return;
      } catch (_) {
        // Offline or bad file: fall back to the phone's voice.
      }
    }
    await _init();
    try {
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> stop() async {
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
