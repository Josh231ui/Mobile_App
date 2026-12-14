import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/session_page_navigation.dart';
import 'individual_challenge_screen.dart';

/// SESSION 2 - CHALLENGE: three levels.
///
/// Level 1 keeps the old Choose the Lane activity: students classify motion
/// examples as speed, velocity, or acceleration.
/// Level 2 is Sort the Motion: six examples start in the "Given Examples"
/// tray and are dragged into SPEED or VELOCITY. A correct drop stays in the
/// category and earns a star; a wrong drop bounces back with a short hint.
/// Level 3 is a True or False check on speed, velocity, and direction.
class SortTheMotionChallengeScreen extends StatefulWidget {
  /// Session 2 enters this screen after the old Level 1 challenge, so the
  /// normal flow starts directly at Level 2. The default keeps the screen
  /// usable on its own for previews and tests.
  final bool startAtLevelTwo;

  const SortTheMotionChallengeScreen({
    super.key,
    this.startAtLevelTwo = false,
  });

  @override
  State<SortTheMotionChallengeScreen> createState() =>
      _SortTheMotionChallengeScreenState();
}

enum _MotionCategory { speed, velocity }

enum _LaneCategory { speed, velocity, acceleration }

class _LaneQuestion {
  final String prompt;
  final String promptTl;
  final _LaneCategory answer;
  final String explanation;
  final String explanationTl;

  const _LaneQuestion({
    required this.prompt,
    required this.promptTl,
    required this.answer,
    required this.explanation,
    required this.explanationTl,
  });
}

const _laneQuestions = <_LaneQuestion>[
  _LaneQuestion(
    prompt: 'A bicycle travels at 12 m/s. Which lane describes this movement?',
    promptTl: 'Ang bisikleta ay bumibiyahe sa 12 m/s. Aling lane ang angkop?',
    answer: _LaneCategory.speed,
    explanation: 'There is no direction in the description, so it gives speed.',
    explanationTl: 'Walang direksyon sa paglalarawan, kaya speed ito.',
  ),
  _LaneQuestion(
    prompt: 'A Bachelor Tours bus travels at 20 m/s north. Which lane?',
    promptTl:
        'Ang bus ng Bachelor Tours ay bumibiyahe sa 20 m/s pahilaga. Aling lane?',
    answer: _LaneCategory.velocity,
    explanation:
        'Velocity gives both speed and direction; north is the direction.',
    explanationTl:
        'Ipinapakita ng velocity ang bilis at direksyon; pahilaga ang direksyon.',
  ),
  _LaneQuestion(
    prompt: 'A bicycle speeds up from 5 m/s to 15 m/s. Which lane?',
    promptTl: 'Bumilis ang bisikleta mula 5 m/s hanggang 15 m/s. Aling lane?',
    answer: _LaneCategory.acceleration,
    explanation: 'A change in speed means the bicycle is accelerating.',
    explanationTl:
        'Ang pagbabago ng bilis ay nangangahulugang may acceleration.',
  ),
  _LaneQuestion(
    prompt: 'A bus changes direction from east to west. Which lane?',
    promptTl:
        'Nagpalit ng direksyon ang bus mula silangan patungong kanluran. Aling lane?',
    answer: _LaneCategory.acceleration,
    explanation:
        'A change in direction changes velocity, so the bus accelerates.',
    explanationTl:
        'Nagbabago ang velocity kapag nagbago ang direksyon, kaya may acceleration.',
  ),
  _LaneQuestion(
    prompt: 'A bicycle slows from 15 m/s to 5 m/s. Which lane?',
    promptTl: 'Bumagal ang bisikleta mula 15 m/s hanggang 5 m/s. Aling lane?',
    answer: _LaneCategory.acceleration,
    explanation: 'Slowing down is a change in velocity, so it is acceleration.',
    explanationTl:
        'Ang pagbagal ay pagbabago ng velocity, kaya ito ay acceleration.',
  ),
  _LaneQuestion(
    prompt: 'A vehicle travels at 25 m/s. Which lane describes its motion?',
    promptTl: 'Bumibiyahe ang sasakyan sa 25 m/s. Aling lane ang angkop?',
    answer: _LaneCategory.speed,
    explanation: 'The value tells how fast it moves but gives no direction.',
    explanationTl:
        'Ipinapakita nito kung gaano kabilis, ngunit walang direksyon.',
  ),
  _LaneQuestion(
    prompt: 'A vehicle travels at 25 m/s west. Which lane?',
    promptTl: 'Bumibiyahe ang sasakyan sa 25 m/s pakanluran. Aling lane?',
    answer: _LaneCategory.velocity,
    explanation: 'West gives the direction, so this is velocity.',
    explanationTl:
        'Ipinapakita ng pakanluran ang direksyon, kaya velocity ito.',
  ),
  _LaneQuestion(
    prompt: 'A vehicle keeps 20 m/s but turns left. Which lane?',
    promptTl:
        'Nananatili sa 20 m/s ang sasakyan ngunit lumiliko pakaliwa. Aling lane?',
    answer: _LaneCategory.acceleration,
    explanation:
        'Turning changes direction and velocity, which means acceleration.',
    explanationTl:
        'Nagbabago ang direksyon at velocity kapag lumiliko, kaya may acceleration.',
  ),
];

class _MotionExample {
  final String textEn;
  final String textTl;
  final _MotionCategory category;
  final VehicleType? vehicle;
  final IconData? icon;

  const _MotionExample({
    required this.textEn,
    required this.textTl,
    required this.category,
    this.vehicle,
    this.icon,
  });
}

const _motionExamples = <_MotionExample>[
  _MotionExample(
    textEn: 'A car travels at 60 km/h.',
    textTl: 'Bumibiyahe ang kotse sa 60 km/h.',
    category: _MotionCategory.speed,
    vehicle: VehicleType.car,
  ),
  _MotionExample(
    textEn: 'A motorcycle moves at 40 km/h north.',
    textTl: 'Gumagalaw ang motorsiklo sa 40 km/h pahilaga.',
    category: _MotionCategory.velocity,
    vehicle: VehicleType.motorcycle,
  ),
  _MotionExample(
    textEn: 'A runner moves at 5 m/s.',
    textTl: 'Tumitakbo ang mananakbo sa 5 m/s.',
    category: _MotionCategory.speed,
    icon: Icons.directions_run_rounded,
  ),
  _MotionExample(
    textEn: 'A bicycle travels at 10 m/s east.',
    textTl: 'Bumibiyahe ang bisikleta sa 10 m/s pasilangan.',
    category: _MotionCategory.velocity,
    vehicle: VehicleType.bicycle,
  ),
  _MotionExample(
    textEn: 'A bus moves at 80 km/h.',
    textTl: 'Gumagalaw ang bus sa 80 km/h.',
    category: _MotionCategory.speed,
    vehicle: VehicleType.bus,
  ),
  _MotionExample(
    textEn: 'A car moves at 30 km/h west.',
    textTl: 'Gumagalaw ang kotse sa 30 km/h pakanluran.',
    category: _MotionCategory.velocity,
    vehicle: VehicleType.car,
  ),
];

const _levelThreeStatementsEn = [
  'Speed tells us how fast an object moves.',
  'Velocity does not include direction.',
  'Two motorcycles moving at the same speed but in opposite directions have different velocities.',
];

const _levelThreeStatementsTl = [
  'Sinasabi ng speed kung gaano kabilis gumagalaw ang isang bagay.',
  'Hindi kasama sa velocity ang direksyon.',
  'Magkaiba ang velocity ng dalawang motorsiklong magkapareho ang bilis ngunit magkasalungat ang direksyon.',
];

const _levelThreeExplanationsEn = [
  'Speed describes how fast an object moves.',
  'Velocity includes both speed and direction, so this statement is false.',
  'Velocity includes direction, so opposite directions mean different velocities.',
];

const _levelThreeExplanationsTl = [
  'Inilalarawan ng speed kung gaano kabilis gumagalaw ang isang bagay.',
  'Kasama sa velocity ang bilis at direksyon, kaya mali ang pahayag na ito.',
  'Kasama sa velocity ang direksyon, kaya magkaiba ang velocity kapag magkasalungat ang direksyon.',
];

class _SortTheMotionChallengeScreenState
    extends State<SortTheMotionChallengeScreen> {
  final Map<int, _MotionCategory> _placed = {};
  final List<_LaneCategory?> _laneAnswers =
      List<_LaneCategory?>.filled(_laneQuestions.length, null);
  final List<int> _laneAttempts = List<int>.filled(_laneQuestions.length, 0);
  int _laneQuestion = 0;
  int _laneFirstTry = 0;
  int _laneRetries = 0;
  static const List<bool> _levelThreeCorrect = [true, false, true];
  final List<bool?> _levelThreeAnswers = [null, null, null];

  Timer? _feedbackTimer;
  Timer? _finishTimer;
  String? _feedback;
  bool _feedbackOk = true;
  bool _finished = false;
  bool _recorded = false;
  late bool _levelOne;
  bool _levelThree = false;

  int get _sortedCount => _placed.length;
  int get _laneScore => List.generate(_laneQuestions.length, (i) => i)
      .where((i) => _laneAnswers[i] == _laneQuestions[i].answer)
      .length;
  int get _stageScore => _levelOne
      ? _laneScore
      : _levelThree
          ? _levelThreeScore
          : _sortedCount;
  int get _stageTotal => _levelOne
      ? _laneQuestions.length
      : _levelThree
          ? _levelThreeAnswers.length
          : _motionExamples.length;
  int get _levelThreeScore => List.generate(_levelThreeAnswers.length, (i) => i)
      .where((i) => _levelThreeAnswers[i] == _levelThreeCorrect[i])
      .length;

  Color _categoryColor(_MotionCategory category) =>
      category == _MotionCategory.speed ? C.blue : C.purple;

  IconData _categoryIcon(_MotionCategory category) =>
      category == _MotionCategory.speed
          ? Icons.speed_rounded
          : Icons.explore_rounded;

  String _categoryLabel(_MotionCategory category) =>
      category == _MotionCategory.speed
          ? l10n(context, 'SPEED', 'BILIS')
          : l10n(context, 'VELOCITY', 'BELOSIDAD');

  @override
  void initState() {
    super.initState();
    _levelOne = !widget.startAtLevelTwo;
  }

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    _finishTimer?.cancel();
    super.dispose();
  }

  void _showFeedback(String message, {required bool ok}) {
    _feedbackTimer?.cancel();
    setState(() {
      _feedback = message;
      _feedbackOk = ok;
    });
    _feedbackTimer = Timer(const Duration(milliseconds: 1900), () {
      if (!mounted) return;
      setState(() => _feedback = null);
    });
  }

  void _drop(int index, _MotionCategory category) {
    if (_finished || _placed.containsKey(index)) return;
    final example = _motionExamples[index];
    AppScope.of(context).click();

    if (example.category == category) {
      HapticFeedback.lightImpact();
      setState(() {
        _placed[index] = category;
        _feedback = null;
      });
      _showFeedback(
        category == _MotionCategory.speed
            ? l10n(
                context,
                'Speed: how fast only.',
                'Bilis: gaano kabilis lang.',
              )
            : l10n(
                context,
                'Velocity: speed + direction.',
                'Belosidad: bilis + direksyon.',
              ),
        ok: true,
      );

      if (_placed.length == _motionExamples.length) {
        _finishTimer?.cancel();
        final delay = AppScope.of(context).animation
            ? const Duration(milliseconds: 850)
            : Duration.zero;
        _finishTimer = Timer(delay, _finish);
      }
      return;
    }

    HapticFeedback.mediumImpact();
    _showFeedback(
      example.category == _MotionCategory.velocity
          ? l10n(
              context,
              'Look for a direction word. Try again!',
              'Hanapin ang salitang direksyon. Subukan muli!',
            )
          : l10n(
              context,
              'No direction word? Then it is speed. Try again!',
              'Walang direksyon? Bilis iyon. Subukan muli!',
            ),
      ok: false,
    );
  }

  void _finish() {
    if (!mounted || _finished || _placed.length != _motionExamples.length) {
      return;
    }
    if (!_recorded) {
      _recorded = true;
      AppScope.of(context).recordChallenge(
        _placed.length,
        total: _motionExamples.length,
        sessionId: 2,
      );
    }
    setState(() {
      _feedback = null;
      _finished = true;
    });
  }

  void _answerLane(_LaneCategory category) {
    if (_finished ||
        _laneAnswers[_laneQuestion] == _laneQuestions[_laneQuestion].answer ||
        _laneAnswers[_laneQuestion] == category) {
      return;
    }
    AppScope.of(context).click();
    HapticFeedback.selectionClick();
    setState(() {
      _laneAttempts[_laneQuestion]++;
      _laneAnswers[_laneQuestion] = category;
      if (category == _laneQuestions[_laneQuestion].answer) {
        if (_laneAttempts[_laneQuestion] == 1) _laneFirstTry++;
      } else {
        _laneRetries++;
      }
    });
  }

  void _nextLaneQuestion() {
    if (_laneAnswers[_laneQuestion] != _laneQuestions[_laneQuestion].answer ||
        _finished) {
      return;
    }
    if (_laneQuestion == _laneQuestions.length - 1) {
      if (!_recorded) {
        _recorded = true;
        AppScope.of(context).recordChallenge(
          _laneScore,
          total: _laneQuestions.length,
          sessionId: 2,
        );
      }
      setState(() => _finished = true);
      return;
    }
    setState(() => _laneQuestion++);
  }

  void _startLevelTwo() {
    AppScope.of(context).click();
    setState(() {
      _levelOne = false;
      _levelThree = false;
      _placed.clear();
      _feedback = null;
      _finished = false;
      _recorded = false;
    });
  }

  void _retryLevelOne() {
    AppScope.of(context).click();
    setState(() {
      _laneAnswers.fillRange(0, _laneAnswers.length, null);
      _laneAttempts.fillRange(0, _laneAttempts.length, 0);
      _laneQuestion = 0;
      _laneFirstTry = 0;
      _laneRetries = 0;
      _finished = false;
      _recorded = false;
    });
  }

  void _startLevelThree() {
    _feedbackTimer?.cancel();
    _finishTimer?.cancel();
    AppScope.of(context).click();
    setState(() {
      _levelOne = false;
      _levelThree = true;
      _levelThreeAnswers.fillRange(0, _levelThreeAnswers.length, null);
      _feedback = null;
      _finished = false;
      _recorded = false;
    });
  }

  void _answerLevelThree(int index, bool answer) {
    if (_levelThreeAnswers[index] != null || _finished) return;
    AppScope.of(context).click();
    setState(() => _levelThreeAnswers[index] = answer);
    if (_levelThreeAnswers.every((value) => value != null)) {
      _finishTimer?.cancel();
      final delay = AppScope.of(context).animation
          ? const Duration(milliseconds: 700)
          : Duration.zero;
      _finishTimer = Timer(delay, _finishLevelThree);
    }
  }

  void _finishLevelThree() {
    if (!mounted ||
        _finished ||
        !_levelThreeAnswers.every((value) => value != null)) {
      return;
    }
    if (!_recorded) {
      _recorded = true;
      AppScope.of(context).recordChallenge(
        _levelThreeScore,
        total: _levelThreeAnswers.length,
        sessionId: 2,
      );
    }
    setState(() => _finished = true);
  }

  void _playAgain() {
    AppScope.of(context).click();
    _feedbackTimer?.cancel();
    _finishTimer?.cancel();
    setState(() {
      if (_levelOne) {
        _laneAnswers.fillRange(0, _laneAnswers.length, null);
        _laneAttempts.fillRange(0, _laneAttempts.length, 0);
        _laneQuestion = 0;
        _laneFirstTry = 0;
        _laneRetries = 0;
      } else if (_levelThree) {
        _levelThreeAnswers.fillRange(0, _levelThreeAnswers.length, null);
      } else {
        _placed.clear();
      }
      _feedback = null;
      _finished = false;
      _recorded = false;
    });
  }

  void _openQuiz() {
    AppScope.of(context).click();
    go(
      context,
      const IndividualChallengeScreen(
        sessionId: 2,
        stageTitle: 'Quiz',
      ),
    );
  }

  void _howToPlay() {
    showHowToPlayDialog(
      context,
      title: _levelOne
          ? l10n(context, 'Session 2 · Choose the Lane',
              'Sesyon 2 · Piliin ang Lane')
          : _levelThree
              ? l10n(context, 'Session 2 · True or False',
                  'Sesyon 2 · Tama o Mali')
              : l10n(context, 'Session 2 · Sort the Motion',
                  'Sesyon 2 · I-sort ang Galaw'),
      steps: _levelOne
          ? [
              l10n(context, 'Read the movement shown in each question.',
                  'Basahin ang galaw sa bawat tanong.'),
              l10n(context, 'Choose SPEED, VELOCITY, or ACCELERATION.',
                  'Piliin ang SPEED, VELOCITY, o ACCELERATION.'),
              l10n(
                  context,
                  'Review the feedback, then continue to the next question.',
                  'Basahin ang paliwanag, saka magpatuloy sa susunod na tanong.'),
            ]
          : _levelThree
              ? [
                  l10n(context, 'Read each motion statement carefully.',
                      'Basahing mabuti ang bawat pahayag tungkol sa galaw.'),
                  l10n(context, 'Tap TRUE when the statement is correct.',
                      'Piliin ang TAMA kapag wasto ang pahayag.'),
                  l10n(context, 'Tap FALSE when the statement is incorrect.',
                      'Piliin ang MALI kapag hindi wasto ang pahayag.'),
                ]
              : [
                  l10n(
                    context,
                    'Drag a card into SPEED if it tells only how fast something moves.',
                    'I-drag ang card sa SPEED kung sinasabi lang kung gaano kabilis gumalaw.',
                  ),
                  l10n(
                    context,
                    'Drag it into VELOCITY if it tells how fast and the direction.',
                    'I-drag ito sa VELOCITY kung sinasabi ang bilis at direksyon.',
                  ),
                  l10n(
                    context,
                    'Each correct drop earns 1 star. A wrong drop bounces back so you can try again.',
                    'Bawat tamang drop ay may 1 bituin. Ang maling drop ay bumabalik para subukan muli.',
                  ),
                ],
      example: _levelOne
          ? l10n(
              context,
              'Speed has no direction; velocity includes direction.',
              'Walang direksyon ang speed; may direksyon ang velocity.')
          : _levelThree
              ? l10n(
                  context,
                  'Speed is how fast; velocity also includes direction.',
                  'Speed ang bilis; kasama sa velocity ang direksyon.')
              : l10n(
                  context,
                  'Example: “60 km/h” is speed. “40 km/h north” is velocity.',
                  'Halimbawa: “60 km/h” ay speed. “40 km/h pahilaga” ay velocity.',
                ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    final animate = AppScope.of(context).animation;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: kAppBackground,
        bottomNavigationBar: const SessionPageNavigationBar(
          sessionId: 2,
          currentPage: SessionPage.challenge,
        ),
        body: SafeArea(
          bottom: false,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_levelOne)
                const Positioned.fill(
                  child: ColoredBox(color: Color(0xFFC8E7FF)),
                )
              else
                const Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(painter: _SortScenePainter()),
                  ),
                ),
              Column(
                children: [
                  _header(tagalog),
                  Expanded(
                    child: _levelOne
                        ? Stack(children: [
                            Positioned.fill(child: _levelOneBoard(tagalog)),
                            if (_finished)
                              Positioned.fill(
                                  child: _resultOverlay(tagalog, animate)),
                          ])
                        : Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                            child: Column(children: [
                              _levelThree
                                  ? _levelThreeInstruction(tagalog)
                                  : _instructionCard(tagalog),
                              const SizedBox(height: 8),
                              Expanded(
                                child: Stack(children: [
                                  Positioned.fill(
                                    child: _levelThree
                                        ? _levelThreeBoard(tagalog)
                                        : _board(tagalog),
                                  ),
                                  if (_feedback != null)
                                    Positioned(
                                      top: 0,
                                      left: 0,
                                      right: 0,
                                      child: IgnorePointer(
                                        child: TweenAnimationBuilder<double>(
                                          tween: Tween(begin: 0, end: 1),
                                          duration: animate
                                              ? const Duration(
                                                  milliseconds: 220)
                                              : Duration.zero,
                                          builder: (context, value, child) =>
                                              Opacity(
                                            opacity: value.clamp(0, 1),
                                            child: Transform.translate(
                                              offset:
                                                  Offset(0, (1 - value) * -10),
                                              child: child,
                                            ),
                                          ),
                                          child: _feedbackBanner(tagalog),
                                        ),
                                      ),
                                    ),
                                  if (_finished)
                                    Positioned.fill(
                                        child:
                                            _resultOverlay(tagalog, animate)),
                                ]),
                              ),
                            ]),
                          ),
                  ),
                  if (!_levelOne)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                      child: _levelThree
                          ? _levelThreeRewardBar(tagalog)
                          : _rewardBar(tagalog),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- header

  Widget _header(bool tagalog) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF08265F), Color(0xFF1A63C8)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _headerButton(
            icon: Icons.arrow_back_rounded,
            tooltip: l10n(context, 'Back', 'Bumalik'),
            onTap: () {
              final nav = Navigator.of(context);
              if (nav.canPop()) {
                nav.pop();
              } else {
                nav.popUntil((route) => route.isFirst);
              }
            },
          ),
          const SizedBox(width: 5),
          _headerButton(
            icon: Icons.home_rounded,
            tooltip: l10n(context, 'Home', 'Tahanan'),
            onTap: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _levelBadge(),
                    const SizedBox(width: 6),
                    Flexible(
                      child: _levelOne || _levelThree
                          ? _headerHint(_levelOne
                              ? l10n(context, 'CHOOSE A LANE', 'PUMILI NG LANE')
                              : l10n(context, 'TAP TO ANSWER',
                                  'PINDUTIN ANG SAGOT'))
                          : _dragChip(),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: _levelOne
                              ? l10n(context, 'CHALLENGE: ', 'HAMON: ')
                              : _levelThree
                                  ? l10n(context, 'TRUE OR ', 'TAMA O ')
                                  : l10n(context, 'SORT THE ', 'I-SORT ANG '),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            letterSpacing: -.2,
                            shadows: [
                              Shadow(
                                color: Color(0x66000000),
                                offset: Offset(0, 2),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                        TextSpan(
                          text: _levelOne
                              ? l10n(
                                  context, 'CHOOSE THE LANE', 'PILIIN ANG LANE')
                              : _levelThree
                                  ? l10n(context, 'FALSE', 'MALI')
                                  : l10n(context, 'MOTION', 'GALAW'),
                          style: const TextStyle(
                            color: C.amber,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            letterSpacing: -.5,
                            shadows: [
                              Shadow(
                                color: Color(0x99000000),
                                offset: Offset(0, 3),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Text(
                  l10n(
                    context,
                    _levelOne
                        ? 'Speed, Velocity, or Acceleration?'
                        : _levelThree
                            ? 'Read each statement. Choose TRUE or FALSE.'
                            : 'Speed or Velocity? Drag to sort.',
                    _levelOne
                        ? 'Speed, Velocity, o Acceleration?'
                        : _levelThree
                            ? 'Basahin ang pahayag. Piliin ang TAMA o MALI.'
                            : 'Bilis o Belosidad? I-drag para i-sort.',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .82),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                l10n(context, 'STARS', 'BITUIN'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .62),
                  fontSize: 6.2,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .6,
                ),
              ),
              const SizedBox(height: 2),
              AnimatedContainer(
                duration: AppScope.of(context).animation
                    ? const Duration(milliseconds: 220)
                    : Duration.zero,
                width: 68,
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: _stageScore == _stageTotal
                      ? C.green.withValues(alpha: .28)
                      : Colors.white.withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(20),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: .18)),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded, color: C.amber, size: 14),
                      const SizedBox(width: 3),
                      Text(
                        '$_stageScore/$_stageTotal',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _levelBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: C.amber,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: C.amber.withValues(alpha: .3),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.sports_score_rounded, color: C.navy, size: 12),
          const SizedBox(width: 4),
          Text(
            _levelOne
                ? l10n(context, 'LEVEL 1', 'ANTAS 1')
                : _levelThree
                    ? l10n(context, 'LEVEL 3', 'ANTAS 3')
                    : l10n(context, 'LEVEL 2', 'ANTAS 2'),
            style: const TextStyle(
              color: C.navy,
              fontSize: 8.5,
              fontWeight: FontWeight.w900,
              letterSpacing: .4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _dragChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: Colors.white.withValues(alpha: .18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.pan_tool_alt_rounded, color: Colors.white, size: 10),
          const SizedBox(width: 3),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                l10n(context, 'DRAG & DROP', 'I-DRAG'),
                maxLines: 1,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .85),
                  fontSize: 7.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerHint(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: Colors.white.withValues(alpha: .18)),
        ),
        child: Text(label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 7.5,
                fontWeight: FontWeight.w900)),
      );

  Widget _headerButton({
    required IconData icon,
    required VoidCallback onTap,
    String? tooltip,
  }) {
    final button = Material(
      color: Colors.white.withValues(alpha: .15),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }

  // ----------------------------------------------------------- instruction

  Widget _instructionCard(bool tagalog) {
    const base = TextStyle(
      color: C.navy,
      fontSize: 10.5,
      fontWeight: FontWeight.w600,
      height: 1.25,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB9DCF7)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140B1F4B),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: C.blue.withValues(alpha: .12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.touch_app_rounded, color: C.blue, size: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: l10n(
                      context,
                      'Drag each example into the correct category: ',
                      'I-drag ang bawat halimbawa sa tamang kategorya: ',
                    ),
                    style: base,
                  ),
                  TextSpan(
                    text: l10n(context, 'SPEED', 'BILIS'),
                    style: base.copyWith(
                      color: C.blue,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  TextSpan(
                    text: l10n(context, ' or ', ' o '),
                    style: base,
                  ),
                  TextSpan(
                    text: l10n(context, 'VELOCITY', 'BELOSIDAD'),
                    style: base.copyWith(
                      color: C.purple,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const TextSpan(text: '.', style: base),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: _howToPlay,
            tooltip: l10n(context, 'How to Play', 'Paano Laruin'),
            icon:
                const Icon(Icons.help_outline_rounded, color: C.blue, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------- board

  Widget _board(bool tagalog) {
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 720;
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 4,
                child: _givenPanel(tagalog, horizontal: false),
              ),
              const SizedBox(width: 10),
              Expanded(flex: 6, child: _dropZoneRow(tagalog)),
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: _dropZoneRow(tagalog)),
            const SizedBox(height: 8),
            SizedBox(
              height: 132,
              child: _givenPanel(tagalog, horizontal: true),
            ),
          ],
        );
      },
    );
  }

  Widget _levelOneBoard(bool tagalog) {
    final question = _laneQuestions[_laneQuestion];
    final answer = _laneAnswers[_laneQuestion];
    final vehicle = switch (_laneQuestion) {
      0 || 2 || 4 => VehicleType.bicycle,
      1 || 3 => VehicleType.bus,
      _ => VehicleType.car,
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 14),
      children: [
        _laneScoreboard(),
        const SizedBox(height: 8),
        _laneScene(vehicle),
        const SizedBox(height: 8),
        _laneSituation(question, answer, tagalog),
        const SizedBox(height: 8),
        Text(l10n(context, 'CHOOSE A LANE', 'PUMILI NG LANE'),
            style: const TextStyle(
                color: C.navy, fontSize: 10, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        Row(children: [
          Expanded(child: _laneOption(_LaneCategory.speed, answer)),
          const SizedBox(width: 5),
          Expanded(child: _laneOption(_LaneCategory.velocity, answer)),
          const SizedBox(width: 5),
          Expanded(child: _laneOption(_LaneCategory.acceleration, answer)),
        ]),
        if (answer != null) ...[
          const SizedBox(height: 7),
          _laneFeedback(question, answer, tagalog),
        ],
        if (answer == question.answer) ...[
          const SizedBox(height: 7),
          SizedBox(
            height: 42,
            child: FilledButton.icon(
              onPressed: _nextLaneQuestion,
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: Text(
                _laneQuestion == _laneQuestions.length - 1
                    ? l10n(context, 'FINISH LEVEL 1', 'TAPUSIN ANG ANTAS 1')
                    : l10n(context, 'NEXT QUESTION', 'SUSUNOD NA TANONG'),
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: C.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11)),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        _laneMissionStrip(),
        const SizedBox(height: 8),
        _laneMechanicsAndFocus(),
      ],
    );
  }

  Widget _laneScoreboard() => Row(children: [
        _laneMetric(Icons.flag_rounded, l10n(context, 'MISSION', 'MISYON'),
            '${_laneQuestion + 1} / ${_laneQuestions.length}', C.blue),
        const SizedBox(width: 5),
        _laneMetric(
            Icons.check_circle_rounded,
            l10n(context, 'FIRST TRY', 'UNANG SUBOK'),
            '$_laneFirstTry / 8',
            C.green),
        const SizedBox(width: 5),
        _laneMetric(Icons.refresh_rounded, l10n(context, 'RETRIES', 'ULIT'),
            '$_laneRetries', C.orange),
      ]);

  Widget _laneMetric(IconData icon, String label, String value, Color color) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(11),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x220B1F4B),
                  blurRadius: 4,
                  offset: Offset(0, 2)),
            ],
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: Colors.white, size: 17),
            const SizedBox(width: 4),
            Flexible(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 7,
                            fontWeight: FontWeight.w900)),
                    Text(value,
                        maxLines: 1,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w900)),
                  ]),
            ),
          ]),
        ),
      );

  Widget _laneScene(VehicleType vehicle) => Container(
        height: 154,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [
            BoxShadow(
                color: Color(0x330B1F4B), blurRadius: 6, offset: Offset(0, 3)),
          ],
        ),
        child: Stack(children: [
          const Positioned.fill(
              child: CustomPaint(painter: _LaneCityPainter())),
          Positioned(
            left: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                  color: C.navy.withValues(alpha: .82),
                  borderRadius: BorderRadius.circular(8)),
              child: Text('QUESTION ${_laneQuestion + 1} / 8',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w900)),
            ),
          ),
          const Positioned(right: 14, top: 28, child: _LaneSpeedSign()),
          Positioned(
            bottom: 18,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 96,
                height: 58,
                child: FittedBox(
                    fit: BoxFit.contain,
                    child: VehicleWidget(type: vehicle, width: 95)),
              ),
            ),
          ),
          Positioned(
            left: 8,
            bottom: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                  color: C.navy.withValues(alpha: .85),
                  borderRadius: BorderRadius.circular(7)),
              child: Text(
                _laneQuestion < 8
                    ? l10n(context, 'MOTION MISSION', 'MISYON SA GALAW')
                    : '',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ]),
      );

  Widget _laneSituation(
      _LaneQuestion question, _LaneCategory? answer, bool tagalog) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFFF7A7A), width: 1.4),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.traffic_rounded, color: C.red, size: 24),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              l10n(context, 'CURRENT SITUATION · QUESTION ${_laneQuestion + 1}',
                  'KASALUKUYANG SITWASYON · TANONG ${_laneQuestion + 1}'),
              style: const TextStyle(
                  color: C.red, fontSize: 9.5, fontWeight: FontWeight.w900),
            ),
          ),
        ]),
        const SizedBox(height: 6),
        Text(tagalog ? question.promptTl : question.prompt,
            style: const TextStyle(
                color: C.navy,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                height: 1.25)),
        const SizedBox(height: 5),
        Text(
          answer == question.answer
              ? l10n(
                  context,
                  'Correct lane selected. Continue to the next question.',
                  'Napili ang tamang lane. Magpatuloy sa susunod na tanong.')
              : l10n(context, 'Choose the correct lane below.',
                  'Piliin ang tamang lane sa ibaba.'),
          style: const TextStyle(
              color: C.blue, fontSize: 9.5, fontWeight: FontWeight.w800),
        ),
      ]),
    );
  }

  Widget _laneFeedback(
      _LaneQuestion question, _LaneCategory answer, bool tagalog) {
    final correct = answer == question.answer;
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: correct ? const Color(0xFFE0F6E8) : const Color(0xFFFFE4E5),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: correct ? C.green : C.red),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: correct ? C.green : C.red, size: 18),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            correct
                ? '${l10n(context, 'Correct!', 'Tama!')} ${tagalog ? question.explanationTl : question.explanation}'
                : '${l10n(context, 'Not quite. Correct lane:', 'Hindi pa. Tamang lane:')} ${_laneLabel(question.answer)}. ${tagalog ? question.explanationTl : question.explanation}',
            style: TextStyle(
                color:
                    correct ? const Color(0xFF176B3B) : const Color(0xFF9B2730),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                height: 1.25),
          ),
        ),
      ]),
    );
  }

  Widget _laneMissionStrip() => Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(l10n(context, 'MISSIONS', 'MGA MISYON'),
                style: const TextStyle(
                    color: C.navy, fontSize: 11, fontWeight: FontWeight.w900)),
            Text('${_laneQuestion + 1} / ${_laneQuestions.length}',
                style: const TextStyle(
                    color: C.navy, fontSize: 10, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            for (var i = 0; i < _laneQuestions.length; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: Container(
                  height: 27,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i < _laneQuestion
                        ? (_laneAnswers[i] == _laneQuestions[i].answer
                            ? C.green
                            : C.red)
                        : i == _laneQuestion
                            ? C.blue
                            : const Color(0xFFE5EDF5),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(i < _laneQuestion ? '✓' : '${i + 1}',
                      style: TextStyle(
                          color: i <= _laneQuestion ? Colors.white : C.navy,
                          fontSize: 11,
                          fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ]),
        ]),
      );

  Widget _laneMechanicsAndFocus() => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _laneInfoPanel(
              Icons.settings_rounded,
              l10n(context, 'GAME MECHANICS', 'MEKANIKA NG LARO'),
              [
                l10n(context, 'Tap a lane to answer',
                    'Pindutin ang lane para sumagot'),
                l10n(
                    context, 'Review the explanation', 'Basahin ang paliwanag'),
                l10n(context, 'Continue through 8 questions',
                    'Sagutin ang 8 tanong'),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _laneInfoPanel(
              Icons.emoji_events_rounded,
              l10n(context, 'MOTION FOCUS', 'PAKSA NG GALAW'),
              [
                l10n(context, 'Speed · how fast', 'Speed · gaano kabilis'),
                l10n(context, 'Velocity · speed + direction',
                    'Velocity · bilis + direksyon'),
                l10n(context, 'Acceleration · changing velocity',
                    'Acceleration · pagbabago ng velocity'),
              ],
            ),
          ),
        ],
      );

  Widget _laneInfoPanel(IconData icon, String title, List<String> details) =>
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: C.orange, size: 14),
            const SizedBox(width: 4),
            Expanded(
              child: Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: C.navy, fontSize: 8, fontWeight: FontWeight.w900)),
            ),
          ]),
          const SizedBox(height: 5),
          for (final detail in details)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text('• $detail',
                  style: const TextStyle(
                      color: C.navy, fontSize: 8, height: 1.15)),
            ),
        ]),
      );

  String _laneLabel(_LaneCategory category) => switch (category) {
        _LaneCategory.speed => l10n(context, 'SPEED', 'BILIS'),
        _LaneCategory.velocity => l10n(context, 'VELOCITY', 'VELOCITY'),
        _LaneCategory.acceleration =>
          l10n(context, 'ACCELERATION', 'ACCELERATION'),
      };

  Widget _laneOption(_LaneCategory category, _LaneCategory? selected) {
    final question = _laneQuestions[_laneQuestion];
    final correct = category == question.answer;
    final isPicked = category == selected;
    final baseColor = switch (category) {
      _LaneCategory.speed => const Color(0xFF1688F5),
      _LaneCategory.velocity => const Color(0xFF18A95B),
      _LaneCategory.acceleration => const Color(0xFF923CE4),
    };
    final color = selected == null
        ? baseColor
        : correct
            ? C.green
            : isPicked
                ? C.red
                : baseColor.withValues(alpha: .45);
    final icon = switch (category) {
      _LaneCategory.speed => Icons.speed_rounded,
      _LaneCategory.velocity => Icons.explore_rounded,
      _LaneCategory.acceleration => Icons.bolt_rounded,
    };
    return SizedBox(
      height: 76,
      child: FilledButton(
        onPressed:
            selected == question.answer ? null : () => _answerLane(category),
        style: FilledButton.styleFrom(
          backgroundColor: color,
          disabledBackgroundColor: color,
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
              side: BorderSide(
                  color: Colors.white.withValues(alpha: .82), width: 1.5)),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 24),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(_laneLabel(category),
                style:
                    const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
          ),
        ]),
      ),
    );
  }

  Widget _levelThreeInstruction(bool tagalog) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB9DCF7)),
      ),
      child: Row(children: [
        const Icon(Icons.touch_app_rounded, color: C.blue, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            l10n(
              context,
              'Read each statement carefully. Tap TRUE if it is correct and FALSE if it is false.',
              'Basahing mabuti ang bawat pahayag. Piliin ang TAMA kung wasto at MALI kung hindi.',
            ),
            style: const TextStyle(
                color: C.navy, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ),
      ]),
    );
  }

  Widget _levelThreeBoard(bool tagalog) {
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: _levelThreeStatementsEn.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) => _levelThreeCard(i, tagalog),
    );
  }

  Widget _levelThreeCard(int index, bool tagalog) {
    final selected = _levelThreeAnswers[index];
    final correctAnswer = _levelThreeCorrect[index];
    final isCorrect = selected == correctAnswer;
    final statement = tagalog
        ? _levelThreeStatementsTl[index]
        : _levelThreeStatementsEn[index];
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1685E5), width: 1.5),
        boxShadow: const [
          BoxShadow(
              color: Color(0x140B1F4B), blurRadius: 5, offset: Offset(0, 2)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration:
                const BoxDecoration(color: C.blue, shape: BoxShape.circle),
            child: Text('${index + 1}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(statement,
                style: const TextStyle(
                    color: C.navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    height: 1.2)),
          ),
        ]),
        const SizedBox(height: 9),
        Row(children: [
          Expanded(child: _trueFalseButton(index, true, selected)),
          const SizedBox(width: 8),
          Expanded(child: _trueFalseButton(index, false, selected)),
        ]),
        if (selected != null) ...[
          const SizedBox(height: 7),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(isCorrect ? Icons.check_circle_rounded : Icons.info_rounded,
                color: isCorrect ? C.green : C.red, size: 16),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                isCorrect
                    ? l10n(context, 'Correct!', 'Tama!')
                    : '${l10n(context, 'Review:', 'Tandaan:')} ${tagalog ? _levelThreeExplanationsTl[index] : _levelThreeExplanationsEn[index]}',
                style: TextStyle(
                    color: isCorrect ? C.green : C.navy,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    height: 1.2),
              ),
            ),
          ]),
        ],
      ]),
    );
  }

  Widget _trueFalseButton(int index, bool value, bool? selected) {
    final answer = _levelThreeCorrect[index];
    final answered = selected != null;
    final isSelected = selected == value;
    final revealedCorrect = answered && value == answer;
    final isWrongSelection = isSelected && value != answer;
    final color = revealedCorrect
        ? const Color(0xFF19A94B)
        : isWrongSelection
            ? const Color(0xFFE23B3B)
            : value
                ? const Color(0xFF19A94B)
                : const Color(0xFFE23B3B);
    return Opacity(
      opacity: answered && !revealedCorrect && !isWrongSelection ? .42 : 1,
      child: SizedBox(
        height: 42,
        child: FilledButton.icon(
          onPressed: answered ? null : () => _answerLevelThree(index, value),
          icon: Icon(
              answered && value == answer
                  ? Icons.check_rounded
                  : value
                      ? Icons.check_rounded
                      : Icons.close_rounded,
              size: 17),
          label: Text(
            value
                ? l10n(context, 'TRUE', 'TAMA')
                : l10n(context, 'FALSE', 'MALI'),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            disabledBackgroundColor: color,
            disabledForegroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
          ),
        ),
      ),
    );
  }

  Widget _dropZoneRow(bool tagalog) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _dropZone(_MotionCategory.speed, tagalog),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _dropZone(_MotionCategory.velocity, tagalog),
        ),
      ],
    );
  }

  Widget _dropZone(_MotionCategory category, bool tagalog) {
    final color = _categoryColor(category);
    final items = [
      for (var i = 0; i < _motionExamples.length; i++)
        if (_placed[i] == category) i,
    ];
    return DragTarget<int>(
      onWillAcceptWithDetails: (details) =>
          !_finished && !_placed.containsKey(details.data),
      onAcceptWithDetails: (details) => _drop(details.data, category),
      builder: (context, candidates, rejected) {
        final hovering = candidates.isNotEmpty;
        final animate = AppScope.of(context).animation;
        return AnimatedContainer(
          duration: animate ? const Duration(milliseconds: 150) : Duration.zero,
          decoration: BoxDecoration(
            color: hovering
                ? Color.alphaBlend(
                    color.withValues(alpha: .12),
                    Colors.white,
                  )
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: hovering ? .28 : .12),
                blurRadius: hovering ? 14 : 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hovering ? color : color.withValues(alpha: .38),
              width: hovering ? 3 : 1.6,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Column(
              children: [
                _dropHeader(category, items.length, color),
                Expanded(
                  child: Container(
                    color: Color.alphaBlend(
                      color.withValues(alpha: .045),
                      Colors.white,
                    ),
                    padding: const EdgeInsets.all(6),
                    child: items.isEmpty
                        ? _emptyDrop(category, color, hovering)
                        : ListView.separated(
                            padding: EdgeInsets.zero,
                            itemCount: items.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 5),
                            itemBuilder: (context, i) => _placedTile(
                              items[i],
                              category,
                              tagalog,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _dropHeader(_MotionCategory category, int count, Color color) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: BoxDecoration(color: color),
      child: Row(
        children: [
          Icon(_categoryIcon(category), color: Colors.white, size: 16),
          const SizedBox(width: 4),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                _categoryLabel(category),
                maxLines: 1,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .4,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .22),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 8.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyDrop(
    _MotionCategory category,
    Color color,
    bool hovering,
  ) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _categoryIcon(category),
              size: 34,
              color: color.withValues(alpha: hovering ? .55 : .28),
            ),
            const SizedBox(height: 5),
            Text(
              hovering
                  ? l10n(context, 'Release to sort', 'Bitawan para i-sort')
                  : l10n(
                      context,
                      'Drop examples here',
                      'I-drop ang mga halimbawa rito',
                    ),
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                color: color.withValues(alpha: hovering ? .95 : .7),
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              l10n(context, 'Drag from the cards', 'I-drag mula sa mga card'),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: C.navy.withValues(alpha: .42),
                fontSize: 7.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placedTile(
    int index,
    _MotionCategory category,
    bool tagalog,
  ) {
    final example = _motionExamples[index];
    final color = _categoryColor(category);
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 5, 5, 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: .25)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0B1F4B),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 17,
            height: 17,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .14),
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}',
              style: TextStyle(
                color: color,
                fontSize: 8.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              tagalog ? example.textTl : example.textEn,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: C.navy,
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
            ),
          ),
          const SizedBox(width: 2),
          const Icon(Icons.check_circle_rounded, color: C.green, size: 13),
        ],
      ),
    );
  }

  Widget _givenPanel(bool tagalog, {required bool horizontal}) {
    final remaining = [
      for (var i = 0; i < _motionExamples.length; i++)
        if (!_placed.containsKey(i)) i,
    ];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140B1F4B),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFB9DCF7)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _givenHeader(remaining.length),
            Expanded(
              child: remaining.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            color: C.green,
                            size: 34,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n(
                              context,
                              'All examples sorted!',
                              'Naayos na ang lahat ng halimbawa!',
                            ),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: C.green,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    )
                  : horizontal
                      ? ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                          itemCount: remaining.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, i) {
                            final index = remaining[i];
                            return SizedBox(
                              width: 218,
                              child: _exampleCard(index, tagalog),
                            );
                          },
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                          itemCount: remaining.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 6),
                          itemBuilder: (context, i) {
                            final index = remaining[i];
                            return _exampleCard(index, tagalog);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _givenHeader(int remaining) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE3F2FD))),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: C.blue.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.list_alt_rounded, color: C.blue, size: 15),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              l10n(context, 'GIVEN EXAMPLES', 'MGA HALIMBAWA'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: C.navy,
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
                letterSpacing: .5,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
            decoration: BoxDecoration(
              color: C.blue.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              l10n(
                context,
                '$remaining LEFT',
                '$remaining NATITIRA',
              ),
              style: const TextStyle(
                color: C.blue,
                fontSize: 7.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _exampleCard(int index, bool tagalog, {bool dragging = false}) {
    final example = _motionExamples[index];
    final card = Container(
      padding: const EdgeInsets.fromLTRB(7, 6, 6, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFB9DCF7),
          width: dragging ? 2 : 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: C.blue.withValues(alpha: dragging ? .28 : .10),
            blurRadius: dragging ? 14 : 5,
            offset: Offset(0, dragging ? 6 : 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: C.amber,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                color: C.navy,
                fontSize: 10,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              tagalog ? example.textTl : example.textEn,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: C.navy,
                fontSize: 10.2,
                fontWeight: FontWeight.w700,
                height: 1.18,
              ),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 34,
            height: 34,
            child: Center(child: _exampleIcon(example)),
          ),
          const SizedBox(width: 2),
          Icon(
            Icons.drag_indicator_rounded,
            color: C.navy.withValues(alpha: .28),
            size: 13,
          ),
        ],
      ),
    );

    if (dragging) return card;
    return Draggable<int>(
      data: index,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: 236,
          height: 58,
          child: _exampleCard(index, tagalog, dragging: true),
        ),
      ),
      childWhenDragging: Opacity(opacity: .35, child: card),
      child: card,
    );
  }

  Widget _exampleIcon(_MotionExample example) {
    if (example.vehicle != null) {
      return FittedBox(
        fit: BoxFit.contain,
        child: VehicleWidget(type: example.vehicle!, width: 40),
      );
    }
    return Icon(
      example.icon ?? Icons.directions_run_rounded,
      color: C.blue,
      size: 26,
    );
  }

  // -------------------------------------------------------------- feedback

  Widget _feedbackBanner(bool tagalog) {
    final ok = _feedbackOk;
    final color = ok ? C.answerGreen : C.answerRed;
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 7, 8, 7),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: .3),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.info_rounded,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              _feedback ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9.8,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ),
          if (ok) ...[
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .22),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: .35),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, color: C.amber, size: 11),
                  SizedBox(width: 2),
                  Text(
                    '+1',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- reward

  Widget _rewardBar(bool tagalog) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF08265F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: .12)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, color: C.amber, size: 16),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              l10n(
                context,
                'Reward: 1 Star for each correct answer',
                'Gantimpala: 1 bituin sa bawat tamang sagot',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: .88),
                fontSize: 9.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < _motionExamples.length; i++)
                Padding(
                  padding: const EdgeInsets.only(left: 1),
                  child: Icon(
                    i < _sortedCount
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: i < _sortedCount
                        ? C.amber
                        : Colors.white.withValues(alpha: .28),
                    size: 14,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _levelThreeRewardBar(bool tagalog) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF08265F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: .12)),
      ),
      child: Row(children: [
        const Icon(Icons.emoji_events_rounded, color: C.amber, size: 18),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            l10n(context, 'Reward: 1 Star for each correct answer',
                'Gantimpala: 1 bituin sa bawat tamang sagot'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: Colors.white.withValues(alpha: .9),
                fontSize: 9.2,
                fontWeight: FontWeight.w700),
          ),
        ),
        Text('$_levelThreeScore/3',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w900)),
        const SizedBox(width: 6),
        Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < _levelThreeAnswers.length; i++)
            Icon(
              _levelThreeAnswers[i] == _levelThreeCorrect[i]
                  ? Icons.star_rounded
                  : Icons.star_border_rounded,
              color: _levelThreeAnswers[i] == _levelThreeCorrect[i]
                  ? C.amber
                  : Colors.white38,
              size: 15,
            ),
        ]),
      ]),
    );
  }

  // ---------------------------------------------------------------- result

  Widget _resultOverlay(bool tagalog, bool animate) {
    return Container(
      color: C.navy.withValues(alpha: .48),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration:
                animate ? const Duration(milliseconds: 320) : Duration.zero,
            curve: Curves.easeOutBack,
            builder: (context, value, child) => Transform.scale(
              scale: .9 + .1 * value,
              child: Opacity(
                opacity: value.clamp(0, 1),
                child: child,
              ),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: _resultCard(tagalog),
            ),
          ),
        ),
      ),
    );
  }

  Widget _resultCard(bool tagalog) {
    if (_levelOne) return _levelOneResultCard(tagalog);
    if (_levelThree) return _levelThreeResultCard(tagalog);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.amber, width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: C.amber.withValues(alpha: .18),
              shape: BoxShape.circle,
              border: Border.all(color: C.amber, width: 2),
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: C.amber,
              size: 36,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n(context, 'SORTED!', 'NAKA-SORT NA!'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: C.navy,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n(
              context,
              'You sorted all ${_motionExamples.length} examples correctly.',
              'Naayos mo ang lahat ng ${_motionExamples.length} na halimbawa nang tama.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: C.navy.withValues(alpha: .68),
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _motionExamples.length; i++)
                const Icon(Icons.star_rounded, color: C.amber, size: 24),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n(
              context,
              '$_sortedCount / ${_motionExamples.length} STARS',
              '$_sortedCount / ${_motionExamples.length} NA BITUIN',
            ),
            style: const TextStyle(
              color: C.blue,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: .6,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton(
              onPressed: _playAgain,
              style: FilledButton.styleFrom(
                backgroundColor: C.amber,
                foregroundColor: C.navy,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                l10n(context, 'PLAY AGAIN', 'MAGLARO ULIT'),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: _startLevelThree,
              style: OutlinedButton.styleFrom(
                foregroundColor: C.blue,
                side: const BorderSide(color: C.blue, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                l10n(
                  context,
                  'NEXT: LEVEL 3',
                  'SUSUNOD: ANTAS 3',
                ),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _levelOneResultCard(bool tagalog) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.amber, width: 3),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 10)),
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.emoji_events_rounded, color: C.amber, size: 52),
        const SizedBox(height: 8),
        Text(l10n(context, 'LEVEL 1 COMPLETE!', 'TAPOS NA ANG ANTAS 1!'),
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: C.navy, fontSize: 21, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text(
            '$_laneScore / ${_laneQuestions.length} ${l10n(context, 'CORRECT', 'TAMA')}',
            style: const TextStyle(
                color: C.blue, fontSize: 14, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 1,
          children: [
            for (var i = 0; i < _laneAnswers.length; i++)
              Icon(
                _laneAnswers[i] == _laneQuestions[i].answer
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                color: C.amber,
                size: 22,
              ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: FilledButton(
            onPressed: _retryLevelOne,
            style: FilledButton.styleFrom(
                backgroundColor: C.amber,
                foregroundColor: C.navy,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            child: Text(l10n(context, 'RETRY LEVEL 1', 'ULITIN ANG ANTAS 1'),
                style: const TextStyle(fontWeight: FontWeight.w900)),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton(
            onPressed: _startLevelTwo,
            style: OutlinedButton.styleFrom(
              foregroundColor: C.blue,
              side: const BorderSide(color: C.blue, width: 1.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(l10n(context, 'NEXT: LEVEL 2', 'SUSUNOD: ANTAS 2'),
                style: const TextStyle(fontWeight: FontWeight.w900)),
          ),
        ),
      ]),
    );
  }

  Widget _levelThreeResultCard(bool tagalog) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.amber, width: 3),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 10)),
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.emoji_events_rounded, color: C.amber, size: 52),
        const SizedBox(height: 8),
        Text(
          l10n(context, 'LEVEL 3 COMPLETE!', 'TAPOS NA ANG ANTAS 3!'),
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: C.navy, fontSize: 21, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Text(
          '$_levelThreeScore / ${_levelThreeAnswers.length} ${l10n(context, 'CORRECT', 'TAMA')}',
          style: const TextStyle(
              color: C.blue, fontSize: 14, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < _levelThreeAnswers.length; i++)
            Icon(
              i < _levelThreeScore
                  ? Icons.star_rounded
                  : Icons.star_border_rounded,
              color: C.amber,
              size: 25,
            ),
        ]),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: FilledButton(
            onPressed: _playAgain,
            style: FilledButton.styleFrom(
              backgroundColor: C.amber,
              foregroundColor: C.navy,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(l10n(context, 'RETRY LEVEL 3', 'ULITIN ANG ANTAS 3'),
                style: const TextStyle(fontWeight: FontWeight.w900)),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton(
            onPressed: _openQuiz,
            style: OutlinedButton.styleFrom(
              foregroundColor: C.blue,
              side: const BorderSide(color: C.blue, width: 1.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
                l10n(context, 'NEXT: SESSION QUIZ', 'SUSUNOD: PAGSUSULIT'),
                style: const TextStyle(fontWeight: FontWeight.w900)),
          ),
        ),
      ]),
    );
  }
}

// ----------------------------------------------------------------- painter

class _LaneSpeedSign extends StatelessWidget {
  const _LaneSpeedSign();

  @override
  Widget build(BuildContext context) => Container(
        width: 42,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: C.red, width: 2),
          boxShadow: const [
            BoxShadow(
                color: Color(0x22000000), blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        child: const Text('50',
            style: TextStyle(
                color: C.navy, fontSize: 12, fontWeight: FontWeight.w900)),
      );
}

class _LaneCityPainter extends CustomPainter {
  const _LaneCityPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF58C6F5), Color(0xFFBDEBFA)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);

    final buildingColors = [
      const Color(0xFF4A84A8),
      const Color(0xFF6FA5C4),
      const Color(0xFF3B7097),
      const Color(0xFF85B7D0),
    ];
    for (var i = 0; i < 12; i++) {
      final bw = w / 15;
      final bh = h * (.15 + ((i * 17) % 9) / 50);
      final x = i * w / 12;
      final top = h * .52 - bh;
      final building = Rect.fromLTWH(x, top, bw, bh);
      canvas.drawRRect(
        RRect.fromRectAndRadius(building, const Radius.circular(2)),
        Paint()..color = buildingColors[i % buildingColors.length],
      );
      for (var row = 0; row < 4; row++) {
        canvas.drawRect(
          Rect.fromLTWH(x + 4, top + 5 + row * 8, 3, 4),
          Paint()..color = const Color(0xFFFFEFA8),
        );
        canvas.drawRect(
          Rect.fromLTWH(x + 10, top + 5 + row * 8, 3, 4),
          Paint()..color = const Color(0xFFFFEFA8),
        );
      }
    }

    canvas.drawRect(
      Rect.fromLTWH(0, h * .53, w, h * .22),
      Paint()..color = const Color(0xFF5FC66E),
    );
    for (final x in [w * .09, w * .84, w * .94]) {
      canvas.drawRect(
        Rect.fromLTWH(x, h * .52, 3, h * .17),
        Paint()..color = const Color(0xFF7E552F),
      );
      canvas.drawCircle(Offset(x + 1, h * .50), h * .055,
          Paint()..color = const Color(0xFF27A84A));
      canvas.drawCircle(Offset(x - 4, h * .52), h * .035,
          Paint()..color = const Color(0xFF39B95A));
    }

    final road = Path()
      ..moveTo(w * .39, h * .60)
      ..lineTo(w * .61, h * .60)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(road, Paint()..color = const Color(0xFF344150));
    final edge = Paint()
      ..color = const Color(0xFFFFF5D9)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(w * .39, h * .60), Offset(0, h), edge);
    canvas.drawLine(Offset(w * .61, h * .60), Offset(w, h), edge);
    final dash = Paint()..color = Colors.white;
    for (var i = 0; i < 4; i++) {
      final y = h * (.72 + i * .07);
      final x = w * .5;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: 5 + i * 2, height: 8),
            const Radius.circular(2)),
        dash,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LaneCityPainter oldDelegate) => false;
}

class _SortScenePainter extends CustomPainter {
  const _SortScenePainter();

  double _rand(int k) => ((math.sin(k * 12.9898) * 43758.5453) % 1).abs();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF7DD3FC), Color(0xFFE8F9FF)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), sky);

    canvas.drawCircle(
      Offset(w * .86, h * .12),
      h * .065,
      Paint()..color = const Color(0xFFFFE08A).withValues(alpha: .22),
    );
    canvas.drawCircle(
      Offset(w * .86, h * .12),
      h * .035,
      Paint()..color = const Color(0xFFFFE08A).withValues(alpha: .8),
    );

    _cloud(canvas, Offset(w * .12, h * .16), w * .11);
    _cloud(canvas, Offset(w * .46, h * .10), w * .08);
    _cloud(canvas, Offset(w * .72, h * .22), w * .09);

    final horizon = h * .64;
    final ground = h * .80;
    final buildingPaint = Paint()..color = const Color(0xFF9CC8E6);
    final windowPaint = Paint()
      ..color = const Color(0xFFFFF3B0).withValues(alpha: .55);
    for (var i = 0; i < 13; i++) {
      final bw = w / 14;
      final x = i * bw;
      final bh = h * (.08 + _rand(i + 3) * .12);
      final rect = Rect.fromLTWH(x + 2, horizon - bh, bw - 4, bh);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        buildingPaint,
      );
      for (var row = 0; row < 3; row++) {
        for (var col = 0; col < 2; col++) {
          if (_rand(i * 7 + row * 3 + col) > .45) continue;
          canvas.drawRect(
            Rect.fromLTWH(
              rect.left + 4 + col * (bw * .32),
              rect.top + 5 + row * 7,
              3,
              3,
            ),
            windowPaint,
          );
        }
      }
    }

    canvas.drawRect(
      Rect.fromLTWH(0, ground, w, h - ground),
      Paint()..color = const Color(0xFF8AD98B),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, ground, w, h * .015),
      Paint()..color = const Color(0xFF5DBE66),
    );

    final roadTop = h * .90;
    canvas.drawRect(
      Rect.fromLTWH(0, roadTop, w, h - roadTop),
      Paint()..color = const Color(0xFF3A4A5B),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, roadTop, w, h * .012),
      Paint()..color = const Color(0xFFE8F1F8),
    );

    final dash = Paint()..color = const Color(0xFFFFD75E);
    for (var x = 0.0; x < w; x += 34) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, roadTop + (h - roadTop) * .5, 18, 4),
          const Radius.circular(2),
        ),
        dash,
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(0, h - 4, w, 4),
      Paint()..color = Colors.white.withValues(alpha: .75),
    );

    _checker(canvas, Rect.fromLTWH(0, h - 26, 42, 22), 3, 5);
    _checker(canvas, Rect.fromLTWH(w - 42, h - 26, 42, 22), 3, 5);
  }

  void _cloud(Canvas canvas, Offset center, double radius) {
    final paint = Paint()..color = Colors.white.withValues(alpha: .72);
    canvas.drawCircle(center, radius * .5, paint);
    canvas.drawCircle(
      center + Offset(radius * .45, -radius * .1),
      radius * .38,
      paint,
    );
    canvas.drawCircle(
      center + Offset(-radius * .45, radius * .05),
      radius * .32,
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center + Offset(0, radius * .16),
          width: radius * 1.5,
          height: radius * .55,
        ),
        Radius.circular(radius * .3),
      ),
      paint,
    );
  }

  void _checker(Canvas canvas, Rect rect, int rows, int cols) {
    final cellW = rect.width / cols;
    final cellH = rect.height / rows;
    final dark = Paint()..color = const Color(0xFF17212B);
    final light = Paint()..color = Colors.white;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        canvas.drawRect(
          Rect.fromLTWH(
            rect.left + c * cellW,
            rect.top + r * cellH,
            cellW,
            cellH,
          ),
          (r + c).isEven ? dark : light,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SortScenePainter oldDelegate) => false;
}
