/// Data models shared by the app. Each model can be read from Supabase rows
/// and written to / read from the local cache (JSON).

class Exercise {
  final String id;
  final String lessonId;
  final int sortOrder;
  final String kind;
  final String promptFr;
  final String? promptMos;
  final String? audioPromptFr;
  final String? audioPromptMos;
  final String? display;
  final List<String> options;
  final String answer;

  const Exercise({
    required this.id,
    required this.lessonId,
    required this.sortOrder,
    required this.kind,
    required this.promptFr,
    this.promptMos,
    this.audioPromptFr,
    this.audioPromptMos,
    this.display,
    required this.options,
    required this.answer,
  });

  factory Exercise.fromJson(Map<String, dynamic> j) => Exercise(
        id: j['id'] as String,
        lessonId: j['lesson_id'] as String,
        sortOrder: (j['sort_order'] as num).toInt(),
        kind: j['kind'] as String,
        promptFr: j['prompt_fr'] as String,
        promptMos: j['prompt_mos'] as String?,
        audioPromptFr: j['audio_prompt_fr'] as String?,
        audioPromptMos: j['audio_prompt_mos'] as String?,
        display: j['display'] as String?,
        options: (j['options'] as List).map((e) => e.toString()).toList(),
        answer: j['answer'].toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'lesson_id': lessonId,
        'sort_order': sortOrder,
        'kind': kind,
        'prompt_fr': promptFr,
        'prompt_mos': promptMos,
        'audio_prompt_fr': audioPromptFr,
        'audio_prompt_mos': audioPromptMos,
        'display': display,
        'options': options,
        'answer': answer,
      };
}

class Lesson {
  final String id;
  final String subject; // 'lecture' | 'calcul'
  final int level;
  final int sortOrder;
  final String titleFr;
  final String? titleMos;
  final String introFr;
  final String? introMos;
  final String? audioIntroFr;
  final String? audioIntroMos;
  final String? emoji;
  final List<Exercise> exercises;

  const Lesson({
    required this.id,
    required this.subject,
    required this.level,
    required this.sortOrder,
    required this.titleFr,
    this.titleMos,
    required this.introFr,
    this.introMos,
    this.audioIntroFr,
    this.audioIntroMos,
    this.emoji,
    required this.exercises,
  });

  factory Lesson.fromJson(Map<String, dynamic> j) {
    final exercises = ((j['exercises'] as List?) ?? const [])
        .map((e) => Exercise.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return Lesson(
      id: j['id'] as String,
      subject: j['subject'] as String,
      level: (j['level'] as num).toInt(),
      sortOrder: (j['sort_order'] as num).toInt(),
      titleFr: j['title_fr'] as String,
      titleMos: j['title_mos'] as String?,
      introFr: j['intro_fr'] as String,
      introMos: j['intro_mos'] as String?,
      audioIntroFr: j['audio_intro_fr'] as String?,
      audioIntroMos: j['audio_intro_mos'] as String?,
      emoji: j['emoji'] as String?,
      exercises: exercises,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'level': level,
        'sort_order': sortOrder,
        'title_fr': titleFr,
        'title_mos': titleMos,
        'intro_fr': introFr,
        'intro_mos': introMos,
        'audio_intro_fr': audioIntroFr,
        'audio_intro_mos': audioIntroMos,
        'emoji': emoji,
        'exercises': exercises.map((e) => e.toJson()).toList(),
      };
}

class ChildSession {
  final String childId;
  final String code;
  final String secret;
  final String language; // 'fr' | 'mos' | 'dyu'

  const ChildSession({
    required this.childId,
    required this.code,
    required this.secret,
    required this.language,
  });

  ChildSession copyWith({String? language}) => ChildSession(
        childId: childId,
        code: code,
        secret: secret,
        language: language ?? this.language,
      );

  factory ChildSession.fromJson(Map<String, dynamic> j) => ChildSession(
        childId: j['child_id'] as String,
        code: j['code'] as String,
        secret: j['secret'] as String,
        language: (j['language'] as String?) ?? 'fr',
      );

  Map<String, dynamic> toJson() => {
        'child_id': childId,
        'code': code,
        'secret': secret,
        'language': language,
      };
}

class LessonProgress {
  final String lessonId;
  final int bestScore;
  final int stars;

  const LessonProgress({
    required this.lessonId,
    required this.bestScore,
    required this.stars,
  });

  factory LessonProgress.fromJson(Map<String, dynamic> j) => LessonProgress(
        lessonId: j['lesson_id'] as String,
        bestScore: (j['best_score'] as num).toInt(),
        stars: (j['stars'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => {
        'lesson_id': lessonId,
        'best_score': bestScore,
        'stars': stars,
      };
}

/// Same thresholds as the `complete_lesson` database function.
int starsForScore(int score) {
  if (score >= 90) return 3;
  if (score >= 70) return 2;
  if (score >= 40) return 1;
  return 0;
}
