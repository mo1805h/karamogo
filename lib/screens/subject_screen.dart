import 'dart:math';

import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'lesson_screen.dart';

/// The lessons of one subject, laid out as a winding path: each lesson opens
/// once the one before has at least one star.
class SubjectScreen extends StatelessWidget {
  final Subject subject;

  const SubjectScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context);
    final lessons = repo.lessonsFor(subject.key);
    final next = repo.recommended(subject.key);
    final done = repo.completedIn(subject.key);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 190,
            backgroundColor: subject.color,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(start: 56, bottom: 14),
              title: Text(subject.title,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w900, fontSize: 22)),
              background: Container(
                color: subject.color,
                padding: const EdgeInsets.fromLTRB(24, 70, 24, 56),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(subject.subtitle,
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800)),
                          const SizedBox(height: 10),
                          KProgress(
                            value: lessons.isEmpty ? 0 : done / lessons.length,
                            color: KColors.saffron,
                            height: 10,
                          ),
                          const SizedBox(height: 6),
                          Text('$done leçon${done > 1 ? 's' : ''} sur ${lessons.length}',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(subject.emoji, style: const TextStyle(fontSize: 56)),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 48),
            sliver: SliverList.builder(
              itemCount: lessons.length,
              itemBuilder: (context, i) {
                final l = lessons[i];
                final showLevel = i == 0 || lessons[i - 1].level != l.level;
                return Column(
                  children: [
                    if (showLevel) _levelHeader(l.level),
                    _PathNode(
                      lesson: l,
                      color: subject.color,
                      offset: sin(i * 1.1) * 0.55,
                      unlocked: repo.isUnlocked(l),
                      isNext: next?.id == l.id,
                      stars: repo.progress[l.id]?.stars ?? 0,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _levelHeader(int level) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18, top: 6),
      child: Row(
        children: [
          const Expanded(child: Divider(color: KColors.line, thickness: 2)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text('NIVEAU $level',
                style: const TextStyle(
                    fontSize: 13, letterSpacing: 1.2, fontWeight: FontWeight.w900, color: KColors.muted)),
          ),
          const Expanded(child: Divider(color: KColors.line, thickness: 2)),
        ],
      ),
    );
  }
}

class _PathNode extends StatelessWidget {
  final Lesson lesson;
  final Color color;
  final double offset; // -1 (left) .. 1 (right)
  final bool unlocked;
  final bool isNext;
  final int stars;

  const _PathNode({
    required this.lesson,
    required this.color,
    required this.offset,
    required this.unlocked,
    required this.isNext,
    required this.stars,
  });

  @override
  Widget build(BuildContext context) {
    final done = stars > 0;
    final face = !unlocked ? KColors.sand : (done ? KColors.saffron : color);
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Align(
        alignment: Alignment(offset, 0),
        child: SizedBox(
          width: 170,
          child: Column(
            children: [
              if (isNext)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: KColors.line, width: 2),
                  ),
                  child: Text('COMMENCER',
                      style: TextStyle(
                          color: color, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 0.8)),
                ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: isNext ? color.withValues(alpha: 0.35) : Colors.transparent, width: 6),
                ),
                child: SizedBox(
                  width: 82,
                  height: 87,
                  child: Chunky(
                    color: face,
                    radius: 82,
                    depth: 6,
                    padding: EdgeInsets.zero,
                    onTap: () {
                      if (!unlocked) {
                        showMessage(context, 'Gagne au moins une étoile à la leçon d\'avant.');
                        return;
                      }
                      Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => LessonScreen(lesson: lesson)));
                    },
                    child: Center(
                      child: unlocked
                          ? Text(lesson.emoji ?? '⭐', style: const TextStyle(fontSize: 34))
                          : const Icon(Icons.lock_rounded, color: KColors.muted, size: 30),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              if (done) StarsRow(count: stars, size: 20),
              Text(
                lesson.titleFr,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: unlocked ? KColors.ink : KColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
