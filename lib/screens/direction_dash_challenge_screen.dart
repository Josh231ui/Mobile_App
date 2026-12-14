import 'dart:async';

import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/session_page_navigation.dart';

/// SESSION 5 - CHALLENGE: Direction Dash.
/// Read each change of velocity and pick the acceleration type
/// (positive / negative / direction change). Correct = car advances to FINISH.
class DirectionDashChallengeScreen extends StatefulWidget {
  const DirectionDashChallengeScreen({super.key});

  @override
  State<DirectionDashChallengeScreen> createState() =>
      _DirectionDashChallengeScreenState();
}

class _DashQ {
  final String desc, descTl;
  final int answer; // 0 = positive, 1 = negative, 2 = direction change
  const _DashQ(this.desc, this.descTl, this.answer);
}

// 10 questions — 4 speed-up, 3 slow-down, 3 direction change.
const _dashQuestions = <_DashQ>[
  _DashQ('A car changes its velocity from 10 m/s → 20 m/s.',
      'Nagbabago ang velocity ng kotse mula 10 m/s → 20 m/s.', 0),
  _DashQ('A car changes its velocity from 5 m/s → 17 m/s.',
      'Nagbabago ang velocity ng kotse mula 5 m/s → 17 m/s.', 0),
  _DashQ('A car changes its velocity from 22 m/s → 30 m/s.',
      'Nagbabago ang velocity ng kotse mula 22 m/s → 30 m/s.', 0),
  _DashQ('A car changes its velocity from 8 m/s → 14 m/s.',
      'Nagbabago ang velocity ng kotse mula 8 m/s → 14 m/s.', 0),
  _DashQ('A car changes its velocity from 25 m/s → 10 m/s.',
      'Nagbabago ang velocity ng kotse mula 25 m/s → 10 m/s.', 1),
  _DashQ('A car changes its velocity from 18 m/s → 5 m/s.',
      'Nagbabago ang velocity ng kotse mula 18 m/s → 5 m/s.', 1),
  _DashQ('A car changes its velocity from 40 m/s → 32 m/s.',
      'Nagbabago ang velocity ng kotse mula 40 m/s → 32 m/s.', 1),
  _DashQ(
      'A car moving 12 m/s east suddenly moves 12 m/s west. What type of acceleration is this?',
      'Ang kotse na gumagalaw nang 12 m/s pasilangan ay biglang gumagalaw nang 12 m/s pakanluran. Anong uri ng akselerasyon ito?',
      2),
  _DashQ(
      'A car traveling 15 m/s north turns and travels 15 m/s east. What type of acceleration is this?',
      'Ang kotse na 15 m/s pahilaga ay lumiko at nagpatuloy nang 15 m/s pasilangan. Anong uri ng akselerasyon ito?',
      2),
  _DashQ(
      'A car driving 20 m/s east turns and drives 20 m/s south. What type of acceleration is this?',
      'Ang kotse na 20 m/s pasilangan ay lumiko at nagmaneho nang 20 m/s patimog. Anong uri ng akselerasyon ito?',
      2),
];

const _dashLevelTitles = [
  ['Speed Up', 'Bumibilis'],
  ['Slow Down', 'Bumabagal'],
  ['Direction Change', 'Direksyong Nagbago'],
];

const _dashLevelGoals = [
  [
    'Speed Up',
    'Identify positive acceleration.',
    'Pabilisin',
    'Kilalanin ang positibong akselerasyon.'
  ],
  [
    'Slow Down',
    'Identify negative acceleration.',
    'Pahinain',
    'Kilalanin ang negatibong akselerasyon.'
  ],
  [
    'Direction Change',
    'Identify direction change.',
    'Nagbago ang Direksyon',
    'Kilalanin ang pagbabago ng direksyon.'
  ],
];

const _dashHowToPlay = [
  ['Read the change in velocity.', 'Basahin ang pagbabago ng velocity.'],
  ['Choose the type of acceleration.', 'Piliin ang uri ng akselerasyon.'],
  [
    'Correct = +10 points and the car moves forward!',
    'Tama = +10 puntos, at umaabante ang kotse!'
  ],
  [
    'Wrong = short hint and try again.',
    'Mali = maikling pahiwatig, subukan ulit.'
  ],
  ['Reach the finish line to win!', 'Umabot sa finish line para manalo!'],
];

class _DirectionDashChallengeScreenState
    extends State<DirectionDashChallengeScreen> {
  Timer? _timer;
  Timer? _advanceTimer;
  bool _playing = false;
  bool _finished = false;
  bool _won = false;
  int _qIndex = 0;
  int _score = 0;
  int _correctCount = 0;
  int _secondsLeft = 30;
  String? _feedback;
  bool? _feedbackOk;

  _DashQ get _cur => _dashQuestions[_qIndex];
  int get _level => _qIndex < 4 ? 0 : (_qIndex < 7 ? 1 : 2);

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
      _qIndex = 0;
      _score = 0;
      _correctCount = 0;
      _secondsLeft = 30;
      _feedback = null;
      _feedbackOk = null;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted || _finished || _feedbackOk == true) return;
    if (_secondsLeft <= 1) {
      setState(() {
        _secondsLeft = 0;
        _feedback = l10n(context, 'Time is up! The car does not move forward.',
            'Tapos na ang oras! Hindi umaabante ang kotse.');
        _feedbackOk = false;
      });
      _next(_longWait);
    } else {
      setState(() => _secondsLeft--);
    }
  }

  static const int _shortWait = 1100;
  static const int _longWait = 1500;

  void _next(int wait) {
    _advanceTimer?.cancel();
    _advanceTimer = Timer(Duration(milliseconds: wait), () {
      if (!mounted || _finished) return;
      if (_qIndex == _dashQuestions.length - 1) {
        _finish();
      } else {
        setState(() {
          _qIndex++;
          _secondsLeft = 30;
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
    final won = _correctCount >= 8;
    AppScope.of(context).recordChallenge(_correctCount,
        total: _dashQuestions.length, sessionId: 5);
    setState(() {
      _playing = false;
      _finished = true;
      _won = won;
    });
  }

  void _restart() => _startGame();

  void _showHowToPlay() {
    final tagalog = AppScope.of(context).tagalog;
    showHowToPlayDialog(
      context,
      title: l10n(context, 'Direction Dash · How to Play',
          'Direction Dash · Paano Laruin'),
      steps: [
        for (final step in _dashHowToPlay) tagalog ? step[1] : step[0],
      ],
      example: l10n(
          context,
          'Example: slowing down = negative acceleration; turning without changing speed = direction change.',
          'Halimbawa: paghina = negatibong akselerasyon; pagliko na pareho ang bilis = pagbabago ng direksyon.'),
    );
  }

  void _act(int choice) {
    if (_finished || _feedbackOk == true) return;
    AppScope.of(context).click();
    final ok = choice == _cur.answer;
    setState(() {
      _feedbackOk = ok;
      if (ok) {
        _score += 10;
        _correctCount++;
        _feedback = _winText(choice);
      } else {
        _feedback = l10n(
            context,
            'Not quite — look again at the change in velocity. Try again!',
            'Hindi pa tama — tingnan muli ang pagbabago ng velocity at subukan ulit!');
      }
    });
    if (ok) _next(_shortWait);
  }

  String _winText(int choice) {
    switch (choice) {
      case 0:
        return l10n(context, 'Correct! Speeding up is positive acceleration.',
            'Tama! Ang pagbilis ay positibong akselerasyon.');
      case 1:
        return l10n(context, 'Correct! Slowing down is negative acceleration.',
            'Tama! Ang paghina ay negatibong akselerasyon.');
      default:
        return l10n(
            context,
            'Correct! Changing direction is acceleration — velocity changes even at the same speed.',
            'Tama! Ang pagbabago ng direksyon ay akselerasyon — nagbabago ang velocity kahit pareho ang bilis.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    return Scaffold(
      appBar: AppBar(
          actions: [
            IconButton(
              onPressed: _showHowToPlay,
              icon: const Icon(Icons.help_outline_rounded),
              tooltip: l10n(context, 'How to Play', 'Paano Laruin'),
            ),
            const SessionHomeButton(),
          ],
          title:
              Text(l10n(context, 'Session 5 Challenge', 'Hamon sa Sesyon 5'))),
      bottomNavigationBar: const SessionPageNavigationBar(
        sessionId: 5,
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
    return Row(children: [
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
            gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFF8A5B), Color(0xFFE23B3B)]),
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
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w900)),
            TextSpan(
                text: l10n(context, 'DIRECTION DASH', 'DIRECTION DASH'),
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
          Text(l10n(context, 'SESSION 5', 'SESYON 5'),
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
              title: l10n(context, 'CHALLENGE: DIRECTION DASH',
                  'HAMON: TAKBO NG DIREKSYON'),
              description: l10n(
                  context,
                  '10 questions, 3 levels, 30 seconds each. Answer correctly and the car races toward the finish line!',
                  '10 na tanong, 3 antas, 30 segundo bawat isa. Sumagot nang tama at tatakbó ang kotse patungo sa finish line!'),
              startLabel: l10n(context, 'START DASHING!', 'MAGTAKBO NGA!'),
              onStart: _startGame,
              onHowToPlay: _showHowToPlay,
              stats: [
                l10n(context, '10 QUESTIONS', '10 NA TANONG'),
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
              final head = <Widget>[
                _questionCard(tagalog),
                const SizedBox(height: 10),
                _choicesRow(tagalog),
              ];
              // Fill the play area: the road scene grows to take the spare room
              // so the screen never ends with a band of empty navy.
              if (constraints.maxHeight >= 520) {
                return Column(children: [
                  ...head,
                  const SizedBox(height: 10),
                  Expanded(child: _roadStrip()),
                  const SizedBox(height: 10),
                  _goalsRow(tagalog),
                ]);
              }
              return SingleChildScrollView(
                child: Column(children: [
                  ...head,
                  const SizedBox(height: 10),
                  SizedBox(height: 96, child: _roadStrip()),
                  const SizedBox(height: 10),
                  _goalsRow(tagalog),
                ]),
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
                            fontSize: 11,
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
    final lvl = _dashLevelTitles[_level];
    return Row(children: [
      Expanded(
        child: _pill('🏆', '${l10n(context, 'Level', 'Antas')} ${_level + 1}',
            tagalog ? lvl[1] : lvl[0], C.green),
      ),
      const SizedBox(width: 6),
      Expanded(
          child: _pill('⭐', l10n(context, 'Score', 'Iskor'), '$_score',
              const Color(0xFFE9B424))),
      const SizedBox(width: 6),
      Expanded(
          child: _pill('⏱', l10n(context, 'Time Left', 'Oras'),
              '$_secondsLeft s', C.red)),
    ]);
  }

  Widget _pill(String icon, String label, String value, Color color) {
    final dark = isDark(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: dark ? Colors.white.withValues(alpha: .12) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color, width: 2),
        boxShadow: dark
            ? null
            : [
                BoxShadow(
                    color: Colors.black.withValues(alpha: .14),
                    blurRadius: 6,
                    offset: const Offset(0, 2)),
              ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Text(icon, style: const TextStyle(fontSize: 11)),
          const SizedBox(width: 3),
          Text(label,
              style: TextStyle(
                  color: dark
                      ? Colors.white.withValues(alpha: .9)
                      : const Color(0xFF3A547E),
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800)),
        ]),
        Text(value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: dark ? Colors.white : C.navy,
                fontSize: 13.5,
                fontWeight: FontWeight.w900)),
      ]),
    );
  }

  Widget _questionCard(bool tagalog) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Column(children: [
        Text(
            l10n(context, 'QUESTION ${_qIndex + 1} / ${_dashQuestions.length}',
                'TANONG ${_qIndex + 1} / ${_dashQuestions.length}'),
            style: const TextStyle(
                color: C.red, fontSize: 10.5, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text(tagalog ? _cur.descTl : _cur.desc,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: C.navy,
                fontSize: 13.5,
                fontWeight: FontWeight.w900,
                height: 1.25)),
      ]),
    );
  }

  Widget _choicesRow(bool tagalog) {
    return Row(children: [
      Expanded(
        child: _choiceButton(
            0,
            '✚',
            l10n(context, 'POSITIVE\nACCELERATION', 'POSITIBONG\nAKSELERASYON'),
            const [Color(0xFF2FD867), Color(0xFF1E9E4B)]),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _choiceButton(
            1,
            '−',
            l10n(context, 'NEGATIVE\nACCELERATION', 'NEGATIBONG\nAKSELERASYON'),
            const [Color(0xFFFF7060), Color(0xFFD3302B)]),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _choiceButton(
            2,
            '↺',
            l10n(context, 'DIRECTION\nCHANGE', 'PAGBABAGO NG\nDIREKSYON'),
            const [Color(0xFF9A6BF2), Color(0xFF6A3FD1)]),
      ),
    ]);
  }

  Widget _choiceButton(
      int value, String sign, String label, List<Color> colors) {
    final locked = _feedbackOk == true;
    return SizedBox(
      height: 58,
      child: Opacity(
        opacity: locked ? .85 : 1,
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
              side: BorderSide(color: colors[1], width: 2),
              borderRadius: BorderRadius.circular(12)),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: locked ? null : () => _act(value),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
              child: Row(children: [
                Container(
                  width: 21,
                  height: 21,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      gradient: LinearGradient(colors: colors),
                      shape: BoxShape.circle),
                  child: Text(sign,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w900)),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: colors[1],
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          height: 1.1)),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _roadStrip() => RoadRaceScene(progress: _correctCount);

  Widget _goalsRow(bool tagalog) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: _goalsCard(tagalog),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _howToPlayCard(tagalog),
      ),
    ]);
  }

  Widget _goalsCard(bool tagalog) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFF1D57B)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('🚩', style: TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(l10n(context, 'Level Goals', 'Mithiin ng Antas'),
              style: const TextStyle(
                  color: Color(0xFFB31B1B),
                  fontSize: 13,
                  fontWeight: FontWeight.w900)),
        ]),
        const SizedBox(height: 4),
        for (var i = 0; i < _dashLevelGoals.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                decoration: BoxDecoration(
                  color: i == 0
                      ? C.green
                      : i == 1
                          ? const Color(0xFFE9B424)
                          : C.red,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text('${l10n(context, 'Level', 'Antas')} ${i + 1}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                    tagalog
                        ? '${_dashLevelGoals[i][2]}. ${_dashLevelGoals[i][3]}'
                        : '${_dashLevelGoals[i][0]}. ${_dashLevelGoals[i][1]}',
                    style: const TextStyle(
                        color: C.navy,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        height: 1.2)),
              ),
            ]),
          ),
        Text(_tappedLevelHint(tagalog),
            style: TextStyle(
                color: C.red.withValues(alpha: .8),
                fontSize: 10,
                fontWeight: FontWeight.w800)),
      ]),
    );
  }

  String _tappedLevelHint(bool tagalog) =>
      '${l10n(context, 'Current', 'Kasalukuyan')}: ${l10n(context, 'Level', 'Antas')} ${_level + 1}';

  Widget _howToPlayCard(bool tagalog) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFF9AD4F5)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l10n(context, 'How to Play:', 'Paano Maglaro:'),
            style: const TextStyle(
                color: Color(0xFF1C6DD0),
                fontSize: 13,
                fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        for (var i = 0; i < _dashHowToPlay.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 16,
                height: 16,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                    color: Color(0xFF1E7BD6), shape: BoxShape.circle),
                child: Text('${i + 1}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                    tagalog ? _dashHowToPlay[i][1] : _dashHowToPlay[i][0],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: C.navy,
                        fontSize: 10.5,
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
                  Text(_won ? '🏁' : '⏱', style: const TextStyle(fontSize: 48)),
                  const SizedBox(height: 8),
                  Text(
                      _won
                          ? l10n(context, 'FINISH LINE!', 'FINISH LINE!')
                          : l10n(context, 'Out of time!', 'Tapos na ang oras!'),
                      style: TextStyle(
                          color: _won ? C.yellow : C.red,
                          fontSize: 21,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text(
                      '${l10n(context, 'Correct', 'Tama')}: $_correctCount / ${_dashQuestions.length}  ·  ${l10n(context, 'Score', 'Iskor')}: $_score',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: subText(context), fontSize: 14, height: 1.4)),
                  const SizedBox(height: 16),
                  SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                          onPressed: _restart,
                          style: FilledButton.styleFrom(
                              backgroundColor:
                                  _won ? C.green : const Color(0xFF1E7BD6),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15))),
                          child: Text(
                              l10n(context, 'DASH AGAIN', 'MAGTAKBO MULI'),
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w900)))),
                ]))));
  }
}
