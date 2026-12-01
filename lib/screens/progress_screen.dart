import 'package:flutter/material.dart';
import '../data/content.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'difficulty_screen.dart';
import 'practice_screen.dart';
import 'review_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  Widget _bar(String label, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text('${(value * 100).round()}%',
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 6),
        AnimatedBar(value: value, color: color),
      ]),
    );
  }

  Widget _stat(IconData icon, Color color, String value, String label) {
    return Expanded(
      child: AppCard(
        child: Column(children: [
          Icon(icon, color: color),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(
                begin: 0, end: double.parse(value.split('/').first)),
            duration: const Duration(milliseconds: 900),
            builder: (_, v, __) => Text(
              value.contains('/')
                  ? '${v.round()}/${value.split('/').last}'
                  : '${v.round()}',
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
          ),
          Text(label, style: const TextStyle(fontSize: 12)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final lv = levels[s.level - 1];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Reveal(
          child: PageHeader(
            l10n(context, 'My Progress', 'Aking Pag-unlad'),
          ),
        ),
        Reveal(
          index: 1,
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: C.navy,
            ),
            child: Row(children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white24,
                child: Text('${s.level}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          l10n(context, 'Current Difficulty',
                              'Kasalukuyang Antas'),
                          style: const TextStyle(color: Colors.white70)),
                      Text(lv.nameFor(s.tagalog),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                      Text(
                          l10n(
                              context,
                              'Difficulty ${s.level} of ${levels.length}',
                              'Antas ${s.level} sa ${levels.length}'),
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12)),
                    ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        Reveal(
          index: 2,
          child: AppCard(
            child: Column(children: [
              _bar(l10n(context, 'Sessions', 'Mga Sesyon'), s.lessonsPct,
                  C.green),
              _bar(l10n(context, 'Practice', 'Pagsasanay'), s.practicePct,
                  C.blue),
              _bar(l10n(context, 'Challenge', 'Hamon'), s.challengePct,
                  C.orange),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        Reveal(
          index: 3,
          child: _AdaptiveMasteryCard(state: s),
        ),
        const SizedBox(height: 14),
        Reveal(
          index: 4,
          child: _ModelCheckCard(state: s),
        ),
        const SizedBox(height: 14),
        Reveal(
          index: 3,
          child: Row(children: [
            _stat(Icons.calculate, C.blue, '${s.problemsSolved}',
                l10n(context, 'Problems solved', 'Mga Nalutas na Problema')),
            const SizedBox(width: 12),
            _stat(Icons.stairs_rounded, C.yellow, '${s.level}/${levels.length}',
                l10n(context, 'Difficulty', 'Antas')),
          ]),
        ),
        const SizedBox(height: 18),
        Reveal(
          index: 4,
          child: Text(
              l10n(context, 'Difficulty Levels', 'Mga Antas ng Kahirapan'),
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < levels.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Reveal(
              index: 5 + i,
              child: AppCard(
                padding: const EdgeInsets.all(12),
                color: s.level == i + 1
                    ? levels[i].color.withValues(alpha: 0.18)
                    : null,
                child: Row(children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: levels[i].color,
                    child: Text('${i + 1}',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(levels[i].nameFor(s.tagalog),
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          Text(levels[i].descFor(s.tagalog),
                              style: TextStyle(
                                  fontSize: 12, color: subText(context))),
                        ]),
                  ),
                  if (s.level > i + 1)
                    const Icon(Icons.check_circle, color: C.green)
                  else if (s.level == i + 1)
                    Text(l10n(context, 'You are here', 'Nandito ka'),
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold))
                  else
                    Icon(Icons.chevron_right,
                        color: subText(context), size: 20),
                ]),
              ),
            ),
          ),
        const SizedBox(height: 18),
        Reveal(
          index: 9,
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => go(context, const DifficultyScreen()),
                icon: const Icon(Icons.stairs_rounded),
                label: Text(l10n(context, 'Difficulties', 'Mga Antas')),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => go(context, const ReviewScreen()),
                icon: const Icon(Icons.replay_rounded),
                label: Text(l10n(context, 'Review', 'Balikan')),
              ),
            ),
          ]),
        ),
      ],
    );
  }
}

/// Shows the adaptive model's per-lesson mastery estimates and its next
/// recommendation. The values come from [AppState.masteryOf], which replays
/// the locally stored attempt history through the adaptive engine.
class _AdaptiveMasteryCard extends StatelessWidget {
  final AppState state;
  const _AdaptiveMasteryCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final tagalog = state.tagalog;
    final attempted =
        lessons.where((lesson) => state.attemptsOf(lesson.id) > 0).toList();
    final focus = state.focusLesson;

    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.psychology_alt_rounded, color: C.purple),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
                l10n(context, 'Adaptive mastery', 'Adaptibong Kasanayan'),
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          if (state.attempts.isNotEmpty)
            Text('${(state.attemptAccuracy * 100).round()}%',
                style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 6),
        Text(
          l10n(
            context,
            'Estimated chance of answering each session correctly, learned from your answers.',
            'Tantiyang tsansang masagot nang tama ang bawat sesyon, mula sa iyong mga sagot.',
          ),
          style: TextStyle(fontSize: 12, color: subText(context)),
        ),
        const SizedBox(height: 12),
        if (attempted.isEmpty)
          Text(
            l10n(
              context,
              'Answer a quiz or practice question to start the model.',
              'Sumagot ng pagsusulit o pagsasanay para magsimula ang modelo.',
            ),
            style: TextStyle(color: subText(context)),
          )
        else ...[
          for (final lesson in attempted)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(children: [
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${lesson.id}. ${lesson.titleFor(tagalog)}',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${(state.masteryOf(lesson.id) * 100).round()}%',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ]),
                const SizedBox(height: 4),
                AnimatedBar(
                    value: state.masteryOf(lesson.id), color: lesson.color),
              ]),
            ),
          if (focus != null)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: C.purple.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                const Icon(Icons.auto_awesome_rounded,
                    color: C.purple, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n(
                      context,
                      'Focus next: ${focus.titleFor(tagalog)}',
                      'Susunod na pokus: ${focus.titleFor(tagalog)}',
                    ),
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      go(context, PracticeScreen(sessionId: focus.id)),
                  child: Text(l10n(context, 'PRACTICE', 'PAGSASANAY')),
                ),
              ]),
            ),
        ],
      ]),
    );
  }
}

/// Shows how well the adaptive model predicts the learner's own answers.
/// The score is computed online, so each answer is predicted before the model
/// is allowed to see it.
class _ModelCheckCard extends StatelessWidget {
  final AppState state;
  const _ModelCheckCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final e = state.modelEvaluation;
    final enough = e.sampleSize >= 5;
    final better = e.brier < e.baselineBrier;
    final skill = (e.brierSkillScore * 100).round();

    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.analytics_rounded, color: C.teal),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n(context, 'Model check', 'Pagsusuri ng modelo'),
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          if (e.hasData)
            Text(
              '${e.sampleSize} ${l10n(context, 'answers', 'sagot')}',
              style: TextStyle(fontSize: 12, color: subText(context)),
            ),
        ]),
        const SizedBox(height: 6),
        Text(
          l10n(
            context,
            'Each answer is predicted before it is seen. Lower Brier score is better.',
            'Ang bawat sagot ay hinuhulaan bago ito makita. Mas mababa ang Brier score, mas maganda.',
          ),
          style: TextStyle(fontSize: 12, color: subText(context)),
        ),
        const SizedBox(height: 12),
        if (!enough)
          Text(
            l10n(
              context,
              'Answer at least 5 quiz, practice, or challenge questions to check the model.',
              'Sagutan ang hindi bababa sa 5 tanong sa pagsusulit, pagsasanay, o hamon upang masuri ang modelo.',
            ),
            style: TextStyle(color: subText(context)),
          )
        else ...[
          Row(children: [
            Expanded(
              child: _metric(
                l10n(context, 'Brier score', 'Brier score'),
                e.brier.toStringAsFixed(3),
                C.teal,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metric(
                l10n(context, 'Baseline', 'Batayan'),
                e.baselineBrier.toStringAsFixed(3),
                C.orange,
              ),
            ),
          ]),
          const SizedBox(height: 10),
          AnimatedBar(
            value: e.brierSkillScore.clamp(0.0, 1.0),
            color: better ? C.green : C.orange,
          ),
          const SizedBox(height: 8),
          Text(
            better
                ? l10n(
                    context,
                    'The model beats the baseline by ${skill.abs()}%.',
                    'Mas mahusay ang modelo sa batayan nang ${skill.abs()}%.',
                  )
                : l10n(
                    context,
                    'The model is still learning. More answers will help.',
                    'Nag-aaral pa ang modelo. Makakatulong ang mas maraming sagot.',
                  ),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            l10n(
              context,
              'Prediction accuracy: ${(e.accuracy * 100).round()}% · baseline ${(e.baselineAccuracy * 100).round()}%',
              'Katumpakan ng hula: ${(e.accuracy * 100).round()}% · batayan ${(e.baselineAccuracy * 100).round()}%',
            ),
            style: TextStyle(fontSize: 12, color: subText(context)),
          ),
        ],
      ]),
    );
  }

  Widget _metric(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: TextStyle(
                fontSize: 11, color: color, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}

