import 'dart:async';

import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/session_page_navigation.dart';

/// SESSION 4 - CHALLENGE: Formula Master.
/// Solve for acceleration (a = (vf - vi) / t), pick an option, and SUBMIT.
/// Correct answers move the car toward the FINISH line.
class FormulaMasterChallengeScreen extends StatefulWidget {
  const FormulaMasterChallengeScreen({super.key});

  @override
  State<FormulaMasterChallengeScreen> createState() =>
      _FormulaMasterChallengeScreenState();
}

class _FMProblem {
  final double vi, vf, t;
  final List<String> options; // 4 values as strings, one is right
  final int answerIndex;
  const _FMProblem(this.vi, this.vf, this.t, this.options, this.answerIndex);

  double get a => (vf - vi) / t;
  String get aText => _fmNum(a);
}

String _fmNum(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

// 10 problems — Level 1 Easy (0-3), Level 2 Medium (4-6), Level 3 Challenge (7-9).
const _fmProblems = <_FMProblem>[
  _FMProblem(5, 25, 4, ['3 m/s²', '4 m/s²', '5 m/s²', '6 m/s²'], 2),
  _FMProblem(10, 20, 5, ['1 m/s²', '2 m/s²', '3 m/s²', '4 m/s²'], 1),
  _FMProblem(0, 12, 4, ['2 m/s²', '3 m/s²', '4 m/s²', '5 m/s²'], 1),
  _FMProblem(8, 16, 8, ['1 m/s²', '2 m/s²', '3 m/s²', '4 m/s²'], 0),
  _FMProblem(6, 21, 3, ['4 m/s²', '5 m/s²', '6 m/s²', '7 m/s²'], 1),
  _FMProblem(15, 33, 6, ['2 m/s²', '3 m/s²', '4 m/s²', '5 m/s²'], 1),
  _FMProblem(12, 4, 4, ['-1 m/s²', '-2 m/s²', '-3 m/s²', '-4 m/s²'], 1),
  _FMProblem(22, 34, 6, ['1 m/s²', '2 m/s²', '3 m/s²', '4 m/s²'], 1),
  _FMProblem(9, 39, 6, ['4 m/s²', '5 m/s²', '6 m/s²', '7 m/s²'], 1),
  _FMProblem(45, 15, 10, ['-1 m/s²', '-2 m/s²', '-3 m/s²', '-4 m/s²'], 2),
];

const _fmLevels = [
  ['Easy', 'Madali'],
  ['Medium', 'Katamtaman'],
  ['Challenge', 'Hamón'],
];

const _fmHowToPlay = [
  ['Read the problem.', 'Basahin ang problema.'],
  ['Compute the acceleration.', 'Kalkulahin ang akselerasyon.'],
  ['Choose the correct answer.', 'Piliin ang tamang sagot.'],
  [
    'Earn points and move the car to the finish line!',
    'Kumita ng puntos at isakay ang kotse papuntang finish line!'
  ],
];

class _FormulaMasterChallengeScreenState
    extends State<FormulaMasterChallengeScreen> {
  Timer? _timer;
  Timer? _advanceTimer;
  bool _playing = false;
  bool _finished = false;
  bool _won = false;
  int _pIndex = 0;
  int _score = 0;
  int _correctCount = 0;
  int _streak = 0;
  int _secondsLeft = 30;
  int? _selected;
  String? _feedback;
  bool? _feedbackOk;
  // Problem indices whose first attempt has already been sent to the model.
  final Set<int> _logged = <int>{};

  _FMProblem get _cur => _fmProblems[_pIndex];
  int get _level => _pIndex < 4 ? 0 : (_pIndex < 7 ? 1 : 2);

  void _logAttempt(bool correct) {
    if (!_logged.add(_pIndex)) return;
    AppScope.of(context).recordAttempt(
      lessonId: 4,
      correct: correct,
      source: 'challenge',
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _advanceTimer?.cancel();
    super.dispose();
  }

  void _startGame() {
    AppScope.of(context).click();
    _timer?.cancel();
    _advanceTimer?.cancel();
    setState(() {
      _playing = true;
      _finished = false;
      _won = false;
      _pIndex = 0;
      _score = 0;
      _correctCount = 0;
      _streak = 0;
      _secondsLeft = 30;
      _selected = null;
      _feedback = null;
      _feedbackOk = null;
      _logged.clear();
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted || _finished || _feedbackOk == true) return;
    if (_secondsLeft <= 1) {
      _logAttempt(false);
      setState(() {
        _secondsLeft = 0;
        _feedback = l10n(context, 'Time is up! The answer was ${_cur.aText}.',
            'Tapos na ang oras! Ang sagot ay ${_cur.aText}.');
        _feedbackOk = false;
        _streak = 0;
      });
      _next(_longWaitMs);
    } else {
      setState(() => _secondsLeft--);
    }
  }

  static const int _shortWaitMs = 1100;
  static const int _longWaitMs = 1500;

  void _next(int waitMs) {
    _advanceTimer?.cancel();
    _advanceTimer = Timer(Duration(milliseconds: waitMs), () {
      if (!mounted || _finished) return;
      if (_pIndex == _fmProblems.length - 1) {
        _finish();
      } else {
        setState(() {
          _pIndex++;
          _secondsLeft = 30;
          _selected = null;
          _feedback = null;
          _feedbackOk = null;
        });
      }
    });
  }

  void _finish() {
    if (_finished) return;
    _timer?.cancel();
    _advanceTimer?.cancel();
    final won = _correctCount >= 4;
    AppScope.of(context).recordChallenge(_correctCount,
        total: _fmProblems.length, sessionId: 4);
    setState(() {
      _playing = false;
      _finished = true;
      _won = won;
    });
  }

  void _choose(int i) {
    if (_finished || _feedbackOk == true) return;
    AppScope.of(context).click();
    setState(() => _selected = i);
  }

  void _submit() {
    if (_finished || _selected == null || _feedbackOk == true) return;
    AppScope.of(context).click();
    final ok = _selected! == _cur.answerIndex;
    _logAttempt(ok);
    setState(() {
      _feedbackOk = ok;
      if (ok) {
        _score += 10;
        _correctCount++;
        _streak++;
        _feedback = l10n(context, 'Correct! +10 — the car moves forward!',
            'Tama! +10 — umaabante ang kotse!');
      } else {
        _streak = 0;
        _feedback = l10n(
            context,
            'Not quite. a = (vf − vi) ÷ t = ${_cur.aText}. Try again!',
            'Hindi pa tama. a = (vf − vi) ÷ t = ${_cur.aText}. Subukan muli!');
        _selected = null;
      }
    });
    if (ok) _next(_shortWaitMs);
  }

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    return Scaffold(
      appBar: AppBar(
          actions: const [SessionHomeButton()],
          title:
              Text(l10n(context, 'Session 4 Challenge', 'Hamon sa Sesyon 4'))),
      bottomNavigationBar: const SessionPageNavigationBar(
        sessionId: 4,
        currentPage: SessionPage.challenge,
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF063F9B),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: _playing
                  ? _playBody(tagalog)
                  : _finished
                      ? _completeBody(tagalog)
                      : _introBody(tagalog),
            ),
          ]),
        ),
      ),
    );
  }

  // ---------------- header ----------------

  Widget _banner() {
    final dark = isDark(context);
    return Row(children: [
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
            gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF8E5BF0), Color(0xFF5B34C9)]),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Colors.white, width: 2)),
        child: const Center(child: Text('🎮', style: TextStyle(fontSize: 22))),
      ),
      const SizedBox(width: 9),
      Expanded(
        child: Text.rich(
          TextSpan(children: [
            TextSpan(
                text: l10n(context, 'CHALLENGE: ', 'HAMON: '),
                style: TextStyle(
                    color: dark ? Colors.white : C.navy,
                    fontSize: 19,
                    fontWeight: FontWeight.w900)),
            TextSpan(
                text: l10n(context, 'FORMULA MASTER', 'FORMULA MASTER'),
                style: const TextStyle(
                    color: Color(0xFFFFD343),
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    height: 1.05)),
          ]),
        ),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
            color: const Color(0xFF1E7BD6),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Colors.white, width: 1.5)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Text('🏁', style: TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(l10n(context, 'SESSION 4', 'SESYON 4'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900)),
        ]),
      ),
    ]);
  }

  // ---------------- intro ----------------

  Widget _introBody(bool tagalog) {
    return LayoutBuilder(builder: (context, constraints) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
              minHeight:
                  (constraints.maxHeight - 32).clamp(0.0, double.infinity)),
          child: Center(
            child: ChallengeIntroCard(
              title: l10n(context, 'CHALLENGE: FORMULA MASTER',
                  'HAMON: MASTER NG PORMULA'),
              description: l10n(
                  context,
                  '10 problems, 3 levels, 30 seconds each. Compute a = (vf − vi) ÷ t and reach the finish line!',
                  '10 na problema, 3 antas, 30 segundo bawat isa. Kalkulahin ang a = (vf − vi) ÷ t at umabot sa finish line!'),
              startLabel: l10n(context, 'START SOLVING!', 'MAGSAGOT NGA!'),
              onStart: _startGame,
              stats: [
                l10n(context, '10 PROBLEMS', '10 NA PROBLEMA'),
                l10n(context, '3 LEVELS', '3 NA ANTAS'),
                l10n(context, '30 SEC EACH', '30 SEGUNDO'),
              ],
            ),
          ),
        ),
      );
    });
  }

  // ---------------- playing ----------------

  Widget _playBody(bool tagalog) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(children: [
        _banner(),
        const SizedBox(height: 8),
        _statRow(tagalog),
        const SizedBox(height: 8),
        Expanded(
          child: Stack(children: [
            LayoutBuilder(builder: (context, constraints) {
              final sections = <Widget>[
                const SizedBox(height: 10),
                _problemCard(tagalog),
                const SizedBox(height: 8),
                _choicesGrid(tagalog),
                const SizedBox(height: 8),
                _submitButton(tagalog),
                const SizedBox(height: 10),
                _panelsRow(tagalog),
              ];
              // Tall screens: let the road strip soak up the spare room.
              if (constraints.maxHeight >= 720) {
                return Column(children: [
                  Expanded(child: _roadStrip()),
                  ...sections,
                ]);
              }
              // Short screens: fixed, larger strip inside a scrollable body.
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(children: [
                      SizedBox(height: 152, child: _roadStrip()),
                      ...sections,
                      const Spacer(),
                    ]),
                  ),
                ),
              );
            }),
            if (_feedback != null)
              Positioned(
                left: 8,
                right: 8,
                bottom: 6,
                child: Center(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: C.navy.withValues(alpha: .92),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          width: 1.5,
                          color: _feedbackOk == true ? C.green : C.red),
                    ),
                    child: Text(_feedback!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900)),
                  ),
                ),
              ),
          ]),
        ),
      ]),
    );
  }

  Widget _statRow(bool tagalog) {
    return Row(children: [
      Expanded(
        child: _pill('⭐', l10n(context, 'Score', 'Iskor'), '$_score',
            const Color(0xFFE9B424)),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: _pill(
            '⏱', l10n(context, 'Time Left', 'Oras'), '$_secondsLeft s', C.red),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: _pill('🔥', l10n(context, 'Streak', 'Sunod-sunod'), '$_streak',
            Colors.orange),
      ),
    ]);
  }

  Widget _pill(String icon, String label, String value, Color color) {
    final dark = isDark(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: dark ? Colors.white.withValues(alpha: .12) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
        boxShadow: dark
            ? null
            : [
                BoxShadow(
                    color: Colors.black.withValues(alpha: .14),
                    blurRadius: 7,
                    offset: const Offset(0, 2)),
              ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Text(icon, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Flexible(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: dark
                        ? Colors.white.withValues(alpha: .9)
                        : const Color(0xFF3A547E),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .2)),
          ),
        ]),
        const SizedBox(height: 1),
        Text(value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: dark ? Colors.white : C.navy,
                fontSize: 16,
                fontWeight: FontWeight.w900)),
      ]),
    );
  }

  Widget _roadStrip() => RoadRaceScene(progress: _correctCount);

  Widget _problemCard(bool tagalog) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Column(children: [
        Row(children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F2FE),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: const Color(0xFF1E7BD6)),
                ),
                child: Text(
                    '${l10n(context, 'Problem', 'Problema')} ${_pIndex + 1} / ${_fmProblems.length}',
                    style: const TextStyle(
                        color: Color(0xFF1C6DD0),
                        fontSize: 12,
                        fontWeight: FontWeight.w900)),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _level == 0
                  ? const Color(0xFFDFF3E0)
                  : _level == 1
                      ? const Color(0xFFFDF3D3)
                      : const Color(0xFFFDE1DD),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: _level == 0
                      ? C.green
                      : _level == 1
                          ? const Color(0xFFE9B424)
                          : C.red),
            ),
            child: Text(
                '${l10n(context, 'Level', 'Antas')} ${_level + 1} – ${tagalog ? _fmLevels[_level][1] : _fmLevels[_level][0]}',
                style: TextStyle(
                    color: _level == 0
                        ? C.green
                        : _level == 1
                            ? const Color(0xFFB98A14)
                            : C.red,
                    fontSize: 12,
                    fontWeight: FontWeight.w900)),
          ),
        ]),
        const SizedBox(height: 8),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Text(_questionText(tagalog),
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: C.navy,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    height: 1.28)),
          ),
          const SizedBox(width: 8),
          Container(
            width: 116,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4FF),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: const Color(0xFF9AD4F5)),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n(context, 'Given:', 'Ibigay:'),
                  style: const TextStyle(
                      color: Color(0xFF1C6DD0),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text('vi = ${_fmNum(_cur.vi)} m/s',
                  style: const TextStyle(
                      color: C.navy,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800)),
              Text('vf = ${_fmNum(_cur.vf)} m/s',
                  style: const TextStyle(
                      color: C.navy,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800)),
              Text('t = ${_fmNum(_cur.t)} s',
                  style: const TextStyle(
                      color: C.navy,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800)),
            ]),
          ),
        ]),
      ]),
    );
  }

  String _questionText(bool tagalog) => tagalog
      ? 'Nagbabago ang velocity ng kotse mula ${_fmNum(_cur.vi)} m/s tungong ${_fmNum(_cur.vf)} m/s sa loob ng ${_fmNum(_cur.t)} segundo. Ano ang akselerasyon nito?'
      : 'A car changes from ${_fmNum(_cur.vi)} m/s to ${_fmNum(_cur.vf)} m/s in ${_fmNum(_cur.t)} seconds. What is its acceleration?';

  Widget _choicesGrid(bool tagalog) {
    const letters = ['A', 'B', 'C', 'D'];
    return Column(children: [
      for (var row = 0; row < 2; row++)
        Padding(
          padding: EdgeInsets.only(top: row == 0 ? 0 : 10),
          child: Row(children: [
            for (var col = 0; col < 2; col++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: col == 0 ? 0 : 10),
                  child: _choiceCard(row * 2 + col, letters[row * 2 + col]),
                ),
              ),
          ]),
        ),
    ]);
  }

  Widget _choiceCard(int i, String letter) {
    final selected = _selected == i;
    return SizedBox(
      height: 58,
      child: Material(
        color: selected ? const Color(0xFFE8F2FE) : Colors.white,
        shape: RoundedRectangleBorder(
            side: BorderSide(
                color: selected
                    ? const Color(0xFF1E7BD6)
                    : const Color(0xFF9AD4F5),
                width: selected ? 2.2 : 1.4),
            borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _feedbackOk == true ? null : () => _choose(i),
          child: Row(children: [
            const SizedBox(width: 10),
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF1E7BD6)
                      : const Color(0xFF9AD4F5),
                  shape: BoxShape.circle),
              child: Text(letter,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(_cur.options[i],
                  style: const TextStyle(
                      color: C.navy,
                      fontSize: 15,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 8),
          ]),
        ),
      ),
    );
  }

  Widget _submitButton(bool tagalog) {
    final enabled = _selected != null && _feedbackOk != true;
    return SizedBox(
        width: double.infinity,
        height: 56,
        child: FilledButton(
            onPressed: enabled ? _submit : null,
            style: FilledButton.styleFrom(
                backgroundColor: C.green,
                disabledBackgroundColor: C.green.withValues(alpha: .5),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13))),
            child: Text(l10n(context, '✓ SUBMIT ANSWER', '✓ IPASA ANG SAGOT'),
                style: const TextStyle(
                    fontSize: 16.5, fontWeight: FontWeight.w900))));
  }

  Widget _panelsRow(bool tagalog) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: _levelsCard(tagalog)),
      const SizedBox(width: 8),
      Expanded(child: _howToPlayCard(tagalog)),
    ]);
  }

  Widget _levelsCard(bool tagalog) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFF1D57B)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('🏆', style: TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(l10n(context, 'LEVELS', 'MGA ANTAS'),
              style: const TextStyle(
                  color: Color(0xFFB31B1B),
                  fontSize: 15,
                  fontWeight: FontWeight.w900)),
        ]),
        const SizedBox(height: 6),
        for (var i = 0; i < _fmLevels.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Row(children: [
              Text('${l10n(context, 'Level', 'Antas')} ${i + 1}',
                  style: const TextStyle(
                      color: C.navy,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                    i <= _level
                        ? (tagalog ? _fmLevels[i][1] : _fmLevels[i][0])
                        : '🔒',
                    style: const TextStyle(
                        color: C.navy,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800)),
              ),
              Icon(
                  i < _level
                      ? Icons.check_circle_rounded
                      : i == _level
                          ? Icons.adjust_rounded
                          : Icons.lock_rounded,
                  size: 18,
                  color: i < _level
                      ? C.green
                      : i == _level
                          ? const Color(0xFF1E7BD6)
                          : const Color(0xFFB9C4D0)),
            ]),
          ),
      ]),
    );
  }

  Widget _howToPlayCard(bool tagalog) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFF9AD4F5)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l10n(context, 'HOW TO PLAY', 'PAANO MAGLARO'),
            style: const TextStyle(
                color: Color(0xFF1C6DD0),
                fontSize: 15,
                fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        for (var i = 0; i < _fmHowToPlay.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                    color: Color(0xFF1E7BD6), shape: BoxShape.circle),
                child: Text('${i + 1}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(tagalog ? _fmHowToPlay[i][1] : _fmHowToPlay[i][0],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: C.navy,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        height: 1.2)),
              ),
            ]),
          ),
      ]),
    );
  }

  // ---------------- complete ----------------

  Widget _completeBody(bool tagalog) {
    return Center(
        child: Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: cardColor(context),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: _won ? C.yellow : C.red, width: 2)),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(_won ? '🏆' : '⏱', style: const TextStyle(fontSize: 48)),
                  const SizedBox(height: 8),
                  Text(
                      _won
                          ? l10n(
                              context, 'FORMULA MASTER!', 'MASTER NG FORMULA!')
                          : l10n(context, 'Time is up!', 'Tapos na ang oras!'),
                      style: TextStyle(
                          color: _won ? C.yellow : C.red,
                          fontSize: 21,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text(
                      _won
                          ? l10n(context, 'You can now calculate acceleration!',
                              'Alam mo na ngayong kalkulahin ang akselerasyon!')
                          : '${l10n(context, 'Solved', 'Nalutas')}: $_correctCount / ${_fmProblems.length}  ·  ${l10n(context, 'Score', 'Iskor')}: $_score',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: subText(context), fontSize: 14, height: 1.4)),
                  if (!_won) ...[
                    const SizedBox(height: 6),
                    Text(
                        '${l10n(context, 'Correct', 'Tama')}: $_correctCount / ${_fmProblems.length}  ·  ${l10n(context, 'Score', 'Iskor')}: $_score',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: C.navy,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800)),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                          onPressed: _startGame,
                          style: FilledButton.styleFrom(
                              backgroundColor:
                                  _won ? C.green : const Color(0xFF1E7BD6),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15))),
                          child: Text(
                              l10n(context, 'SOLVE AGAIN', 'MAGSAGOT MULI'),
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w900)))),
                ]))));
  }
}
