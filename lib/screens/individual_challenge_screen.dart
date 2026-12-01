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
    // Feed the adaptive model one data point per question.
    s.recordAttempt(
      lessonId: question.lessonId,
      correct: correct,
      source: widget.sessionId == null ? 'quiz' : 'session',
    );
    setState(() {
      sel = i;
      if (correct) {
        score++;
      } else {
        wrong.add(question.lessonId);
      }
    });
    // In the mixed quiz, re-order the remaining questions toward the skills
    // that are most useful to practise next.
    if (widget.sessionId == null) _adaptRemaining();
  }

  void _adaptRemaining() {
    final remaining = questions.length - idx - 1;
    if (remaining <= 0) return;
    final ordered = AppScope.of(context)
        .adaptiveOrder(_questions.sublist(idx + 1));
    setState(() {
      _questions.replaceRange(idx + 1, _questions.length, ordered);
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
  int _index = 0;
  bool _playing = false;
  List<Quiz> get _questions => sessionQuizzes[7]!;

  static const _vehicles = ['🏍️', '🚌', '🚴', '⚽', '✈️'];

  void _pick(int questionIndex, int option) {
    if (_answers.containsKey(questionIndex)) return;
    AppScope.of(context).click();
    final question = _questions[questionIndex];
    AppScope.of(context).recordAttempt(
        lessonId: question.lessonId,
        correct: option == question.answer,
        source: 'quiz');
    setState(() => _answers[questionIndex] = option);
  }

  void _back() {
    if (_index == 0) return;
    setState(() => _index--);
  }

  void _onNext() {
    final s = AppScope.of(context);
    s.click();
    if (_index == _questions.length - 1) {
      _finish();
      return;
    }
    setState(() => _index++);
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
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
            color: C.yellow, borderRadius: BorderRadius.circular(11)),
        child: Text(
            l10n(context, 'Choose the best answer for each question.',
                'Piliin ang pinakamahusay na sagot sa bawat tanong.'),
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: C.navy, fontSize: 13.5, fontWeight: FontWeight.w900)),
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
              Text(
                  l10n(
                      context,
                      'One question shows at a time — start with Question 1 and keep going until Question 5!',
                      'Isang tanong ang ipapakita sa isang beses — simulan sa Tanong 1 at ituloy hanggang Tanong 5!'),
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

  Widget _quizBody(BuildContext context, bool tagalog) {
    final answered = _answers.containsKey(_index);
    return LayoutBuilder(builder: (context, constraints) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 24),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _banner(),
                const SizedBox(height: 10),
                _ribbon(),
                const SizedBox(height: 9),
                Row(children: [
                  Expanded(
                    child: AnimatedBar(
                      value: (_index + (answered ? 1 : 0)) / _questions.length,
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
                const Spacer(),
                _questionCard(context, _index, tagalog),
                const Spacer(),
                Container(
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0757A9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.flag_rounded, color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Icon(Icons.emoji_events_rounded,
                            color: Color(0xFFFFD343), size: 29),
                      ]),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    final answered = _answers.containsKey(_index);
    final last = _index == _questions.length - 1;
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
          sessionId: 7,
          currentPage: SessionPage.quiz,
        ),
      ]),
    );
  }

  Widget _questionCard(BuildContext context, int index, bool tagalog) {
    final question = _questions[index];
    final selected = _answers[index];
    final dark = isDark(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF171D33) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF78D9F4), width: 1.5),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33002F72), blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration:
                const BoxDecoration(color: C.blue, shape: BoxShape.circle),
            child: Text('${index + 1}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 8),
          Container(
            width: 78,
            height: 66,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: dark ? const Color(0xFF223052) : const Color(0xFFEAF7FD),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(_vehicles[index], style: const TextStyle(fontSize: 46)),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(question.questionFor(tagalog),
                style: TextStyle(
                    color: dark ? Colors.white : C.navy,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    height: 1.25)),
          ),
        ]),
        const SizedBox(height: 6),
        for (var option = 0; option < question.options.length; option++) ...[
          SizedBox(
            height: 66,
            child: _answerButton(
                context, question, index, option, selected, tagalog),
          ),
          if (option != question.options.length - 1) const SizedBox(height: 8),
        ],
        if (selected != null) ...[
          const SizedBox(height: 5),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              selected == question.answer
                  ? l10n(context, 'Correct! ${question.whyFor(tagalog)}',
                      'Tama! ${question.whyFor(true)}')
                  : l10n(context, 'Review: ${question.whyFor(tagalog)}',
                      'Paliwanag: ${question.whyFor(true)}'),
              style: TextStyle(
                  color: selected == question.answer
                      ? const Color(0xFF16834F)
                      : const Color(0xFF9B5B19),
                  fontSize: 13,
                  fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ]),
    );
  }

  Widget _answerButton(BuildContext context, Quiz question, int questionIndex,
      int option, int? selected, bool tagalog) {
    final isAnswer = option == question.answer;
    final isSelected = option == selected;
    final dark = isDark(context);
    final background = selected == null
        ? dark
            ? const Color(0xFF223052)
            : const Color(0xFFF1F8FF)
        : isAnswer
            ? const Color(0xFFDDF5E5)
            : isSelected
                ? const Color(0xFFFFE2E4)
                : dark
                    ? const Color(0xFF223052)
                    : const Color(0xFFF1F8FF);
    final letterColor = [C.blue, C.orange, C.green, C.purple][option % 4];
    final tileBorder = dark ? const Color(0xFF3A4666) : const Color(0xFFD4E0ED);
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: selected == null ? () => _pick(questionIndex, option) : null,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected != null && (isAnswer || isSelected)
                  ? isAnswer
                      ? C.green
                      : C.red
                  : tileBorder,
            ),
          ),
          child: Row(children: [
            CircleAvatar(
              radius: 13,
              backgroundColor: letterColor,
              child: Text(String.fromCharCode(65 + option),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(question.optionsFor(tagalog)[option],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: dark ? Colors.white : C.navy,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.15)),
            ),
            if (selected != null && isAnswer)
              const Icon(Icons.check_circle, color: C.green, size: 17),
            if (selected != null && isSelected && !isAnswer)
              const Icon(Icons.cancel, color: C.red, size: 17),
          ]),
        ),
      ),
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
    final question = _questions[questionIndex];
    AppScope.of(context).recordAttempt(
        lessonId: question.lessonId,
        correct: option == question.answer,
        source: 'quiz');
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
    final bg = selected == null
        ? const Color(0xFFFFF1B8)
        : isCorrect
            ? const Color(0xFFD9F5E1)
            : isSelected
                ? const Color(0xFFFFD8D8)
                : const Color(0xFFFFF1B8);
    final letterColor = [C.blue, C.orange, C.green, C.red][option % 4];
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: selected == null ? () => _pick(index, option) : null,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
                color: isCorrect
                    ? C.green
                    : isSelected
                        ? C.red
                        : const Color(0xFFE1C45E)),
          ),
          child: Row(children: [
            CircleAvatar(
                radius: 12,
                backgroundColor: letterColor,
                child: Text(String.fromCharCode(65 + option),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900))),
            const SizedBox(width: 7),
            Expanded(
                child: Text(question.optionsFor(tagalog)[option],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: C.navy,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        height: 1.15))),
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
