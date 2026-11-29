import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'lesson_screen.dart';
import 'subject_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _refresh() async {
    final repo = AppScope.read(context);
    await repo.refreshLessons();
    await repo.sync();
    await repo.refreshProgress();
  }

  void _openLesson(Lesson lesson) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => LessonScreen(lesson: lesson)));

  void _openSubject(Subject s) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => SubjectScreen(subject: s)));

  Future<void> _chooseLanguage() async {
    final repo = AppScope.read(context);
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: KColors.cream,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Choisis ta langue', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 16),
              for (final c in ['fr', 'mos']) ...[
                Chunky(
                  onTap: () => Navigator.pop(ctx, c),
                  child: Text(languageName(c),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ),
    );
    if (picked != null) await repo.setLanguage(picked);
  }

  Future<void> _logout() async {
    final repo = AppScope.read(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: KColors.cream,
        title: const Text('Changer d\'enfant ?'),
        content: Text(
          'Note bien le code ${repo.session?.code} pour retrouver ces leçons plus tard.',
          style: const TextStyle(fontSize: 17),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Oui')),
        ],
      ),
    );
    if (ok == true) await repo.logout();
  }

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context);
    final session = repo.session!;
    final t = Theme.of(context).textTheme;
    final next = repo.nextOverall(Subject.keys);
    final total = repo.lessons.length;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: KColors.terracotta,
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bonjour !', style: t.headlineMedium),
                        const SizedBox(height: 2),
                        Text('Prêt à apprendre aujourd\'hui ?',
                            style: t.bodyLarge?.copyWith(color: KColors.muted)),
                      ],
                    ),
                  ),
                  _syncButton(repo.pendingCount),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded, color: KColors.ink),
                    onSelected: (v) => v == 'lang' ? _chooseLanguage() : _logout(),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'lang', child: Text('Changer de langue')),
                      PopupMenuItem(value: 'logout', child: Text('Changer d\'enfant')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chip(Icons.pin_rounded, 'Code ${session.code}'),
                  _chip(Icons.translate_rounded, languageName(session.language),
                      onTap: _chooseLanguage),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: _stat('⭐', '${repo.totalStars}', 'étoiles')),
                  const SizedBox(width: 10),
                  Expanded(child: _stat('✅', '${repo.completedCount}/$total', 'leçons')),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _stat('📈',
                        total == 0 ? '0 %' : '${(repo.completedCount * 100 / total).round()} %',
                        'parcours'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (repo.lessons.isEmpty) _empty() else if (next != null) _continueCard(next),
              const SizedBox(height: 28),
              Text('Mes matières', style: t.titleLarge),
              const SizedBox(height: 12),
              for (final s in Subject.all) ...[
                _subjectCard(s, repo.completedIn(s.key), repo.lessonsFor(s.key).length),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _syncButton(int pending) {
    return IconButton(
      tooltip: pending == 0 ? 'Tout est enregistré' : 'Résultats à envoyer',
      onPressed: () async {
        final repo = AppScope.read(context);
        await repo.sync();
        if (!mounted) return;
        showMessage(
            context,
            repo.pendingCount == 0
                ? 'Tes résultats sont bien enregistrés.'
                : 'Pas de connexion : tes résultats seront envoyés plus tard.');
      },
      icon: Icon(
        pending == 0 ? Icons.cloud_done_rounded : Icons.cloud_upload_rounded,
        color: pending == 0 ? KColors.leaf : KColors.saffron,
      ),
    );
  }

  Widget _chip(IconData icon, String label, {VoidCallback? onTap}) {
    return Material(
      color: KColors.sand,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: KColors.ink),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(String emoji, String value, String label) {
    return Chunky(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(value,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: KColors.ink)),
          ),
          Text(label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: KColors.muted)),
        ],
      ),
    );
  }

  Widget _continueCard(Lesson lesson) {
    final s = Subject.of(lesson.subject);
    return Chunky(
      onTap: () => _openLesson(lesson),
      color: s.color,
      padding: const EdgeInsets.all(20),
      radius: 26,
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: Text(lesson.emoji ?? s.emoji, style: const TextStyle(fontSize: 32)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CONTINUER · ${s.title.toUpperCase()}',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(lesson.titleFr,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 22, height: 1.15, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 48),
        ],
      ),
    );
  }

  Widget _subjectCard(Subject s, int done, int total) {
    return Chunky(
      onTap: () => _openSubject(s),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          EmojiBadge(emoji: s.emoji, color: s.color, size: 60),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(s.title,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                    ),
                    Text('$done/$total',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: s.color)),
                  ],
                ),
                Text(s.subtitle,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: KColors.muted)),
                const SizedBox(height: 10),
                KProgress(value: total == 0 ? 0 : done / total, color: s.color, height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty() {
    return Chunky(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text('📶', style: TextStyle(fontSize: 44)),
          const SizedBox(height: 8),
          const Text(
            'Connecte-toi à internet une première fois pour télécharger les leçons.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          OutlinedButton(onPressed: _refresh, child: const Text('Réessayer')),
        ],
      ),
    );
  }
}
