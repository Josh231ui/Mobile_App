import 'package:flutter/material.dart';

import '../data/content.dart';
import '../services/online_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/environment_background.dart';
import '../widgets/session_page_navigation.dart';
import 'teacher_challenge_play_screen.dart';

/// Session 1 quiz, styled like the Acceleration Rush game board: bright sky
/// blue panels, playing-card sections, lettered answer tiles and a starred
/// result card.
class SessionOneQuizScreen extends StatefulWidget {
  const SessionOneQuizScreen({super.key});

  @override
  State<SessionOneQuizScreen> createState() => _SessionOneQuizScreenState();
}

const _quizBlue = Color(0xFF1E88E5);
const _quizDeep = Color(0xFF0B4EA2);
const _quizSky = Color(0xFF6EC1F0);
const _quizInk = Color(0xFF0B1F4B);

class _SessionOneQuizScreenState extends State<SessionOneQuizScreen> {
  final List<Quiz> _questions = List<Quiz>.of(sessionQuizzes[1]!);
  late final List<int?> _picks = List<int?>.filled(_questions.length, null);
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _checkTeacherChallenges();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Teacher-made challenges replace the built-in quiz for this session.
  void _checkTeacherChallenges() async {
    final s = OnlineService.I.student;
    if (s == null) return;
    final list = await OnlineService.I.challengesForCode(s.classCode, 1);
    if (!mounted || list.isEmpty) return;
    goReplace(context, const TeacherChallengePlayScreen(sessionId: 1));
  }

  final Map<int, List<String>> _choiceExplanations = const {
    0: [
      'Distance tells how far an object travels, not how its velocity changes.',
      'Correct! Acceleration is the rate of change of velocity over time.',
      'Time is part of the acceleration formula, but acceleration does not describe total time.',
      'Position tells where an object is, not how quickly its velocity changes.',
    ],
    1: [
      'A parked bao-bao has no change in velocity, so it is not accelerating.',
      'Steady velocity means zero change in velocity, so acceleration is zero.',
      'Correct! Slowing down changes velocity, so the bao-bao is accelerating.',
      'Staying in the same position means no motion and no acceleration.',
    ],
    2: [
      'Correct! Increasing from 5 m/s to 10 m/s means the bao-bao speeds up.',
      'Slowing down would mean velocity decreases, but it increased.',
      'The bao-bao is moving, not at rest.',
      'Constant velocity means velocity stays the same, but it changed.',
    ],
    3: [
      'Even at constant speed, a change in direction changes velocity.',
      'Moving is not enough; acceleration depends on a change in velocity.',
      'Correct! Turning changes direction, so the velocity changes.',
      'The speed does not become zero; it stays at 20 m/s.',
    ],
    4: [
      'Acceleration also happens when an object slows down or changes direction.',
      'Correct! Slowing down changes velocity over time, so it is acceleration.',
      'An object can accelerate while moving or stopping; it does not need to stop first.',
      'Acceleration is about velocity change, not just position change.',
    ],
  };

  final Map<int, List<String>> _choiceExplanationsTl = const {
    0: [
      'Ipinapakita ng distansiya kung gaano kalayo ang nilakbay, hindi kung paano nagbabago ang velocity.',
      'Tama! Ang acceleration ay ang rate ng pagbabago ng velocity sa paglipas ng panahon.',
      'Bahagi ang oras ng formula ng acceleration, pero hindi ito ang inilalarawan ng acceleration.',
      'Ipinapakita ng posisyon kung nasaan ang bagay, hindi kung gaano kabilis nagbabago ang velocity nito.',
    ],
    1: [
      'Ang nakaparadang bao-bao ay walang pagbabago sa velocity, kaya hindi ito nag-aaccelerate.',
      'Kung hindi nagbabago ang velocity, sero ang acceleration.',
      'Tama! Ang pagbagal ay pagbabago ng velocity, kaya nag-aaccelerate ang bao-bao.',
      'Ang manatili sa parehong posisyon ay walang galaw at walang acceleration.',
    ],
    2: [
      'Tama! Ang pagtaas mula 5 m/s patungong 10 m/s ay nangangahulugang bumibilis ang bao-bao.',
      'Ang pagbagal ay nangangahulugang bumababa ang velocity, pero tumaas ito.',
      'Gumagalaw ang bao-bao, hindi ito nakapahinga.',
      'Ang constant velocity ay nangangahulugang hindi nagbabago ang velocity, pero nagbago ito.',
    ],
    3: [
      'Kahit pareho ang bilis, ang pagbabago ng direksyon ay pagbabago ng velocity.',
      'Hindi sapat ang gumagalaw; nakadepende ang acceleration sa pagbabago ng velocity.',
      'Tama! Ang pagliko ay nagbabago ng direksyon, kaya nagbabago ang velocity.',
      'Hindi nagiging sero ang bilis; nananatili ito sa 20 m/s.',
    ],
    4: [
      'Nangyayari rin ang acceleration kapag bumagal o nagbago ng direksyon ang isang bagay.',
      'Tama! Binabago ng pagbagal ang velocity sa paglipas ng panahon, kaya ito ay acceleration.',
      'Maaaring mag-accelerate ang bagay habang gumagalaw o habang humihinto; hindi kailangang huminto muna.',
      'Tungkol sa pagbabago ng velocity ang acceleration, hindi lamang sa pagbabago ng posisyon.',
    ],
  };

  bool _started = false;
  bool _finished = false;
  int _index = 0;
  int _score = 0;
  int? _selected;

  void _choose(int option) {
    if (_selected != null) return;
    AppScope.of(context).click();
    final question = _questions[_index];
    setState(() {
      _selected = option;
      _picks[_index] = option;
      if (option == question.answer) _score++;
    });
    _scrollToBottom();
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final duration = AppScope.of(context).animation
          ? const Duration(milliseconds: 280)
          : Duration.zero;
      _scroll.animateTo(0, duration: duration, curve: Curves.easeOutCubic);
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final duration = AppScope.of(context).animation
          ? const Duration(milliseconds: 320)
          : Duration.zero;
      _scroll.animateTo(_scroll.position.maxScrollExtent,
          duration: duration, curve: Curves.easeOutCubic);
    });
  }

  void _next() {
    if (_index < _questions.length - 1) {
      setState(() {
        _index++;
        _selected = null;
      });
      _scrollToTop();
      return;
    }
    final state = AppScope.of(context);
    state.recordChallenge(_score, total: _questions.length, sessionId: 1);
    state.completeLesson(1);
    setState(() => _finished = true);
    _scrollToTop();
  }

  void _retry() {
    setState(() {
      _finished = false;
      _index = 0;
      _score = 0;
      _selected = null;
      for (var i = 0; i < _picks.length; i++) {
        _picks[i] = null;
      }
    });
    _scrollToTop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: const [SessionHomeButton()],
        title: Text(l10n(context, 'Week 1 · Acceleration Quiz',
            'Linggo 1 · Pagsusulit sa Akselerasyon')),
      ),
      bottomNavigationBar: const SessionPageNavigationBar(
        sessionId: 1,
        currentPage: SessionPage.quiz,
      ),
      body: Container(
        decoration: const BoxDecoration(color: kAppBackground),
        child: SafeArea(
          top: false,
          child: _finished
              ? _resultView()
              : !_started
                  ? _introView()
                  : _questionView(),
        ),
      ),
    );
  }

  // ───────────────────────────── Intro ─────────────────────────────

  Widget _introView() {
    final tagalog = AppScope.of(context).tagalog;
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 22),
      children: [
        _QuizHero(stars: _questions.length),
        const SizedBox(height: 12),
        _sceneStrip(tagalog),
        const SizedBox(height: 12),
        _topicsCard(tagalog),
        const SizedBox(height: 14),
        _GradientButton(
          label: l10n(context, 'START QUIZ', 'SIMULAN ANG PAGSUSULIT'),
          icon: Icons.play_arrow_rounded,
          colors: const [_quizBlue, Color(0xFF35A7F0)],
          onTap: () {
            setState(() => _started = true);
            _scrollToTop();
          },
        ),
        const SizedBox(height: 9),
        Text(
          l10n(
              context,
              'Answer ${_questions.length} questions. Every correct answer earns 1 point.',
              'Sagutin ang ${_questions.length} tanong. Bawat tamang sagot ay 1 puntos.'),
          textAlign: TextAlign.center,
          style: TextStyle(
              color: subText(context),
              fontSize: 11.5,
              fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _sceneStrip(bool tagalog) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 160,
        child: Stack(
          children: [
            const Positioned.fill(
              child: EnvironmentBackground(
                  environment: Environment.city, distance: 0),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 6,
              child: Center(
                child:
                    VehicleWidget(type: VehicleType.autoRickshaw, width: 128),
              ),
            ),
            Positioned(
              left: 10,
              top: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .95),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: .12),
                        blurRadius: 6,
                        offset: const Offset(0, 2)),
                  ],
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.flag_rounded, color: C.orange, size: 15),
                  const SizedBox(width: 5),
                  Text(l10n(context, 'READY TO RACE?', 'HANDA KA NA BA?'),
                      style: const TextStyle(
                          color: _quizInk,
                          fontSize: 10.5,
                          letterSpacing: .5,
                          fontWeight: FontWeight.w900)),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topicsCard(bool tagalog) {
    final rows = <(IconData, String, String, Color)>[
      (
        Icons.speed_rounded,
        'What acceleration means',
        'Ano ang akselerasyon',
        C.blue
      ),
      (
        Icons.alt_route_rounded,
        'Speeding up, slowing down, and turning',
        'Pagbilis, pagbagal, at pagliko',
        C.teal
      ),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 6),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: isDark(context)
                ? Colors.white.withValues(alpha: .08)
                : const Color(0xFFB9DDF7),
            width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.auto_awesome_rounded, color: C.blue, size: 17),
            const SizedBox(width: 6),
            Text(l10n(context, 'WHAT YOU WILL ANSWER', 'ANG IYONG SASAGUTIN'),
                style: TextStyle(
                    color: ink(context),
                    fontSize: 11.5,
                    letterSpacing: .8,
                    fontWeight: FontWeight.w900)),
          ]),
          const SizedBox(height: 8),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: r.$4.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(r.$1, color: r.$4, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(tagalog ? r.$3 : r.$2,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 13,
                          fontWeight: FontWeight.w800)),
                ),
              ]),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: C.orange.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.functions_rounded,
                    color: C.orange, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Row(children: [
                  Text(tagalog ? 'Balik-aral: ' : 'Review: ',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 13,
                          fontWeight: FontWeight.w800)),
                  _FormulaText(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 13),
                ]),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────── Questions ───────────────────────────

  Widget _questionView() {
    final dark = isDark(context);
    final question = _questions[_index];
    final answered = _selected != null;
    final correct = _selected == question.answer;
    final explanations = _choiceExplanations[_index]!;
    final tagalog = AppScope.of(context).tagalog;
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 22),
      children: [
        _progressHeader(dark),
        const SizedBox(height: 12),
        _questionCard(question, tagalog),
        const SizedBox(height: 11),
        for (var i = 0; i < question.options.length; i++)
          _optionTile(question, i, tagalog),
        if (answered) ...[
          const SizedBox(height: 4),
          _feedbackCard(question, explanations, correct, tagalog, dark),
          const SizedBox(height: 11),
          _GradientButton(
            label: _index == _questions.length - 1
                ? l10n(context, 'SEE MY RESULT', 'TINGNAN ANG RESULTA')
                : l10n(context, 'NEXT QUESTION', 'SUSUNOD NA TANONG'),
            icon: _index == _questions.length - 1
                ? Icons.emoji_events_rounded
                : Icons.arrow_forward_rounded,
            colors: const [_quizBlue, Color(0xFF35A7F0)],
            onTap: _next,
          ),
        ],
      ],
    );
  }

  Widget _progressHeader(bool dark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: dark
                ? Colors.white.withValues(alpha: .08)
                : const Color(0xFFB9DDF7),
            width: 1.4),
      ),
      child: Column(children: [
        Row(children: [
          Text(
            l10n(context, 'QUESTION ${_index + 1} OF ${_questions.length}',
                'TANONG ${_index + 1} SA ${_questions.length}'),
            style: const TextStyle(
                color: _quizBlue,
                fontSize: 11.5,
                letterSpacing: .7,
                fontWeight: FontWeight.w900),
          ),
          const Spacer(),
          const Icon(Icons.star_rounded, color: C.yellow, size: 19),
          const SizedBox(width: 3),
          Text('$_score/${_questions.length}',
              style: TextStyle(
                  color: ink(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w900)),
        ]),
        const SizedBox(height: 9),
        Row(children: [
          for (var i = 0; i < _questions.length; i++) ...[
            if (i > 0) const SizedBox(width: 5),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 8,
                decoration: BoxDecoration(
                  color: _segmentColor(i, dark),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ],
        ]),
      ]),
    );
  }

  Color _segmentColor(int i, bool dark) {
    final pick = _picks[i];
    if (pick == null) {
      return i == _index
          ? _quizBlue
          : (dark
              ? Colors.white.withValues(alpha: .14)
              : const Color(0xFFD8E9F7));
    }
    return pick == _questions[i].answer
        ? C.green
        : (dark ? const Color(0xFF9E4B4B) : const Color(0xFFF3A6A2));
  }

  Widget _questionCard(Quiz question, bool tagalog) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _quizSky, width: 1.6),
        boxShadow: [
          BoxShadow(
              color: _quizBlue.withValues(alpha: .10),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [_quizDeep, _quizBlue]),
                  shape: BoxShape.circle),
              child: Text('${_index + 1}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(l10n(context, 'QUESTION', 'TANONG'),
                  style: TextStyle(
                      color: subText(context),
                      fontSize: 10.5,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w900)),
            ),
            if (_index == 4)
              const VehicleWidget(type: VehicleType.autoRickshaw, width: 62),
          ]),
          const SizedBox(height: 9),
          Text(question.questionFor(tagalog),
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  height: 1.3)),
        ],
      ),
    );
  }

  Widget _optionTile(Quiz question, int option, bool tagalog) {
    final picked = _selected == option;
    final showCorrect = _selected != null && option == question.answer;
    final wrong = picked && option != question.answer;
    final answered = _selected != null;
    final letter = String.fromCharCode(65 + option);

    // Light blue answer tiles before answering; green/red after answering.
    final Color fill;
    final Color fg;
    if (showCorrect) {
      fill = C.answerGreen;
      fg = Colors.white;
    } else if (wrong) {
      fill = C.answerRed;
      fg = Colors.white;
    } else if (answered) {
      fill = const Color(0xFFF2F8FE);
      fg = C.navy.withValues(alpha: .55);
    } else {
      fill = const Color(0xFFEAF5FF);
      fg = _quizInk;
    }

    final borderColor = showCorrect
        ? C.answerGreen
        : wrong
            ? C.answerRed
            : _quizSky.withValues(alpha: answered ? .35 : .75);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: borderColor, width: 1.4),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _selected == null ? () => _choose(option) : null,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                child: Text(letter,
                    style: const TextStyle(
                        color: C.navy,
                        fontSize: 14,
                        fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(question.optionsFor(tagalog)[option],
                    style: TextStyle(
                        color: fg,
                        fontSize: 14,
                        height: 1.25,
                        fontWeight: FontWeight.w700)),
              ),
              if (showCorrect)
                const Icon(Icons.check_rounded, color: Colors.white, size: 22),
              if (wrong)
                const Icon(Icons.close_rounded, color: Colors.white, size: 22),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _feedbackCard(Quiz question, List<String> explanations, bool correct,
      bool tagalog, bool dark) {
    final chosen = tagalog
        ? _choiceExplanationsTl[_index]![_selected!]
        : explanations[_selected!];
    final accent = correct ? C.green : C.red;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
      decoration: BoxDecoration(
        color: correct
            ? (dark ? const Color(0xFF173B30) : const Color(0xFFE2F7E9))
            : (dark ? const Color(0xFF452831) : const Color(0xFFFFEDEB)),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent, width: 1.6),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            child: Icon(correct ? Icons.check_rounded : Icons.close_rounded,
                color: Colors.white, size: 17),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
                correct
                    ? l10n(context, 'Excellent! You got it right.',
                        'Magaling! Tama ang sagot mo.')
                    : l10n(context, 'Not quite — check this out.',
                        'Hindi tama — tingnan ito.'),
                style: TextStyle(
                    color: correct
                        ? (dark
                            ? const Color(0xFF7FE0A5)
                            : const Color(0xFF12703C))
                        : (dark
                            ? const Color(0xFFFFA7A1)
                            : const Color(0xFFB3261E)),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900)),
          ),
        ]),
        const SizedBox(height: 7),
        Text(chosen,
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 12.5,
                height: 1.35,
                fontWeight: FontWeight.w600)),
        if (!correct) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: dark
                  ? Colors.white.withValues(alpha: .06)
                  : Colors.white.withValues(alpha: .8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n(context, 'CORRECT ANSWER', 'TAMANG SAGOT'),
                  style: TextStyle(
                      color: correct ? C.green : C.red,
                      fontSize: 9.5,
                      letterSpacing: .9,
                      fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 3),
                Text(
                  '${String.fromCharCode(65 + question.answer)}. '
                  '${question.optionsFor(tagalog)[question.answer]}',
                  style: TextStyle(
                      color: ink(context),
                      fontSize: 13,
                      fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(question.whyFor(tagalog),
                    style: TextStyle(
                        color: subText(context),
                        fontSize: 11.5,
                        height: 1.3,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ]),
    );
  }

  // ──────────────────────────── Result ────────────────────────────

  Widget _resultView() {
    final percent = (_score * 100 / _questions.length).round();
    final stars = percent >= 90
        ? 3
        : percent >= 60
            ? 2
            : percent >= 40
                ? 1
                : 0;
    final label = percent >= 90
        ? l10n(context, 'ACCELERATION MASTER!', 'DALUBHASA SA AKSELERASYON!')
        : percent >= 80
            ? l10n(context, 'GREAT JOB!', 'MAGALING!')
            : percent >= 60
                ? l10n(context, 'GOOD PROGRESS!', 'MAGANDANG PAG-UNLAD!')
                : l10n(
                    context, 'KEEP PRACTICING!', 'MAGPATULOY SA PAGSASANAY!');
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 22),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0A3D7E), _quizBlue]),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFFFD54A), width: 3),
            boxShadow: [
              BoxShadow(
                  color: _quizDeep.withValues(alpha: .35),
                  blurRadius: 16,
                  offset: const Offset(0, 6)),
            ],
          ),
          child: Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
              decoration: BoxDecoration(
                  color: C.yellow, borderRadius: BorderRadius.circular(999)),
              child: Text(
                  l10n(context, 'WEEK 1 COMPLETE', 'TAPOS ANG LINGGO 1'),
                  style: const TextStyle(
                      color: _quizInk,
                      fontSize: 10,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 10),
            const Icon(Icons.emoji_events_rounded,
                size: 62, color: Color(0xFFFFD54A)),
            const SizedBox(height: 4),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: AnimatedScale(
                    scale: i < stars ? 1 : .82,
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                        i < stars
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: i < stars
                            ? const Color(0xFFFFD54A)
                            : Colors.white.withValues(alpha: .45),
                        size: 40),
                  ),
                ),
            ]),
            const SizedBox(height: 8),
            Text('$_score / ${_questions.length}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    height: 1,
                    fontWeight: FontWeight.w900)),
            Text(l10n(context, 'CORRECT ANSWERS', 'TAMANG SAGOT'),
                style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(l10n(context, 'Accuracy  ', 'Katumpakan  '),
                    style: const TextStyle(
                        color: _quizInk,
                        fontSize: 12,
                        fontWeight: FontWeight.w800)),
                Text('$percent%',
                    style: TextStyle(
                        color: percent >= 60 ? C.green : C.orange,
                        fontSize: 19,
                        fontWeight: FontWeight.w900)),
              ]),
            ),
            const SizedBox(height: 10),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    height: 1.2,
                    fontWeight: FontWeight.w900)),
            if (percent < 60) ...[
              const SizedBox(height: 4),
              Text(
                  l10n(context, 'Review the Practice page, then try again.',
                      'Balikan ang Practice page, pagkatapos ay subukan muli.'),
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(color: Colors.white70, fontSize: 11.5)),
            ],
            const SizedBox(height: 10),
            const VehicleWidget(type: VehicleType.autoRickshaw, width: 110),
          ]),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: _MiniStat(
                icon: Icons.track_changes_rounded,
                value: '$percent%',
                label: l10n(context, 'ACCURACY', 'KATUMPAKAN'),
                color: C.teal),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _MiniStat(
                icon: Icons.star_rounded,
                value: '$stars/3',
                label: l10n(context, 'STARS', 'BITUIN'),
                color: C.yellow),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _MiniStat(
                icon: Icons.bolt_rounded,
                value: '$_score/${_questions.length}',
                label: l10n(context, 'SCORE', 'ISKOR'),
                color: C.blue),
          ),
        ]),
        const SizedBox(height: 14),
        _GradientButton(
          label: l10n(context, 'TRY AGAIN', 'SUBUKAN MULI'),
          icon: Icons.refresh_rounded,
          colors: const [Color(0xFFF08A3C), Color(0xFFF5A75A)],
          onTap: _retry,
        ),
        const SizedBox(height: 9),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            side: const BorderSide(color: _quizBlue, width: 1.8),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.home_rounded, color: _quizBlue, size: 19),
            const SizedBox(width: 7),
            Text(l10n(context, 'BACK TO MENU', 'BUMALIK SA MENU'),
                style: const TextStyle(
                    color: _quizBlue,
                    fontSize: 13.5,
                    letterSpacing: .6,
                    fontWeight: FontWeight.w900)),
          ]),
        ),
      ],
    );
  }
}

// ───────────────────────────── Shared bits ─────────────────────────────

class _QuizHero extends StatelessWidget {
  final int stars;
  const _QuizHero({required this.stars});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A3D7E), _quizBlue, Color(0xFF43AEF0)]),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: _quizDeep.withValues(alpha: .30),
              blurRadius: 14,
              offset: const Offset(0, 5)),
        ],
      ),
      child: Column(children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
                color: C.yellow, borderRadius: BorderRadius.circular(999)),
            child: Text(l10n(context, 'WEEK 1', 'LINGGO 1'),
                style: const TextStyle(
                    color: _quizInk,
                    fontSize: 9.5,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w900)),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .2),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white54, width: 1)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.quiz_rounded, color: Colors.white, size: 13),
              const SizedBox(width: 4),
              Text(l10n(context, '$stars QUESTIONS', '$stars TANONG'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      letterSpacing: .8,
                      fontWeight: FontWeight.w900)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        const _OutlineText('ACCELERATION',
            fontSize: 26, color: Colors.white, stroke: Color(0xFF062C5E)),
        const _OutlineText('QUIZ',
            fontSize: 40, color: Color(0xFFFFD54A), stroke: Color(0xFF062C5E)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
              color: _quizInk.withValues(alpha: .82),
              borderRadius: BorderRadius.circular(9)),
          child: Text(
              l10n(context, 'Test your understanding!',
                  'Subukan ang iyong pag-unawa!'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800)),
        ),
      ]),
    );
  }
}

class _OutlineText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color color;
  final Color stroke;
  const _OutlineText(this.text,
      {required this.fontSize, required this.color, required this.stroke});

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Stack(children: [
          Text(text,
              style: TextStyle(
                  fontSize: fontSize,
                  height: 1,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w900,
                  foreground: Paint()
                    ..style = PaintingStyle.stroke
                    ..strokeWidth = fontSize * .16
                    ..strokeJoin = StrokeJoin.round
                    ..color = stroke)),
          Text(text,
              style: TextStyle(
                  fontSize: fontSize,
                  height: 1,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w900,
                  color: color,
                  shadows: [
                    Shadow(
                        color: stroke.withValues(alpha: .5),
                        offset: const Offset(0, 3),
                        blurRadius: 0)
                  ])),
        ]),
      );
}

/// `a = (v_f − v_i) ÷ t` with real subscripts instead of underscores.
class _FormulaText extends StatelessWidget {
  final Color color;
  final double fontSize;
  const _FormulaText({required this.color, this.fontSize = 13});

  @override
  Widget build(BuildContext context) {
    final sub = TextStyle(
        fontSize: fontSize * .70, fontWeight: FontWeight.w900, color: color);
    return Text.rich(
      TextSpan(children: [
        const TextSpan(text: 'a = (v'),
        TextSpan(text: 'f', style: sub),
        const TextSpan(text: ' − v'),
        TextSpan(text: 'i', style: sub),
        const TextSpan(text: ') ÷ t'),
      ]),
      style: TextStyle(
          color: color, fontSize: fontSize, fontWeight: FontWeight.w900),
    );
  }
}

class _GradientButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;
  const _GradientButton(
      {required this.label,
      required this.icon,
      required this.colors,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                  color: colors.first.withValues(alpha: .38),
                  blurRadius: 12,
                  offset: const Offset(0, 5)),
            ],
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: Colors.white, size: 21),
            const SizedBox(width: 7),
            Text(label,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    letterSpacing: .8,
                    fontWeight: FontWeight.w900)),
          ]),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  const _MiniStat(
      {required this.icon,
      required this.value,
      required this.label,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: .45), width: 1.3),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 19),
        const SizedBox(height: 3),
        Text(value,
            style: TextStyle(
                color: ink(context),
                fontSize: 15,
                fontWeight: FontWeight.w900)),
        Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: subText(context),
                fontSize: 8.5,
                letterSpacing: .5,
                fontWeight: FontWeight.w800)),
      ]),
    );
  }
}
