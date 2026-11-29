import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'lesson_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _subject = 'lecture';

  Future<void> _refresh() async {
    final repo = AppScope.read(context);
    await repo.refreshLessons();
    await repo.sync();
    await repo.refreshProgress();
  }

  void _open(Lesson lesson) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => LessonScreen(lesson: lesson)));
  }

  Future<void> _chooseLanguage() async {
    final repo = AppScope.read(context);
    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Choisis ta langue'),
        children: ['fr', 'mos']
            .map((c) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, c),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  child: Text(languageName(c), style: const TextStyle(fontSize: 20)),
                ))
            .toList(),
      ),
    );
    if (picked != null) await repo.setLanguage(picked);
  }

  Future<void> _logout() async {
    final repo = AppScope.read(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Changer d\'enfant ?'),
        content: Text(
          'Note bien le code ${repo.session?.code} pour retrouver ces leçons plus tard.',
          style: const TextStyle(fontSize: 18),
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
    final lessons = repo.lessonsFor(_subject);
    final next = repo.recommended(_subject);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Karamogo'),
        actions: [
          IconButton(
            tooltip: repo.pendingCount == 0 ? 'Tout est envoyé' : 'Résultats à envoyer',
            onPressed: () async {
              await repo.sync();
              if (!context.mounted) return;
              showMessage(
                  context,
                  repo.pendingCount == 0
                      ? 'Tes résultats sont bien enregistrés.'
                      : 'Pas de connexion : tes résultats seront envoyés plus tard.');
            },
            icon: Icon(repo.pendingCount == 0
                ? Icons.cloud_done_rounded
                : Icons.cloud_upload_rounded),
          ),
          PopupMenuButton<String>(
            onSelected: (v) => v == 'lang' ? _chooseLanguage() : _logout(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'lang', child: Text('Changer de langue')),
              PopupMenuItem(value: 'logout', child: Text('Changer d\'enfant')),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _header(session),
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'lecture', label: Text('📖  Lire', style: TextStyle(fontSize: 18))),
                ButtonSegment(value: 'calcul', label: Text('🔢  Compter', style: TextStyle(fontSize: 18))),
              ],
              selected: {_subject},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _subject = s.first),
            ),
            const SizedBox(height: 16),
            if (lessons.isEmpty) _empty(),
            if (next != null) _nextCard(next),
            const SizedBox(height: 8),
            ...lessons.map((l) => _lessonTile(l, repo.isUnlocked(l), repo.progress[l.id]?.stars ?? 0)),
          ],
        ),
      ),
    );
  }

  Widget _header(ChildSession session) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KColors.sand,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Text('🧒🏾', style: TextStyle(fontSize: 40)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ton code : ${session.code}',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                Text('Langue : ${languageName(session.language)}',
                    style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const Text('📶', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 8),
          const Text(
            'Connecte-toi à internet une première fois pour télécharger les leçons.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: _refresh, child: const Text('Réessayer')),
        ],
      ),
    );
  }

  Widget _nextCard(Lesson lesson) {
    return Material(
      color: KColors.orange,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _open(lesson),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Text(lesson.emoji ?? '⭐', style: const TextStyle(fontSize: 44)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('À faire maintenant',
                        style: TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w700)),
                    Text(lesson.titleFr,
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 52),
            ],
          ),
        ),
      ),
    );
  }

  Widget _lessonTile(Lesson lesson, bool unlocked, int stars) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Opacity(
        opacity: unlocked ? 1 : 0.45,
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: unlocked
                ? () => _open(lesson)
                : () => showMessage(context, 'Gagne au moins une étoile à la leçon d\'avant.'),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: KColors.sand,
                    child: Text(lesson.emoji ?? '⭐', style: const TextStyle(fontSize: 28)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(lesson.titleFr,
                            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text('Niveau ${lesson.level}',
                            style: const TextStyle(fontSize: 14, color: Colors.black54)),
                      ],
                    ),
                  ),
                  unlocked ? StarsRow(count: stars) : const Icon(Icons.lock_rounded, size: 28),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
