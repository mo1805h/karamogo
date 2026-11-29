import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models.dart';

/// Single source of data for the app.
///
/// Works offline: lessons and progress are cached on the phone, and every
/// answer / finished lesson is put in a queue that is sent to Supabase as soon
/// as the network is back ([sync]).
class Repository extends ChangeNotifier {
  static const _kLessons = 'cache_lessons_v1';
  static const _kSession = 'session_v1';
  static const _kProgress = 'progress_v1';
  static const _kQueue = 'pending_ops_v1';

  final SharedPreferences _prefs;
  List<Lesson> lessons = [];
  ChildSession? session;
  Map<String, LessonProgress> progress = {};
  List<Map<String, dynamic>> _queue = [];
  bool _syncing = false;

  Repository._(this._prefs);

  SupabaseClient get _db => Supabase.instance.client;

  int get pendingCount => _queue.length;

  static Future<Repository> load() async {
    final repo = Repository._(await SharedPreferences.getInstance());
    repo._readCache();
    return repo;
  }

  void _readCache() {
    final rawLessons = _prefs.getString(_kLessons);
    if (rawLessons != null) {
      lessons = (jsonDecode(rawLessons) as List)
          .map((e) => Lesson.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    final rawSession = _prefs.getString(_kSession);
    if (rawSession != null) {
      session = ChildSession.fromJson(
          Map<String, dynamic>.from(jsonDecode(rawSession) as Map));
    }
    final rawProgress = _prefs.getString(_kProgress);
    if (rawProgress != null) {
      final list = (jsonDecode(rawProgress) as List)
          .map((e) => LessonProgress.fromJson(Map<String, dynamic>.from(e as Map)));
      progress = {for (final p in list) p.lessonId: p};
    }
    final rawQueue = _prefs.getString(_kQueue);
    if (rawQueue != null) {
      _queue = (jsonDecode(rawQueue) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }
  }

  Future<void> _saveLessons() =>
      _prefs.setString(_kLessons, jsonEncode(lessons.map((l) => l.toJson()).toList()));
  Future<void> _saveProgress() => _prefs.setString(
      _kProgress, jsonEncode(progress.values.map((p) => p.toJson()).toList()));
  Future<void> _saveQueue() => _prefs.setString(_kQueue, jsonEncode(_queue));
  Future<void> _saveSession() async {
    if (session == null) {
      await _prefs.remove(_kSession);
    } else {
      await _prefs.setString(_kSession, jsonEncode(session!.toJson()));
    }
  }

  // ---------------------------------------------------------------- lessons

  List<Lesson> lessonsFor(String subject) =>
      lessons.where((l) => l.subject == subject).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  /// A lesson is open if it is the first of its subject, or if the previous
  /// one has at least one star.
  bool isUnlocked(Lesson lesson) {
    final list = lessonsFor(lesson.subject);
    final i = list.indexWhere((l) => l.id == lesson.id);
    if (i <= 0) return true;
    return (progress[list[i - 1].id]?.stars ?? 0) >= 1;
  }

  /// The lesson the child should do now: the first open lesson with fewer
  /// than two stars.
  Lesson? recommended(String subject) {
    for (final l in lessonsFor(subject)) {
      if (!isUnlocked(l)) break;
      if ((progress[l.id]?.stars ?? 0) < 2) return l;
    }
    return null;
  }

  int get totalStars => progress.values.fold(0, (sum, p) => sum + p.stars);

  int completedIn(String subject) =>
      lessonsFor(subject).where((l) => (progress[l.id]?.stars ?? 0) >= 1).length;

  int get completedCount =>
      lessons.where((l) => (progress[l.id]?.stars ?? 0) >= 1).length;

  /// The next lesson to do, looking at the subjects in order.
  Lesson? nextOverall(List<String> subjects) {
    for (final s in subjects) {
      final l = recommended(s);
      if (l != null) return l;
    }
    return null;
  }

  /// Downloads lessons. Keeps the cached copy if there is no network.
  Future<bool> refreshLessons() async {
    try {
      final rows = await _db
          .from('lessons')
          .select('*, exercises(*)')
          .eq('is_published', true);
      lessons = (rows as List)
          .map((e) => Lesson.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      await _saveLessons();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('refreshLessons failed: $e');
      return false;
    }
  }

  // ---------------------------------------------------------------- child

  /// Creates a new child and returns its 4-digit code. Needs the network.
  Future<ChildSession> register(String language) async {
    final res = await _db.rpc('register_child', params: {'p_language': language});
    final row = Map<String, dynamic>.from((res as List).first as Map);
    session = ChildSession(
      childId: row['child_id'] as String,
      code: row['code'] as String,
      secret: row['secret'] as String,
      language: language,
    );
    progress = {};
    _queue = [];
    await Future.wait([_saveSession(), _saveProgress(), _saveQueue()]);
    notifyListeners();
    return session!;
  }

  /// Signs in with an existing code. Returns null if the code is unknown.
  Future<ChildSession?> login(String code) async {
    final res = await _db.rpc('login_child', params: {'p_code': code});
    final list = res as List;
    if (list.isEmpty) return null;
    final row = Map<String, dynamic>.from(list.first as Map);
    session = ChildSession(
      childId: row['child_id'] as String,
      code: row['code'] as String,
      secret: row['secret'] as String,
      language: (row['language'] as String?) ?? 'fr',
    );
    progress = {};
    _queue = [];
    await Future.wait([_saveSession(), _saveProgress(), _saveQueue()]);
    await refreshProgress();
    notifyListeners();
    return session;
  }

  Future<void> logout() async {
    await sync();
    session = null;
    progress = {};
    _queue = [];
    await Future.wait([_saveSession(), _saveProgress(), _saveQueue()]);
    notifyListeners();
  }

  Future<void> setLanguage(String language) async {
    final s = session;
    if (s == null) return;
    session = s.copyWith(language: language);
    await _saveSession();
    _enqueue({'op': 'language', 'language': language});
    notifyListeners();
    sync();
  }

  Future<void> refreshProgress() async {
    final s = session;
    if (s == null) return;
    try {
      final res = await _db.rpc('get_child_progress',
          params: {'p_child_id': s.childId, 'p_secret': s.secret});
      for (final e in res as List) {
        final remote = LessonProgress.fromJson(Map<String, dynamic>.from(e as Map));
        final local = progress[remote.lessonId];
        // Keep the best of what the phone and the server know.
        progress[remote.lessonId] = LessonProgress(
          lessonId: remote.lessonId,
          bestScore: max(remote.bestScore, local?.bestScore ?? 0),
          stars: max(remote.stars, local?.stars ?? 0),
        );
      }
      await _saveProgress();
      notifyListeners();
    } catch (e) {
      debugPrint('refreshProgress failed: $e');
    }
  }

  // ---------------------------------------------------------------- results

  void recordAttempt(String exerciseId, String answer) {
    _enqueue({
      'op': 'attempt',
      'exercise_id': exerciseId,
      'answer': answer,
      'at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  /// Saves the result on the phone right away and queues it for the server.
  /// Returns the stars earned (0 to 3).
  int completeLesson(String lessonId, int score) {
    final stars = starsForScore(score);
    final old = progress[lessonId];
    progress[lessonId] = LessonProgress(
      lessonId: lessonId,
      bestScore: old == null || score > old.bestScore ? score : old.bestScore,
      stars: old == null || stars > old.stars ? stars : old.stars,
    );
    _saveProgress();
    _enqueue({'op': 'complete', 'lesson_id': lessonId, 'score': score});
    notifyListeners();
    return stars;
  }

  void _enqueue(Map<String, dynamic> op) {
    _queue.add(op);
    _saveQueue();
  }

  /// Sends queued results to Supabase, oldest first. Stops at the first
  /// network error and tries again next time.
  Future<void> sync() async {
    final s = session;
    if (s == null || _syncing || _queue.isEmpty) return;
    _syncing = true;
    try {
      while (_queue.isNotEmpty) {
        final op = _queue.first;
        try {
          switch (op['op']) {
            case 'attempt':
              await _db.rpc('record_attempt', params: {
                'p_child_id': s.childId,
                'p_secret': s.secret,
                'p_exercise_id': op['exercise_id'],
                'p_answer': op['answer'],
                'p_answered_at': op['at'],
              });
            case 'complete':
              await _db.rpc('complete_lesson', params: {
                'p_child_id': s.childId,
                'p_secret': s.secret,
                'p_lesson_id': op['lesson_id'],
                'p_score': op['score'],
              });
            case 'language':
              await _db.rpc('set_child_language', params: {
                'p_child_id': s.childId,
                'p_secret': s.secret,
                'p_language': op['language'],
              });
          }
        } on PostgrestException catch (e) {
          // The server refused this item (e.g. a lesson that was deleted):
          // drop it so it does not block the rest of the queue.
          debugPrint('sync: dropped ${op['op']}: ${e.message}');
        }
        _queue.removeAt(0);
        await _saveQueue();
      }
    } catch (e) {
      debugPrint('sync stopped (offline?): $e');
    } finally {
      _syncing = false;
      notifyListeners();
    }
  }
}
