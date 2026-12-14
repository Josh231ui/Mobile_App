import 'dart:math';

import 'package:flutter/material.dart';
import '../data/content.dart';
import '../services/online_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/session_page_navigation.dart';
import 'result_screen.dart';
import 'session_challenge_screen.dart';
import 'session_one_quiz_screen.dart';
import 'teacher_challenge_play_screen.dart';

/// Solo quiz — same flow as the original Challenge.
class IndividualChallengeScreen extends StatefulWidget {
  final int? sessionId;
  final String? stageTitle;
  final String? avoidFirstQuestion;
  const IndividualChallengeScreen({
    super.key,
    this.sessionId,
    this.stageTitle,
    this.avoidFirstQuestion,
  });

  @override
  State<IndividualChallengeScreen> createState() =>
      _IndividualChallengeScreenState();
}

class _IndividualChallengeScreenState extends State<IndividualChallengeScreen> {
  late final List<Quiz> _questions;
  int idx = 0;
  int score = 0;
  int? sel;
  final List<int> wrong = [];
  List<Quiz> get questions => _questions;

  bool get _shuffleSessionOneQuiz =>
      widget.sessionId == 1 && widget.stageTitle == 'Quiz';

  /// Teacher-made challenges replace the built-in quiz for this session.
  void _checkTeacherChallenges() async {
    final s = OnlineService.I.student;
    if (s == null || widget.sessionId == null) return;
    final list =
        await OnlineService.I.challengesForCode(s.classCode, widget.sessionId!);
    if (!mounted || list.isEmpty) return;
    goReplace(
        context,
        TeacherChallengePlayScreen(
            sessionId: widget.sessionId!,
            stageTitle: widget.stageTitle ?? 'Quiz'));
  }

  @override
  void initState() {
    super.initState();
    _checkTeacherChallenges();
    _questions = List<Quiz>.of(widget.sessionId == null
        ? quiz
        : sessionQuizzes[widget.sessionId] ?? quiz);
    if (_shuffleSessionOneQuiz) {
      _questions.shuffle(Random());
      final previousFirst = widget.avoidFirstQuestion;
      if (previousFirst != null &&
          _questions.length > 1 &&
          _questions.first.q == previousFirst) {
        final differentFirst =
            _questions.indexWhere((question) => question.q != previousFirst);
        final question = _questions.removeAt(differentFirst);
        _questions.insert(0, question);
      }
    }
  }

  void _pick(int i) {
    if (sel != null) return;
    final s = AppScope.of(context);
    s.click();
    final question = questions[idx];
    final correct = i == question.answer;
    setState(() {
      sel = i;
      if (correct) {
        score++;
      } else {
        wrong.add(question.lessonId);
      }
    });
  }

  void _next() {
    if (idx == questions.length - 1) {
      final s = AppScope.of(context);
      s.recordChallenge(score,
          total: questions.length, sessionId: widget.sessionId);
      if (widget.sessionId != null && widget.stageTitle == 'Quiz') {
        s.completeLesson(widget.sessionId!);
      }
      go(
        context,
        ResultScreen(
            score: score,
            total: questions.length,
            wrong: List<int>.of(wrong),
            sessionId: widget.sessionId,
            stageTitle: widget.stageTitle,
            firstQuestion: _shuffleSessionOneQuiz ? questions.first.q : null),
      );
    } else {
      setState(() {
        idx++;
        sel = null;
      });
    }
  }

  Widget _option(BuildContext context, Quiz q, int i) {
    Color bg = cardColor(context);
    Color? border;
    IconData? icon;
    if (sel != null) {
      if (i == q.answer) {
        bg = C.green.withValues(alpha: 0.18);
        border = C.green;
        icon = Icons.check_circle;
      } else if (i == sel) {
        bg = C.red.withValues(alpha: 0.15);
        border = C.red;
        icon = Icons.cancel;
      }
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () => _pick(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color:
                  border ?? (isDark(context) ? Colors.white12 : Colors.black12),
              width: border == null ? 1 : 2,
            ),
          ),
          child: Row(children: [
            Text('${String.fromCharCode(65 + i)}.',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(width: 10),
            Expanded(
                child: Text(q.optionsFor(AppScope.of(context).tagalog)[i],
                    style: const TextStyle(fontSize: 16))),
            if (icon != null) Icon(icon, color: border),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.sessionId == 1 && widget.stageTitle == 'Quiz') {
      return const SessionOneQuizScreen();
    }
    if (widget.sessionId == 2 && widget.stageTitle == 'Quiz') {
      return const SessionTwoQuizScreen(finalQuiz: true);
    }
    if (widget.sessionId == 3 && widget.stageTitle == 'Quiz') {
      return const SessionThreeQuizScreen(finalQuiz: true);
    }
    if (widget.sessionId == 4 && widget.stageTitle == 'Quiz') {
      return const SessionFourQuizScreen(finalQuiz: true);
    }
    if (widget.sessionId == 5 && widget.stageTitle == 'Quiz') {
      return const SessionFiveQuizScreen(finalQuiz: true);
    }
    if (widget.sessionId == 6 && widget.stageTitle == 'Quiz') {
      return const SessionSixQuizScreen(finalQuiz: true);
    }
    if (widget.sessionId == 7 && widget.stageTitle == 'Quiz') {
      return const _SessionSevenQuizScreen();
    }
    if (widget.sessionId == 8 && widget.stageTitle == 'Quiz') {
      return const _SessionEightQuizScreen();
    }
    final q = questions[idx];
    final tagalog = AppScope.of(context).tagalog;
    final answered = sel != null;
    final correct = answered && sel == q.answer;

    return Scaffold(
      appBar: AppBar(
          actions: const [SessionHomeButton()],
          title: Text(l10n(
              context,
              widget.sessionId == null
                  ? 'Acceleration Challenge'
                  : 'Session ${widget.sessionId} ${widget.stageTitle ?? 'Quiz'}',
              widget.sessionId == null
                  ? 'Hamon sa Akselerasyon'
                  : 'Sesyon ${widget.sessionId}: ${widget.stageTitle ?? 'Pagsusulit'}'))),
      bottomNavigationBar: widget.sessionId == null
          ? null
          : SessionPageNavigationBar(
              sessionId: widget.sessionId!,
              currentPage: widget.stageTitle == 'Challenge'
                  ? SessionPage.challenge
                  : SessionPage.quiz,
            ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
          child: Column(children: [
            AnimatedBar(
                value: (idx + (answered ? 1 : 0)) / questions.length,
                color: C.green),
            const SizedBox(height: 6),
            Text(
                l10n(context, 'Question ${idx + 1} of ${questions.length}',
                    'Tanong ${idx + 1} sa ${questions.length}'),
                style: TextStyle(color: subText(context))),
          ]),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                        begin: const Offset(0.15, 0), end: Offset.zero)
                    .animate(anim),
                child: child,
              ),
            ),
            child: ListView(
              key: ValueKey(idx),
              padding: const EdgeInsets.all(18),
              children: [
                Text(q.questionFor(tagalog),
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        height: 1.4)),
                const SizedBox(height: 16),
                for (int i = 0; i < q.options.length; i++)
                  _option(context, q, i),
                if (answered)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color:
                          (correct ? C.green : C.red).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              correct
                                  ? l10n(context, 'Correct!', 'Tama!')
                                  : l10n(
                                      context, 'Not quite.', 'Hindi pa tama.'),
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: correct ? C.green : C.red)),
                          const SizedBox(height: 4),
                          Text(q.whyFor(tagalog),
                              style: const TextStyle(height: 1.4)),
                        ]),
                  ),
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
            child: BigButton(
              idx == questions.length - 1
                  ? l10n(context, 'FINISH', 'TAPUSIN')
                  : l10n(context, 'NEXT', 'SUSUNOD'),
              color: C.orange,
              onTap: answered ? _next : null,
            ),
          ),
        ),
      ]),
    );
  }
}

class _SessionSevenQuizScreen extends StatefulWidget {
  const _SessionSevenQuizScreen();

  @override
  State<_SessionSevenQuizScreen> createState() =>
      _SessionSevenQuizScreenState();
}

class _SessionSevenQuizScreenState extends State<_SessionSevenQuizScreen> {
  final Map<int, int> _answers = {};
  final ScrollController _scroll = ScrollController();
  bool _playing = false;
  bool _checked = false;

  List<Quiz> get _questions => sessionQuizzes[7]!;

  static const _vehicles = ['🏍️', '🚌', '🚴', '⚽', '✈️'];
  static const _accents = [C.blue, C.green, C.orange, C.purple, C.teal];
  static const _optionTints = [
    Color(0xFFEAF4FF),
    Color(0xFFE8F8EF),
    Color(0xFFFFF2E2),
    Color(0xFFF2ECFF),
  ];

  bool get _allAnswered => _answers.length == _questions.length;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _pick(int questionIndex, int option) {
    if (_checked) return;
    AppScope.of(context).click();
    setState(() => _answers[questionIndex] = option);
  }

  void _checkAnswers() {
    if (!_allAnswered || _checked) return;
    AppScope.of(context).click();
    setState(() => _checked = true);
    if (AppScope.of(context).animation) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) {
          _scroll.animateTo(
            0,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
          );
        }
      });
    }
  }

  void _tryAgain() {
    AppScope.of(context).click();
    setState(() {
      _answers.clear();
      _checked = false;
    });
    if (AppScope.of(context).animation && _scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _finish() {
    if (!_checked) return;
    final score = _answers.entries
        .where((entry) => _questions[entry.key].answer == entry.value)
        .length;
    final wrong = _answers.entries
        .where((entry) => _questions[entry.key].answer != entry.value)
        .map((entry) => _questions[entry.key].lessonId)
        .toList();
    final state = AppScope.of(context);
    state.recordChallenge(score, total: _questions.length, sessionId: 7);
    state.completeLesson(7);
    go(
      context,
      ResultScreen(
        score: score,
        total: _questions.length,
        wrong: wrong,
        sessionId: 7,
        stageTitle: 'Quiz',
      ),
    );
  }

  void _start() => setState(() => _playing = true);

  Widget _banner() {
    return Row(children: [
      Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
            color: C.yellow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white, width: 2)),
        child: const Center(child: Text('📋', style: TextStyle(fontSize: 21))),
      ),
      const SizedBox(width: 9),
      Expanded(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                  text: l10n(context, 'QUIZ: ', 'PAGSUSULIT: '),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900)),
              TextSpan(
                  text: l10n(context, 'Real-Life Acceleration',
                      'Akselerasyon sa Tunay na Buhay'),
                  style: const TextStyle(
                      color: C.red,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      height: 1.05)),
            ],
          ),
        ),
      ),
      const SizedBox(width: 9),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
            color: const Color(0xFF1E7BD6),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Colors.white, width: 1.5)),
        child: Row(children: [
          const Text('🏁', style: TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(l10n(context, 'SESSION 7', 'SESYON 7'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900)),
        ]),
      ),
    ]);
  }

  Widget _ribbon() => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
            color: C.yellow, borderRadius: BorderRadius.circular(11)),
        child: Text(
            l10n(context, 'Answer all 5 questions, then tap CHECK ANSWERS.',
                'Sagutin ang lahat ng 5 tanong, pagkatapos ay pindutin ang SURIIN ANG MGA SAGOT.'),
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: C.navy, fontSize: 13.2, fontWeight: FontWeight.w900)),
      );

  Widget _introChip(String en, String tl) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF7FD),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFBFE4F4)),
        ),
        child: Text(
          l10n(context, en, tl),
          style: const TextStyle(
              color: C.navy, fontSize: 10.5, fontWeight: FontWeight.w900),
        ),
      );

  Widget _introBody(BuildContext context, bool tagalog) {
    return ListView(
        padding: const EdgeInsets.fromLTRB(9, 12, 9, 14),
        children: [
          _banner(),
          const SizedBox(height: 10),
          _ribbon(),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF7FD),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text('🧠', style: TextStyle(fontSize: 31)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n(context, 'Motion Check', 'Pagsusuri ng Paggalaw'),
                    style: const TextStyle(
                        color: C.navy,
                        fontSize: 20,
                        fontWeight: FontWeight.w900),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              Text(
                  l10n(
                      context,
                      'Five color-coded questions about speed, velocity, and acceleration. Answer them all, tap Check Answers, and review the explanations.',
                      'Limang makukulay na tanong tungkol sa speed, velocity, at acceleration. Sagutin lahat, pindutin ang Check Answers, at suriin ang mga paliwanag.'),
                  style: TextStyle(
                      color: Colors.grey.shade700, fontSize: 15, height: 1.45)),
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _introChip('5 QUESTIONS', '5 TANONG'),
                _introChip('MC + TRUE/FALSE', 'MC + TAMA/MALI'),
                _introChip('CHECK ANSWERS', 'SURIIN ANG MGA SAGOT'),
              ]),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _start,
                  style: FilledButton.styleFrom(
                      backgroundColor: C.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15))),
                  child: Text(l10n(context, 'START QUIZ!', 'SIMULAN ANG QUIZ!'),
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w900)),
                ),
              ),
            ]),
          ),
        ]);
  }

  Widget _quizBody(BuildContext context, bool tagalog) {
    final answered = _answers.length;
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 16),
      children: [
        _banner(),
        const SizedBox(height: 10),
        _ribbon(),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: AnimatedBar(
              value: answered / _questions.length,
              color: _checked ? C.green : C.yellow,
            ),
          ),
          const SizedBox(width: 8),
          Text(
              l10n(context, '$answered OF ${_questions.length}',
                  '$answered SA ${_questions.length}'),
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 12)),
        ]),
        const SizedBox(height: 12),
        if (_checked) ...[
          _scoreCard(context, tagalog),
          const SizedBox(height: 12),
        ],
        for (var i = 0; i < _questions.length; i++) ...[
          _questionPanel(context, i, tagalog),
          if (i != _questions.length - 1) const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        Text(
          _checked
              ? l10n(
                  context,
                  'Review your answers, then tap FINISH QUIZ or TRY AGAIN.',
                  'Suriin ang mga sagot, pagkatapos ay pindutin ang FINISH QUIZ o TRY AGAIN.')
              : _allAnswered
                  ? l10n(
                      context,
                      'All questions answered! Tap CHECK ANSWERS below.',
                      'Nasagot na lahat! Pindutin ang CHECK ANSWERS sa ibaba.')
                  : l10n(
                      context,
                      'Answer all ${_questions.length} questions to enable CHECK ANSWERS.',
                      'Sagutin ang lahat ng ${_questions.length} tanong para ma-enable ang CHECK ANSWERS.'),
          textAlign: TextAlign.center,
          style: TextStyle(
              color: Colors.white.withValues(alpha: .9),
              fontSize: 12,
              fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _scoreCard(BuildContext context, bool tagalog) {
    final score = _answers.entries
        .where((entry) => _questions[entry.key].answer == entry.value)
        .length;
    final perfect = score == _questions.length;
    final color = perfect
        ? C.green
        : score >= 3
            ? C.orange
            : C.red;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
      ),
      child: Row(children: [
        Container(
          width: 50,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Text('$score',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  l10n(context, 'You got $score out of ${_questions.length}.',
                      'Nakuha mo ang $score sa ${_questions.length}.'),
                  style: const TextStyle(
                      color: C.navy,
                      fontSize: 16,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(
                  perfect
                      ? l10n(
                          context, 'Perfect score! 🎉', 'Perpektong iskor! 🎉')
                      : l10n(
                          context,
                          'Review the green and red panels below. Try again if you want a better score.',
                          'Suriin ang berde at pulang panel sa ibaba. Subukan muli kung gusto mo ng mas mataas na iskor.'),
                  style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 12.5,
                      height: 1.3,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    return Scaffold(
      appBar: AppBar(
        actions: const [SessionHomeButton()],
        title: Text(l10n(context, 'Session 7 · Quiz', 'Sesyon 7 · Pagsusulit')),
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF064295),
        ),
        child: _playing
            ? _quizBody(context, tagalog)
            : _introBody(context, tagalog),
      ),
      bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
        if (_playing)
          Container(
            color: const Color(0xFF064295),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 5, 10, 8),
                child: _checked
                    ? Row(children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton(
                              onPressed: _tryAgain,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                side: const BorderSide(
                                    color: Colors.white, width: 1.5),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                    l10n(context, 'TRY AGAIN', 'SUBUKAN MULI'),
                                    style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: BigButton(
                            l10n(context, 'FINISH QUIZ', 'TAPUSIN'),
                            color: C.orange,
                            icon: Icons.flag_rounded,
                            onTap: _finish,
                          ),
                        ),
                      ])
                    : BigButton(
                        l10n(context, 'CHECK ANSWERS', 'SURIIN ANG MGA SAGOT'),
                        color: C.orange,
                        icon: Icons.fact_check_rounded,
                        onTap: _allAnswered ? _checkAnswers : null,
                      ),
              ),
            ),
          ),
        const SessionPageNavigationBar(
          sessionId: 7,
          currentPage: SessionPage.quiz,
        ),
      ]),
    );
  }

  Widget _questionPanel(BuildContext context, int index, bool tagalog) {
    final question = _questions[index];
    final accent = _accents[index % _accents.length];
    final selected = _answers[index];
    final isTrueFalse = question.options.length == 2;
    final correct = selected == question.answer;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: .55), width: 2),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33002F72), blurRadius: 5, offset: Offset(0, 2))
        ],
      ),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          color: accent,
          child: Row(children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
              child: Text('${index + 1}',
                  style: TextStyle(
                      color: accent,
                      fontSize: 15,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                  l10n(context, 'QUESTION ${index + 1}', 'TANONG ${index + 1}'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .4)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .22),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: .55)),
              ),
              child: Text(
                  isTrueFalse
                      ? l10n(context, 'TRUE / FALSE', 'TAMA / MALI')
                      : l10n(context, 'MULTIPLE CHOICE', 'PAGPIPILIAN'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900)),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 58,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: accent.withValues(alpha: .3)),
                ),
                child: Text(_vehicles[index % _vehicles.length],
                    style: const TextStyle(fontSize: 33)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(question.questionFor(tagalog),
                    style: const TextStyle(
                        color: C.navy,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        height: 1.25)),
              ),
            ]),
            const SizedBox(height: 12),
            if (isTrueFalse)
              Row(children: [
                Expanded(
                    child: _tfButton(context, index, question, 0, tagalog)),
                const SizedBox(width: 10),
                Expanded(
                    child: _tfButton(context, index, question, 1, tagalog)),
              ])
            else
              for (var option = 0;
                  option < question.options.length;
                  option++) ...[
                _optionButton(context, index, question, option, tagalog),
                if (option != question.options.length - 1)
                  const SizedBox(height: 8),
              ],
            if (_checked) ...[
              const SizedBox(height: 10),
              _feedback(context, question, correct, tagalog),
            ],
          ]),
        ),
      ]),
    );
  }

  Widget _optionButton(BuildContext context, int questionIndex, Quiz question,
      int option, bool tagalog) {
    final selected = _answers[questionIndex] == option;
    final isCorrect = option == question.answer;
    final showResult = _checked;
    final wrongSelected = showResult && selected && !isCorrect;
    final accent = _accents[questionIndex % _accents.length];

    final Color background;
    final Color foreground;
    final Color border;
    if (!showResult) {
      background =
          selected ? accent : _optionTints[option % _optionTints.length];
      foreground = selected ? Colors.white : C.navy;
      border = selected ? accent : const Color(0xFFC9D9E8);
    } else if (isCorrect) {
      background = C.answerGreen;
      foreground = Colors.white;
      border = C.answerGreen;
    } else if (wrongSelected) {
      background = C.answerRed;
      foreground = Colors.white;
      border = C.answerRed;
    } else {
      background = Colors.white;
      foreground = C.navy.withValues(alpha: .72);
      border = const Color(0xFFD8E2EC);
    }

    final letterColor =
        showResult && (isCorrect || wrongSelected) ? Colors.white : accent;
    final letterBackground = showResult && (isCorrect || wrongSelected)
        ? Colors.white.withValues(alpha: .22)
        : Colors.white;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _checked ? null : () => _pick(questionIndex, option),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: AppScope.of(context).animation
              ? const Duration(milliseconds: 180)
              : Duration.zero,
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: border,
              width: selected || (showResult && (isCorrect || wrongSelected))
                  ? 2
                  : 1.2,
            ),
          ),
          child: Row(children: [
            Container(
              width: 27,
              height: 27,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: letterBackground,
                shape: BoxShape.circle,
                border: Border.all(color: letterColor.withValues(alpha: .35)),
              ),
              child: Text(String.fromCharCode(65 + option),
                  style: TextStyle(
                      color: letterColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(question.optionsFor(tagalog)[option],
                  style: TextStyle(
                      color: foreground,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.2)),
            ),
            if (showResult && isCorrect)
              const Icon(Icons.check_circle_rounded,
                  color: Colors.white, size: 19),
            if (wrongSelected)
              const Icon(Icons.cancel_rounded, color: Colors.white, size: 19),
          ]),
        ),
      ),
    );
  }

  Widget _tfButton(BuildContext context, int questionIndex, Quiz question,
      int option, bool tagalog) {
    final selected = _answers[questionIndex] == option;
    final isCorrect = option == question.answer;
    final showResult = _checked;
    final wrongSelected = showResult && selected && !isCorrect;
    final base = option == 0 ? C.green : C.red;

    final Color background;
    final Color foreground;
    final Color border;
    if (!showResult) {
      background = selected ? base : base.withValues(alpha: .10);
      foreground = selected ? Colors.white : C.navy;
      border = base.withValues(alpha: selected ? 1.0 : .55);
    } else if (isCorrect) {
      background = C.answerGreen;
      foreground = Colors.white;
      border = C.answerGreen;
    } else if (wrongSelected) {
      background = C.answerRed;
      foreground = Colors.white;
      border = C.answerRed;
    } else {
      background = Colors.white;
      foreground = C.navy.withValues(alpha: .65);
      border = const Color(0xFFD8E2EC);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _checked ? null : () => _pick(questionIndex, option),
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: AppScope.of(context).animation
              ? const Duration(milliseconds: 180)
              : Duration.zero,
          height: 62,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: border,
              width: selected || (showResult && (isCorrect || wrongSelected))
                  ? 2.5
                  : 1.5,
            ),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(option == 0 ? Icons.check_rounded : Icons.close_rounded,
                color: foreground, size: 24),
            const SizedBox(width: 8),
            Text(question.optionsFor(tagalog)[option].toUpperCase(),
                style: TextStyle(
                    color: foreground,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .4)),
          ]),
        ),
      ),
    );
  }

  Widget _feedback(
      BuildContext context, Quiz question, bool correct, bool tagalog) {
    final color = correct ? C.green : C.red;
    final correctAnswer = question.options.length == 2
        ? question.optionsFor(tagalog)[question.answer]
        : '${String.fromCharCode(65 + question.answer)}. '
            '${question.optionsFor(tagalog)[question.answer]}';
    final correctAnswerTl = question.options.length == 2
        ? question.optionsFor(true)[question.answer]
        : '${String.fromCharCode(65 + question.answer)}. '
            '${question.optionsFor(true)[question.answer]}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: .45)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(correct ? Icons.check_circle_rounded : Icons.info_rounded,
            color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                correct
                    ? l10n(context, 'Correct!', 'Tama!')
                    : l10n(context, 'Not quite.', 'Hindi tama.'),
                style: TextStyle(
                    color: color, fontSize: 13, fontWeight: FontWeight.w900)),
            if (!correct) ...[
              const SizedBox(height: 2),
              Text(
                  l10n(context, 'Correct answer: $correctAnswer',
                      'Tamang sagot: $correctAnswerTl'),
                  style: TextStyle(
                      color: color, fontSize: 12, fontWeight: FontWeight.w800)),
            ],
            const SizedBox(height: 3),
            Text(question.whyFor(tagalog),
                style: TextStyle(
                    color: C.navy.withValues(alpha: .82),
                    fontSize: 12.5,
                    height: 1.3,
                    fontWeight: FontWeight.w600)),
          ]),
        ),
      ]),
    );
  }
}

class _SessionEightQuizScreen extends StatefulWidget {
  const _SessionEightQuizScreen();

  @override
  State<_SessionEightQuizScreen> createState() =>
      _SessionEightQuizScreenState();
}

class _SessionEightQuizScreenState extends State<_SessionEightQuizScreen> {
  final Map<int, int> _answers = {};
  int _index = 0;
  bool _playing = false;
  List<Quiz> get _questions => sessionQuizzes[8]!;

  static const _vehicles = [
    VehicleType.car,
    VehicleType.car,
    null,
    VehicleType.motorcycle,
    null,
    null,
    null,
    null,
    VehicleType.train,
    null,
  ];

  void _start() => setState(() => _playing = true);

  Widget _banner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFF087BEA),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(
              color: Color(0x55002055), blurRadius: 5, offset: Offset(0, 3))
        ],
      ),
      child: Row(children: [
        const Icon(Icons.emoji_events_rounded,
            color: Color(0xFFFFD83D), size: 36),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n(context, 'FINAL QUIZ', 'PINAL NA PAGSUSULIT'),
                  style: const TextStyle(
                      color: Color(0xFFFFEB27),
                      fontSize: 19,
                      height: 1,
                      fontWeight: FontWeight.w900,
                      shadows: [
                        Shadow(
                            color: Color(0xFF173B82),
                            offset: Offset(1, 2),
                            blurRadius: 1)
                      ])),
              Text(
                  l10n(context, 'ACCELERATION MASTERY',
                      'PAGKAKAUNAWA SA AKSELERASYON'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      height: 1.05,
                      fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _ribbon() => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7C9),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: const Color(0xFFFFC844), width: 1.5),
        ),
        child: Text(
          l10n(
              context,
              'Choose the best answer. Write the letter of the correct answer.',
              'Piliin ang pinakamahusay na sagot. Isulat ang titik ng tamang sagot.'),
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: C.navy, fontSize: 11.5, fontWeight: FontWeight.w800),
        ),
      );

  Widget _introBody(BuildContext context, bool tagalog) {
    return ListView(
        padding: const EdgeInsets.fromLTRB(9, 10, 9, 12),
        children: [
          _banner(),
          const SizedBox(height: 8),
          _ribbon(),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  l10n(
                      context,
                      'One question shows at a time — start with Question 1 and keep going until Question 10!',
                      'Isang tanong ang ipapakita sa isang beses — simulan sa Tanong 1 at ituloy hanggang Tanong 10!'),
                  style: TextStyle(
                      color: Colors.grey.shade700, fontSize: 15, height: 1.45)),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _start,
                  style: FilledButton.styleFrom(
                      backgroundColor: C.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15))),
                  child: Text(l10n(context, 'START QUIZ!', 'SIMULAN ANG QUIZ!'),
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w900)),
                ),
              ),
            ]),
          ),
        ]);
  }

  void _back() {
    if (_index == 0) return;
    setState(() => _index--);
  }

  void _onNext() {
    AppScope.of(context).click();
    if (_index == _questions.length - 1) {
      _finish();
      return;
    }
    setState(() => _index++);
  }

  void _pick(int questionIndex, int option) {
    if (_answers.containsKey(questionIndex)) return;
    AppScope.of(context).click();
    setState(() => _answers[questionIndex] = option);
  }

  void _finish() {
    final score = _answers.entries
        .where((entry) => _questions[entry.key].answer == entry.value)
        .length;
    final wrong = _answers.entries
        .where((entry) => _questions[entry.key].answer != entry.value)
        .map((entry) => _questions[entry.key].lessonId)
        .toList();
    final state = AppScope.of(context);
    state.recordChallenge(score, total: _questions.length, sessionId: 8);
    state.completeLesson(8);
    go(
      context,
      ResultScreen(
        score: score,
        total: _questions.length,
        wrong: wrong,
        sessionId: 8,
        stageTitle: 'Quiz',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    final answered = _answers.containsKey(_index);
    final last = _index == _questions.length - 1;
    return Scaffold(
      appBar: AppBar(
        actions: const [SessionHomeButton()],
        title: Text(l10n(context, 'Session 8 · Final Quiz',
            'Sesyon 8 · Pinal na Pagsusulit')),
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF063D88),
        ),
        child: _playing
            ? _quizBody(context, tagalog)
            : _introBody(context, tagalog),
      ),
      bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
        if (_playing)
          Container(
            color: const Color(0xFF063D88),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 5, 10, 8),
                child: Row(children: [
                  if (_index > 0) ...[
                    SizedBox(
                      height: 48,
                      child: FilledButton(
                        onPressed: _back,
                        style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: C.navy,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14))),
                        child: Text(l10n(context, 'BACK', 'BALIK'),
                            style:
                                const TextStyle(fontWeight: FontWeight.w900)),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: BigButton(
                      last
                          ? l10n(
                              context, 'FINISH QUIZ', 'TAPUSIN ANG PAGSUSULIT')
                          : l10n(context, 'NEXT QUESTION', 'SUSUNOD NA TANONG'),
                      color: C.orange,
                      onTap: answered ? _onNext : null,
                    ),
                  ),
                ]),
              ),
            ),
          ),
        const SessionPageNavigationBar(
          sessionId: 8,
          currentPage: SessionPage.quiz,
        ),
      ]),
    );
  }

  Widget _quizBody(BuildContext context, bool tagalog) {
    return LayoutBuilder(builder: (context, constraints) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 22),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _banner(),
                const SizedBox(height: 8),
                _ribbon(),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: AnimatedBar(
                      value: (_index + (_answers.containsKey(_index) ? 1 : 0)) /
                          _questions.length,
                      color: C.green,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                      l10n(context, '${_index + 1} OF ${_questions.length}',
                          '${_index + 1} SA ${_questions.length}'),
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 12)),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: Container(
                      height: 28,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                          color: const Color(0xFF073978),
                          borderRadius: BorderRadius.circular(20)),
                      child: Row(children: [
                        const Icon(Icons.star_rounded,
                            color: Color(0xFFFFD83D), size: 17),
                        const SizedBox(width: 4),
                        Text(l10n(context, 'SCORE', 'ISKOR'),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800)),
                        const Spacer(),
                        Text(
                            '${_answers.entries.where((entry) => _questions[entry.key].answer == entry.value).length}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w900)),
                      ]),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Container(
                      height: 28,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                          color: const Color(0xFF073978),
                          borderRadius: BorderRadius.circular(20)),
                      child: Row(children: [
                        const Icon(Icons.check_circle_rounded,
                            color: Color(0xFF61E595), size: 15),
                        const SizedBox(width: 4),
                        Text(l10n(context, 'ANSWERED', 'NASAGUTAN'),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800)),
                        const Spacer(),
                        Text('${_answers.length}/${_questions.length}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w900)),
                      ]),
                    ),
                  ),
                ]),
                const Spacer(),
                _questionCard(context, _index, tagalog),
                const Spacer(),
                Container(
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: const Color(0xFF073978),
                      borderRadius: BorderRadius.circular(10)),
                  child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.flag_rounded, color: Colors.white, size: 18),
                        SizedBox(width: 5),
                        Icon(Icons.emoji_events_rounded,
                            color: Color(0xFFFFD83D), size: 22),
                      ]),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _questionCard(BuildContext context, int index, bool tagalog) {
    final question = _questions[index];
    final selected = _answers[index];
    final accent = [C.red, C.blue, C.green, C.purple, C.orange][index % 5];
    final dark = isDark(context);
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF171D33) : const Color(0xFFFFFCF1),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: accent, width: 1.4),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33002055), blurRadius: 3, offset: Offset(0, 2))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(
              radius: 14,
              backgroundColor: accent,
              child: Text('${index + 1}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w900))),
          const SizedBox(width: 7),
          Expanded(
            child: Text(question.questionFor(tagalog),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: dark ? Colors.white : C.navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    height: 1.25)),
          ),
        ]),
        if (_vehicles[index] != null || [2, 4, 5, 6, 7, 9].contains(index)) ...[
          const SizedBox(height: 6),
          SizedBox(
            height: index == 5 ? 62 : 50,
            child: Center(
              child: _vehicles[index] != null
                  ? VehicleWidget(type: _vehicles[index]!, width: 72)
                  : _illustration(index, accent),
            ),
          ),
        ],
        const SizedBox(height: 10),
        for (var option = 0; option < question.options.length; option++) ...[
          SizedBox(
            height: 64,
            child: _answerTile(question, index, option, selected, tagalog),
          ),
          if (option != question.options.length - 1) const SizedBox(height: 7),
        ],
      ]),
    );
  }

  Widget _answerTile(
      Quiz question, int index, int option, int? selected, bool tagalog) {
    final isSelected = selected == option;
    final isCorrect = selected != null && option == question.answer;
    final answered = selected != null;
    final bg = !answered
        ? C.amber
        : isCorrect
            ? C.answerGreen
            : isSelected
                ? C.answerRed
                : C.amber.withValues(alpha: .35);
    final fg = !answered
        ? C.navy
        : (isCorrect || isSelected)
            ? Colors.white
            : C.navy.withValues(alpha: .55);
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: answered ? null : () => _pick(index, option),
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
          child: Row(children: [
            CircleAvatar(
                radius: 12,
                backgroundColor: Colors.white,
                child: Text(String.fromCharCode(65 + option),
                    style: const TextStyle(
                        color: C.navy,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900))),
            const SizedBox(width: 7),
            Expanded(
                child: Text(question.optionsFor(tagalog)[option],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: fg,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        height: 1.15))),
            if (answered && isCorrect)
              const Icon(Icons.check_rounded, color: Colors.white, size: 16),
            if (answered && isSelected && !isCorrect)
              const Icon(Icons.close_rounded, color: Colors.white, size: 16),
          ]),
        ),
      ),
    );
  }

  Widget _illustration(int index, Color accent) {
    if (index == 5) {
      return const SizedBox(
        width: 190,
        height: 62,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            VehicleWidget(type: VehicleType.car, width: 66),
            VehicleWidget(type: VehicleType.bicycle, width: 62),
            VehicleWidget(type: VehicleType.bus, width: 60),
          ],
        ),
      );
    }
    if (index == 6) {
      return const VehicleWidget(type: VehicleType.bicycle, width: 70);
    }
    if (index == 7) {
      return const VehicleWidget(type: VehicleType.car, width: 70);
    }
    return SizedBox(
      width: 66,
      height: 46,
      child: CustomPaint(
        painter: _QuizScienceIllustrationPainter(kind: index, color: accent),
      ),
    );
  }
}

class _QuizScienceIllustrationPainter extends CustomPainter {
  final int kind;
  final Color color;

  const _QuizScienceIllustrationPainter(
      {required this.kind, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final axis = Paint()
      ..color = const Color(0xFF425B78)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final line = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    if (kind == 2) {
      final center = Offset(size.width * .53, size.height * .68);
      final radius = size.height * .42;
      canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius), pi, pi, false, line);
      canvas.drawLine(center,
          Offset(center.dx + radius * .58, center.dy - radius * .55), line);
      canvas.drawCircle(center, 2.2, Paint()..color = const Color(0xFF263B56));
      for (var tick = 0; tick <= 4; tick++) {
        final angle = pi + pi * tick / 4;
        final outer = Offset(
            center.dx + radius * cos(angle), center.dy + radius * sin(angle));
        final inner = Offset(center.dx + (radius - 3) * cos(angle),
            center.dy + (radius - 3) * sin(angle));
        canvas.drawLine(inner, outer, axis);
      }
      return;
    }

    const left = 4.0;
    final right = size.width - 3;
    const top = 3.0;
    final bottom = size.height - 3;
    canvas.drawLine(const Offset(left, top), Offset(left, bottom), axis);
    canvas.drawLine(Offset(left, bottom), Offset(right, bottom), axis);
    final startY = kind == 9 ? top + 2 : bottom - size.height * .42;
    final endY = kind == 4
        ? startY
        : kind == 9
            ? bottom - 2
            : top + 4;
    final path = Path()
      ..moveTo(left + 2, startY)
      ..lineTo(right - 2, endY);
    canvas.drawPath(path, line);
    canvas.drawCircle(Offset(right - 2, endY), 2.2, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_QuizScienceIllustrationPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.color != color;
}
