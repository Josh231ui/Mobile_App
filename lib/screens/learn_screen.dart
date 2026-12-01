import 'package:flutter/material.dart';
import '../data/content.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'lesson_screen.dart';
import 'practice_screen.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final focus = s.focusLesson;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Reveal(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xff0755ce),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: C.blue.withValues(alpha: .2),
                  blurRadius: 16,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .18),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24),
                    ),
                    child: const Icon(Icons.menu_book_rounded,
                        color: Colors.white, size: 23),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n(context, 'ACCELLAB · LEARN',
                                'ACCELLAB · MATUTO'),
                            style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1),
                          ),
                          Text(
                            l10n(context, 'Learn', 'Matuto'),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                height: 1.1,
                                fontWeight: FontWeight.w900),
                          ),
                        ]),
                  ),
                  const Icon(Icons.speed_rounded, color: C.yellow, size: 34),
                ]),
                const SizedBox(height: 8),
                Text(
                  l10n(context, 'Choose a session to get started.',
                      'Pumili ng sesyon upang magsimula.'),
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        if (focus != null) ...[
          const SizedBox(height: 14),
          Reveal(
            index: 1,
            child: _AdaptivePickCard(state: s, lesson: focus),
          ),
        ],
        const SizedBox(height: 14),
        PageHeader(
          l10n(context, 'Sessions', 'Mga Sesyon'),
          subtitle: l10n(context, 'Finish each difficulty to unlock the next.',
              'Tapusin ang bawat antas upang mabuksan ang kasunod.'),
        ),
        for (int d = 0; d < levels.length; d++) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 8),
            child: Row(children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: s.isDifficultyUnlocked(d + 1)
                    ? levels[d].color
                    : subText(context),
                child: Text('${d + 1}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(levels[d].nameFor(s.tagalog),
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold))),
              if (!s.isDifficultyUnlocked(d + 1)) ...[
                Icon(Icons.lock_rounded, size: 16, color: subText(context)),
                const SizedBox(width: 4),
                Text(
                    '${l10n(context, 'Finish', 'Tapusin')} ${levels[d - 1].nameFor(s.tagalog)}',
                    style: TextStyle(fontSize: 11, color: subText(context))),
              ],
            ]),
          ),
          for (final lesson
              in lessons.where((item) => item.difficulty == d + 1))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Reveal(
                index: lesson.id,
                child: _SessionListCard(
                  lesson: lesson,
                  unlocked: s.isDifficultyUnlocked(d + 1),
                  completed: s.completed.contains(lesson.id),
                  onTap: s.isDifficultyUnlocked(d + 1)
                      ? () => go(context, LessonScreen(lesson: lesson))
                      : null,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// Full-colour, poster-style card for one session in the Learn list.
class _SessionListCard extends StatelessWidget {
  final Lesson lesson;
  final bool unlocked;
  final bool completed;
  final VoidCallback? onTap;

  const _SessionListCard({
    required this.lesson,
    required this.unlocked,
    required this.completed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    final base = unlocked ? lesson.color : const Color(0xff8695aa);
    final deep = Color.lerp(base, C.navy, .30)!;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(base, Colors.white, .10)!, deep],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: .30)),
          boxShadow: [
            BoxShadow(
              color: deep.withValues(alpha: unlocked ? .35 : .15),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: .45)),
            ),
            child: Text('${lesson.id}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    height: 1,
                    fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                '${l10n(context, 'Session', 'Sesyon')} ${lesson.id}: ${lesson.titleFor(tagalog)}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15.5,
                  height: 1.16,
                  fontWeight: FontWeight.w900,
                  shadows: [
                    Shadow(
                        color: Colors.black.withValues(alpha: .22),
                        blurRadius: 4,
                        offset: const Offset(0, 1)),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              Text(
                lesson.shortFor(tagalog),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .92),
                  fontSize: 12.5,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  shadows: [
                    Shadow(
                        color: Colors.black.withValues(alpha: .18),
                        blurRadius: 3,
                        offset: const Offset(0, 1)),
                  ],
                ),
              ),
            ]),
          ),
          const SizedBox(width: 8),
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: completed && unlocked
                  ? Colors.white
                  : Colors.white.withValues(alpha: .18),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: .50)),
            ),
            child: Icon(
              !unlocked
                  ? Icons.lock_rounded
                  : completed
                      ? Icons.check_rounded
                      : Icons.arrow_forward_rounded,
              size: 16,
              color: !unlocked
                  ? Colors.white
                  : completed
                      ? C.green
                      : Colors.white,
            ),
          ),
        ]),
      ),
    );
  }
}

/// Personalized session pick from the on-device adaptive model.
///
/// The recommendation comes from [AppState.focusLesson], which replays the
/// learner's attempt history through the engine in
/// `services/adaptive_engine.dart`.
class _AdaptivePickCard extends StatelessWidget {
  final AppState state;
  final Lesson lesson;
  const _AdaptivePickCard({required this.state, required this.lesson});

  @override
  Widget build(BuildContext context) {
    final tagalog = state.tagalog;
    final hasEvidence = state.attemptsOf(lesson.id) > 0;
    final mastery = state.masteryOf(lesson.id);
    final color = lesson.color;

    return AppCard(
      color: color.withValues(alpha: .10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.auto_awesome_rounded,
                color: Colors.white, size: 21),
          ),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                l10n(context, 'Recommended for you',
                    'Inirerekomenda para sa iyo'),
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
              ),
              Text(
                hasEvidence
                    ? l10n(context, 'Adaptive pick from your answers',
                        'Adaptibong pili mula sa iyong mga sagot')
                    : l10n(
                        context, 'A good place to start', 'Magandang simula'),
                style: TextStyle(fontSize: 11, color: subText(context)),
              ),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'ML',
              style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .5),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        Text(
          '${l10n(context, 'Session', 'Sesyon')} ${lesson.id}: '
          '${lesson.titleFor(tagalog)}',
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
        ),
        if (hasEvidence) ...[
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: AnimatedBar(value: mastery, color: color, height: 8),
            ),
            const SizedBox(width: 8),
            Text(
              '${(mastery * 100).round()}%',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ]),
        ],
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: BigButton(
              l10n(context, 'START', 'SIMULAN'),
              icon: Icons.play_arrow_rounded,
              color: color,
              onTap: () => go(context, LessonScreen(lesson: lesson)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () =>
                  go(context, PracticeScreen(sessionId: lesson.id)),
              icon: const Icon(Icons.edit_note_rounded, size: 18),
              label: Text(l10n(context, 'PRACTICE', 'PAGSASANAY')),
              style: OutlinedButton.styleFrom(
                foregroundColor: color,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                side: BorderSide(color: color.withValues(alpha: .55)),
              ),
            ),
          ),
        ]),
      ]),
    );
  }
}
