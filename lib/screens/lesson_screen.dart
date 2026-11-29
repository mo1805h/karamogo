import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models.dart';
import '../services/voice.dart';
import '../theme.dart';
import '../widgets/common.dart';

enum _Stage { intro, exercise, done }

/// One lesson: a spoken introduction, then the exercises, then the stars.
///
/// Adaptive rule (V1): a wrong answer shows the right one, and the same
/// exercise comes back once at the end of the lesson. The score only counts
/// answers found on the first try.
class LessonScreen extends StatefulWidget {
  final Lesson lesson;

  const LessonScreen({super.key, required this.lesson});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  static const _praise = ['Bravo !', 'Très bien !', 'Super !', 'Excellent !', 'Bien joué !'];
  final _random = Random();

  _Stage _stage = _Stage.intro;
  late List<Exercise> _queue;
  int _pos = 0;
  final Set<String> _answeredOnce = {};
  final Set<String> _firstTryRight = {};
  final Set<String> _requeued = {};
  String? _chosen;
  bool? _lastCorrect;
  int _stars = 0;
  Timer? _timer;

  late Voice _voice;
  String get _language => AppScope.read(context).session?.language ?? 'fr';
  Exercise get _current => _queue[_pos];

  @override
  void initState() {
    super.initState();
    _queue = [...widget.lesson.exercises];
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakIntro());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _voice = AppScope.voiceOf(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _voice.stop();
    super.dispose();
  }

  Spoken _introSpoken() => Spoken.pick(
        language: _language,
        textFr: '${widget.lesson.titleFr}. ${widget.lesson.introFr}',
        textMos: widget.lesson.introMos,
        audioFr: widget.lesson.audioIntroFr,
        audioMos: widget.lesson.audioIntroMos,
      );

  Spoken _promptSpoken(Exercise e) => Spoken.pick(
        language: _language,
        textFr: e.promptFr,
        textMos: e.promptMos,
        audioFr: e.audioPromptFr,
        audioMos: e.audioPromptMos,
      );

  void _speakIntro() {
    final s = _introSpoken();
    _voice.say(text: s.text, audioUrl: s.audioUrl);
  }

  void _speakPrompt() {
    final s = _promptSpoken(_current);
    _voice.say(text: s.text, audioUrl: s.audioUrl);
  }

  void _begin() {
    setState(() => _stage = _Stage.exercise);
    _speakPrompt();
  }

  void _answer(String option) {
    if (_lastCorrect != null) return;
    final e = _current;
    final correct = option == e.answer;
    AppScope.read(context).recordAttempt(e.id, option);

    if (!_answeredOnce.contains(e.id)) {
      _answeredOnce.add(e.id);
      if (correct) _firstTryRight.add(e.id);
    }
    if (!correct && !_requeued.contains(e.id)) {
      _requeued.add(e.id);
      _queue.add(e); // comes back once at the end
    }

    setState(() {
      _chosen = option;
      _lastCorrect = correct;
    });

    if (correct) {
      _voice.say(text: _praise[_random.nextInt(_praise.length)]);
      _timer = Timer(const Duration(milliseconds: 1400), _next);
    } else {
      _voice.say(text: 'Ce n\'est pas ça. La bonne réponse est : ${e.answer}.');
    }
  }

  void _next() {
    _timer?.cancel();
    if (!mounted) return;
    if (_pos + 1 >= _queue.length) {
      _finish();
      return;
    }
    setState(() {
      _pos++;
      _chosen = null;
      _lastCorrect = null;
    });
    _speakPrompt();
  }

  void _finish() {
    final repo = AppScope.read(context);
    final total = widget.lesson.exercises.length;
    final score = total == 0 ? 0 : (_firstTryRight.length * 100) ~/ total;
    final stars = repo.completeLesson(widget.lesson.id, score);
    repo.sync();
    setState(() {
      _stage = _Stage.done;
      _stars = stars;
    });
    _voice.say(text: _doneMessage(stars));
  }

  String _doneMessage(int stars) => switch (stars) {
        3 => 'Magnifique ! Trois étoiles ! Tu es un champion.',
        2 => 'Très bien ! Deux étoiles. Continue comme ça !',
        1 => 'Bien ! Une étoile. Tu peux recommencer pour en gagner plus.',
        _ => 'Ce n\'est pas grave, on apprend en essayant. Recommence la leçon !',
      };

  void _restart() {
    setState(() {
      _stage = _Stage.intro;
      _queue = [...widget.lesson.exercises];
      _pos = 0;
      _answeredOnce.clear();
      _firstTryRight.clear();
      _requeued.clear();
      _chosen = null;
      _lastCorrect = null;
    });
    _speakIntro();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson.titleFr)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: switch (_stage) {
            _Stage.intro => _intro(),
            _Stage.exercise => _exercise(),
            _Stage.done => _done(),
          },
        ),
      ),
    );
  }

  Widget _intro() {
    final t = Theme.of(context).textTheme;
    final spoken = _introSpoken();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              const SizedBox(height: 12),
              Text(widget.lesson.emoji ?? '⭐',
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 80)),
              const SizedBox(height: 12),
              Text(widget.lesson.titleFr, textAlign: TextAlign.center, style: t.headlineSmall),
              const SizedBox(height: 16),
              Text(widget.lesson.introFr, textAlign: TextAlign.center, style: t.bodyLarge),
              const SizedBox(height: 20),
              Center(child: ListenButton(onPressed: _speakIntro, size: 64)),
              if (spoken.missingLocalAudio) ...[
                const SizedBox(height: 12),
                const Center(child: MissingAudioNote()),
              ],
            ],
          ),
        ),
        FilledButton(onPressed: _begin, child: const Text('Commencer')),
      ],
    );
  }

  Widget _exercise() {
    final e = _current;
    final t = Theme.of(context).textTheme;
    final spoken = _promptSpoken(e);
    final isWord = e.kind == 'choose_word';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (_pos + (_lastCorrect == null ? 0 : 1)) / _queue.length,
            minHeight: 12,
            backgroundColor: KColors.sand,
            color: KColors.green,
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            ListenButton(onPressed: _speakPrompt),
            const SizedBox(width: 14),
            Expanded(child: Text(e.promptFr, style: t.titleLarge)),
          ],
        ),
        if (spoken.missingLocalAudio) ...[
          const SizedBox(height: 8),
          const Align(alignment: Alignment.centerLeft, child: MissingAudioNote()),
        ],
        const SizedBox(height: 16),
        if (e.display != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              e.display!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: e.kind == 'count_objects' ? 40 : 52,
                fontWeight: FontWeight.w900,
                letterSpacing: e.kind == 'count_objects' ? 6 : 0,
                height: 1.3,
              ),
            ),
          ),
        const SizedBox(height: 16),
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: isWord ? 1.6 : 1.25,
            children: e.options.map((o) => _option(o, e.answer)).toList(),
          ),
        ),
        if (_lastCorrect == false) ...[
          Text('La bonne réponse est : ${e.answer}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: KColors.green)),
          const SizedBox(height: 10),
          FilledButton(onPressed: _next, child: const Text('Continuer')),
        ],
      ],
    );
  }

  Widget _option(String option, String answer) {
    Color bg = Colors.white;
    Color fg = KColors.ink;
    Color border = Colors.black12;
    if (_lastCorrect != null) {
      if (option == answer) {
        bg = KColors.green;
        fg = Colors.white;
        border = KColors.green;
      } else if (option == _chosen) {
        bg = KColors.red;
        fg = Colors.white;
        border = KColors.red;
      }
    }
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => _answer(option),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: border, width: 2),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Text(option,
                  style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: fg)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _done() {
    final t = Theme.of(context).textTheme;
    final total = widget.lesson.exercises.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        Center(child: StarsRow(count: _stars, size: 72)),
        const SizedBox(height: 20),
        Text(_doneMessage(_stars), textAlign: TextAlign.center, style: t.headlineSmall),
        const SizedBox(height: 12),
        Text('Tu as trouvé ${_firstTryRight.length} réponses sur $total du premier coup.',
            textAlign: TextAlign.center, style: t.bodyLarge),
        const Spacer(),
        OutlinedButton(onPressed: _restart, child: const Text('Recommencer')),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Retour aux leçons'),
        ),
      ],
    );
  }
}
