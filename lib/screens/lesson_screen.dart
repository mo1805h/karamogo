import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../models.dart';
import '../services/phrases.dart';
import '../services/voice.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/confetti.dart';

enum _Stage { intro, exercise, done }

/// One lesson: a spoken introduction, then the exercises, then the stars.
///
/// Adaptive rule: a wrong answer shows the right one, and the same exercise
/// comes back once at the end of the lesson. The score only counts answers
/// found on the first try.
class LessonScreen extends StatefulWidget {
  final Lesson lesson;

  const LessonScreen({super.key, required this.lesson});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final _random = Random();

  _Stage _stage = _Stage.intro;
  late List<Exercise> _queue;
  int _pos = 0;
  final Set<String> _answeredOnce = {};
  final Set<String> _firstTryRight = {};
  final Set<String> _requeued = {};
  String? _chosen;
  final List<int> _picked = []; // tiles chosen in a writing exercise
  bool? _lastCorrect;
  String _praise = '';
  int _stars = 0;
  Timer? _timer;
  late Voice _voice;

  Subject get _subject => Subject.of(widget.lesson.subject);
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
        textFr: Phrases.lessonIntro(widget.lesson.titleFr, widget.lesson.introFr),
        textMos: widget.lesson.introMos,
        audioFr: widget.lesson.audioIntroFr,
        audioMos: widget.lesson.audioIntroMos,
        bundledMoore: _voice.hasMoore(Phrases.lessonIntro(widget.lesson.titleFr, widget.lesson.introFr)),
      );

  Spoken _promptSpoken(Exercise e) => Spoken.pick(
        language: _language,
        textFr: e.promptFr,
        textMos: e.promptMos,
        audioFr: e.audioPromptFr,
        audioMos: e.audioPromptMos,
        bundledMoore: _voice.hasMoore(e.promptFr),
      );

  void _speakIntro() {
    final s = _introSpoken();
    _voice.say(text: s.text, audioUrl: s.audioUrl, lang: _language);
  }

  void _speakPrompt() {
    final s = _promptSpoken(_current);
    _voice.say(text: s.text, audioUrl: s.audioUrl, lang: _language);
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
      _praise = Phrases.praise[_random.nextInt(Phrases.praise.length)];
    });

    if (correct) {
      HapticFeedback.lightImpact();
      _voice.say(text: _praise, lang: _language);
      _timer = Timer(const Duration(milliseconds: 1500), _next);
    } else {
      HapticFeedback.mediumImpact();
      _voice.say(text: Phrases.wrongAnswer(e.answer), lang: _language);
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
      _picked.clear();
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
    _voice.say(text: _doneMessage(stars), lang: _language);
  }

  String _doneMessage(int stars) => switch (stars) {
        3 => Phrases.done3,
        2 => Phrases.done2,
        1 => Phrases.done1,
        _ => Phrases.done0,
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
      _picked.clear();
    });
    _speakIntro();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: switch (_stage) {
          _Stage.intro => _intro(),
          _Stage.exercise => _exercise(),
          _Stage.done => _done(),
        },
      ),
    );
  }

  Widget _topBar({double? progress}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 20, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Quitter la leçon',
            icon: const Icon(Icons.close_rounded, size: 30, color: KColors.muted),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: progress == null
                ? Text(_subject.title.toUpperCase(),
                    style: TextStyle(
                        color: _subject.color,
                        fontSize: 14,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w900))
                : KProgress(value: progress, color: _subject.color, height: 16),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ intro

  Widget _intro() {
    final t = Theme.of(context).textTheme;
    final spoken = _introSpoken();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _topBar(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            children: [
              Center(child: EmojiBadge(emoji: widget.lesson.emoji ?? _subject.emoji, color: _subject.color, size: 120)),
              const SizedBox(height: 20),
              Text(widget.lesson.titleFr, textAlign: TextAlign.center, style: t.headlineMedium),
              const SizedBox(height: 6),
              Text('${widget.lesson.exercises.length} exercices · Niveau ${widget.lesson.level}',
                  textAlign: TextAlign.center,
                  style: t.bodyMedium?.copyWith(color: KColors.muted)),
              const SizedBox(height: 22),
              Chunky(
                padding: const EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListenButton(onPressed: _speakIntro, size: 52),
                    const SizedBox(width: 14),
                    Expanded(
                        child: _bilingual(widget.lesson.introFr, t.bodyLarge,
                            lookup: Phrases.lessonIntro(widget.lesson.titleFr, widget.lesson.introFr))),
                  ],
                ),
              ),
              if (spoken.missingLocalAudio) ...[
                const SizedBox(height: 12),
                const Center(child: MissingAudioNote()),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: _bigButton('C\'est parti !', _subject.color, _begin),
        ),
      ],
    );
  }

  Widget _bigButton(String label, Color color, VoidCallback onTap) {
    return Chunky(
      onTap: onTap,
      color: color,
      padding: const EdgeInsets.symmetric(vertical: 16),
      radius: 18,
      child: Text(label,
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: Colors.white, fontSize: 20, letterSpacing: 0.4, fontWeight: FontWeight.w900)),
    );
  }

  // ------------------------------------------------------------------ exercise

  Widget _exercise() {
    final e = _current;
    final t = Theme.of(context).textTheme;
    final spoken = _promptSpoken(e);
    final longOptions = e.options.any((o) => o.runes.length > 9);
    final done = _pos + (_lastCorrect == null ? 0 : 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _topBar(progress: done / _queue.length),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            children: [
              if (_requeued.contains(e.id) && _answeredOnce.contains(e.id) && _lastCorrect == null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text('ON RÉESSAIE',
                      style: TextStyle(
                          color: KColors.saffron, fontWeight: FontWeight.w900, letterSpacing: 1)),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ListenButton(onPressed: _speakPrompt, size: 52, color: _subject.color),
                  const SizedBox(width: 14),
                  Expanded(child: _bilingual(e.promptFr, t.titleLarge)),
                ],
              ),
              if (spoken.missingLocalAudio) ...[
                const SizedBox(height: 8),
                const Align(alignment: Alignment.centerLeft, child: MissingAudioNote()),
              ],
              const SizedBox(height: 18),
              if (e.display != null) ...[
                _displayCard(e),
                const SizedBox(height: 18),
              ],
              if (_isBuild(e))
                _builder(e)
              else if (longOptions)
                ...e.options.map((o) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _option(o, e.answer, long: true),
                    ))
              else
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: e.options.length == 2 ? 1.1 : 1.45,
                  children: e.options.map((o) => _option(o, e.answer)).toList(),
                ),
            ],
          ),
        ),
        _feedbackPanel(e),
      ],
    );
  }

  /// Shows the Mooré translation first when the child learns in Mooré,
  /// with the French sentence underneath.
  Widget _bilingual(String french, TextStyle? style,
      {TextAlign align = TextAlign.start, String? lookup}) {
    final mos = _language == 'mos' ? _voice.mooreText(lookup ?? french) : null;
    if (mos == null) return Text(french, style: style, textAlign: align);
    return Column(
      crossAxisAlignment: align == TextAlign.center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(mos, style: style, textAlign: align),
        const SizedBox(height: 4),
        Text(french,
            textAlign: align,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: KColors.muted)),
      ],
    );
  }

  bool _isBuild(Exercise e) => e.kind == 'build_word' || e.kind == 'build_sentence';

  int _pieces(Exercise e) =>
      e.kind == 'build_word' ? e.answer.runes.length : e.answer.split(' ').length;

  String _assembled(Exercise e) =>
      _picked.map((i) => e.options[i]).join(e.kind == 'build_word' ? '' : ' ');

  /// Writing exercise: the child taps letters (or words) in order to write
  /// the answer. Tapping a placed tile sends it back.
  Widget _builder(Exercise e) {
    final word = e.kind == 'build_word';
    final full = _picked.length == _pieces(e);
    final locked = _lastCorrect != null;
    final lineColor = !locked
        ? KColors.line
        : (_lastCorrect == true ? KColors.leaf : KColors.red);

    Widget tile(String text, {VoidCallback? onTap, bool ghost = false, Color? face}) {
      final t = Text(text,
          style: TextStyle(
              fontSize: word ? 30 : 20,
              fontWeight: FontWeight.w900,
              color: ghost ? Colors.transparent : KColors.ink));
      return Chunky(
        onTap: ghost || locked ? null : onTap,
        color: ghost ? KColors.sand : (face ?? Colors.white),
        edge: ghost ? KColors.sand : null,
        border: ghost ? KColors.sand : null,
        radius: 14,
        depth: ghost ? 0 : 4,
        padding: EdgeInsets.symmetric(horizontal: word ? 16 : 14, vertical: word ? 8 : 10),
        child: t,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 84),
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: lineColor, width: 2),
          ),
          child: _picked.isEmpty
              ? Center(
                  child: Text(word ? 'Touche les lettres dans l\'ordre' : 'Touche les mots dans l\'ordre',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: KColors.muted)),
                )
              : Wrap(
                  alignment: WrapAlignment.center,
                  spacing: word ? 6 : 8,
                  runSpacing: 8,
                  children: [
                    for (var k = 0; k < _picked.length; k++)
                      tile(e.options[_picked[k]],
                          face: KColors.tint(_subject.color, 0.85),
                          onTap: () => setState(() => _picked.removeAt(k))),
                  ],
                ),
        ),
        const SizedBox(height: 22),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < e.options.length; i++)
              tile(e.options[i],
                  ghost: _picked.contains(i),
                  onTap: () {
                    if (_picked.length >= _pieces(e)) return;
                    setState(() => _picked.add(i));
                  }),
          ],
        ),
        const SizedBox(height: 22),
        if (!locked)
          Opacity(
            opacity: full ? 1 : 0.45,
            child: _bigButton('Vérifier', _subject.color, () {
              if (full) _answer(_assembled(e));
            }),
          ),
      ],
    );
  }

  Widget _displayCard(Exercise e) {
    final isSentence = e.kind == 'read_sentence';
    final isObjects = RegExp(r'^[^\w\s]+(\s*\+\s*[^\w\s]+)?$', unicode: true).hasMatch(e.display!.trim());
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: isSentence ? 22 : 18),
      decoration: BoxDecoration(
        color: isSentence ? KColors.tint(_subject.color, 0.9) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: isSentence ? KColors.tint(_subject.color, 0.6) : KColors.line, width: 2),
      ),
      child: Text(
        e.display!,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: isSentence ? 26 : (isObjects ? 40 : 44),
          fontWeight: isSentence ? FontWeight.w800 : FontWeight.w900,
          letterSpacing: isObjects ? 4 : 0,
          height: 1.35,
          color: KColors.ink,
        ),
      ),
    );
  }

  Widget _option(String option, String answer, {bool long = false}) {
    var face = Colors.white;
    var border = KColors.line;
    var fg = KColors.ink;
    if (_lastCorrect != null) {
      if (option == answer) {
        face = KColors.tint(KColors.leaf, 0.85);
        border = KColors.leaf;
        fg = KColors.darken(KColors.leaf, 0.25);
      } else if (option == _chosen) {
        face = KColors.tint(KColors.red, 0.85);
        border = KColors.red;
        fg = KColors.darken(KColors.red, 0.2);
      }
    }
    final text = Text(
      option,
      textAlign: long ? TextAlign.left : TextAlign.center,
      style: TextStyle(
        fontSize: long ? 19 : (option.runes.length > 4 ? 26 : 38),
        fontWeight: FontWeight.w900,
        color: fg,
      ),
    );
    return Chunky(
      onTap: _lastCorrect == null ? () => _answer(option) : null,
      color: face,
      border: border,
      edge: border,
      radius: 20,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: long ? 16 : 8),
      child: long ? text : Center(child: FittedBox(fit: BoxFit.scaleDown, child: text)),
    );
  }

  Widget _feedbackPanel(Exercise e) {
    final show = _lastCorrect != null;
    final ok = _lastCorrect == true;
    final color = ok ? KColors.leaf : KColors.red;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      transitionBuilder: (child, anim) =>
          SizeTransition(sizeFactor: anim, axisAlignment: -1, child: child),
      child: !show
          ? const SizedBox(width: double.infinity, key: ValueKey('none'))
          : Container(
              key: ValueKey('feedback-$_pos'),
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              color: KColors.tint(color, 0.86),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(ok ? Icons.check_circle_rounded : Icons.cancel_rounded, color: color, size: 30),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          ok ? _praise : 'Bonne réponse : ${e.answer}',
                          style: TextStyle(
                              color: KColors.darken(color, 0.2), fontSize: 21, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _bigButton('Continuer', color, _next),
                ],
              ),
            ),
    );
  }

  // ------------------------------------------------------------------ done

  Widget _done() {
    final t = Theme.of(context).textTheme;
    final total = widget.lesson.exercises.length;
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (i) {
                  final on = i < _stars;
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(milliseconds: 500 + i * 250),
                    curve: Curves.elasticOut,
                    builder: (_, v, child) => Transform.scale(scale: on ? v : 1, child: child),
                    child: Padding(
                      padding: EdgeInsets.only(bottom: i == 1 ? 24 : 0, left: 4, right: 4),
                      child: Icon(Icons.star_rounded,
                          size: i == 1 ? 96 : 76, color: on ? KColors.star : KColors.line),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: _bilingual(_doneMessage(_stars), t.headlineSmall, align: TextAlign.center),
            ),
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(child: _resultTile('🎯', '${_firstTryRight.length}/$total', 'du premier coup')),
                  const SizedBox(width: 12),
                  Expanded(child: _resultTile('⭐', '$_stars/3', 'étoiles')),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: _bigButton('Continuer', _subject.color, () => Navigator.of(context).pop()),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Chunky(
                onTap: _restart,
                padding: const EdgeInsets.symmetric(vertical: 14),
                radius: 18,
                child: const Text('Recommencer',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: KColors.ink)),
              ),
            ),
          ],
        ),
        if (_stars >= 1) const Positioned.fill(child: Confetti()),
      ],
    );
  }

  Widget _resultTile(String emoji, String value, String label) {
    return Chunky(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          Text(label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: KColors.muted)),
        ],
      ),
    );
  }
}
