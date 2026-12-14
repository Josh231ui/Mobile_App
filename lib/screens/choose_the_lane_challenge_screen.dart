import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/session_page_navigation.dart';
import 'individual_challenge_screen.dart';

/// SESSION 2 - CHALLENGE: Choose the Lane.
///
/// A cartoon highway splits into three lanes: Speed, Velocity and
/// Acceleration. Each of the eight questions is answered by tapping the
/// matching lane.
class ChooseTheLaneChallengeScreen extends StatefulWidget {
  /// When set, the old challenge is being used as Session 2 Level 1 and this
  /// callback advances the student to Level 2 instead of the session quiz.
  final VoidCallback? onNextLevel;

  const ChooseTheLaneChallengeScreen({super.key, this.onNextLevel});

  @override
  State<ChooseTheLaneChallengeScreen> createState() =>
      _ChooseTheLaneChallengeScreenState();
}

class _LaneQuestion {
  final String promptEn;
  final String promptTl;
  final String whyEn;
  final String whyTl;
  final int lane;

  const _LaneQuestion({
    required this.promptEn,
    required this.promptTl,
    required this.whyEn,
    required this.whyTl,
    required this.lane,
  });
}

const _laneQuestions = <_LaneQuestion>[
  _LaneQuestion(
    promptEn: 'A bicycle travels at 12 m/s.',
    promptTl: 'Isang bisikleta ang bumibiyahe nang 12 m/s.',
    whyEn:
        'It only tells how fast the bicycle moves. There is no direction, so it is speed.',
    whyTl:
        'Sinasabi lang nito kung gaano kabilis ang bisikleta. Walang direksyon, kaya speed ito.',
    lane: 0,
  ),
  _LaneQuestion(
    promptEn: 'A bicycle travels at 12 m/s east.',
    promptTl: 'Isang bisikleta ang bumibiyahe nang 12 m/s pasilangan.',
    whyEn: 'It tells how fast and the direction (east), so it is velocity.',
    whyTl:
        'Sinasabi nito kung gaano kabilis at kung saan patungo (silangan), kaya velocity ito.',
    lane: 1,
  ),
  _LaneQuestion(
    promptEn: 'A bicycle speeds up from 3 m/s to 9 m/s.',
    promptTl: 'Bumibilis ang bisikleta mula 3 m/s hanggang 9 m/s.',
    whyEn:
        'The speed changes, so the velocity changes. A change in velocity is acceleration.',
    whyTl:
        'Nagbabago ang bilis, kaya nagbabago ang velocity. Ang pagbabago ng velocity ay acceleration.',
    lane: 2,
  ),
  _LaneQuestion(
    promptEn: "A bicycle's velocity changes by 3 m/s every second.",
    promptTl: 'Nagbabago ang velocity ng bisikleta nang 3 m/s bawat segundo.',
    whyEn: 'A change in velocity every second is acceleration (3 m/s²).',
    whyTl: 'Ang pagbabago ng velocity bawat segundo ay acceleration (3 m/s²).',
    lane: 2,
  ),
  _LaneQuestion(
    promptEn: 'A motorcycle travels at 20 m/s west.',
    promptTl: 'Isang motorsiklo ang bumibiyahe nang 20 m/s pakanluran.',
    whyEn: 'It tells how fast and the direction (west), so it is velocity.',
    whyTl:
        'Sinasabi nito kung gaano kabilis at kung saan patungo (kanluran), kaya velocity ito.',
    lane: 1,
  ),
  _LaneQuestion(
    promptEn: 'A motorcycle slows down from 20 m/s to 15 m/s.',
    promptTl: 'Bumabagal ang motorsiklo mula 20 m/s hanggang 15 m/s.',
    whyEn:
        'The motorcycle loses speed, so its velocity changes. That is acceleration.',
    whyTl:
        'Bumababa ang bilis ng motorsiklo, kaya nagbabago ang velocity. Iyon ay acceleration.',
    lane: 2,
  ),
  _LaneQuestion(
    promptEn: 'A motorcycle travels at 25 m/s.',
    promptTl: 'Isang motorsiklo ang bumibiyahe nang 25 m/s.',
    whyEn:
        'It only tells how fast the motorcycle moves. There is no direction, so it is speed.',
    whyTl:
        'Sinasabi lang nito kung gaano kabilis ang motorsiklo. Walang direksyon, kaya speed ito.',
    lane: 0,
  ),
  _LaneQuestion(
    promptEn: 'A vehicle keeps 20 m/s but turns left.',
    promptTl: 'Pareho pa rin ang 20 m/s ng sasakyan pero lumiko ito sa kaliwa.',
    whyEn:
        'The speed stays the same, but the direction changes. A change in direction is acceleration.',
    whyTl:
        'Pareho ang bilis, pero nagbago ang direksyon. Ang pagbabago ng direksyon ay acceleration.',
    lane: 2,
  ),
];

const _laneColors = <Color>[
  Color(0xFF1E88E5),
  Color(0xFF23A455),
  Color(0xFF7C3AED),
];

const _laneIcons = <IconData>[
  Icons.speed_rounded,
  Icons.explore_rounded,
  Icons.trending_up_rounded,
];

class _ChooseTheLaneChallengeScreenState
    extends State<ChooseTheLaneChallengeScreen>
    with SingleTickerProviderStateMixin {
  final List<int?> _picks = List<int?>.filled(_laneQuestions.length, null);
  final List<int> _seconds = List<int>.filled(_laneQuestions.length, 30);

  late final AnimationController _drive;
  Timer? _timer;
  bool _playing = false;
  bool _finished = false;
  int _index = 0;
  int _carLane = 1;

  _LaneQuestion get _question => _laneQuestions[_index];
  int? get _pick => _picks[_index];
  bool get _answered => _pick != null;
  bool get _correct => _pick == _question.lane;
  bool get _last => _index == _laneQuestions.length - 1;

  int get _score {
    var score = 0;
    for (var i = 0; i < _laneQuestions.length; i++) {
      if (_picks[i] == _laneQuestions[i].lane) score++;
    }
    return score;
  }

  @override
  void initState() {
    super.initState();
    _drive = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppScope.of(context).animation) {
      if (!_drive.isAnimating) _drive.repeat();
    } else {
      _drive.stop();
      _drive.value = .38;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _drive.dispose();
    super.dispose();
  }

  void _start() {
    AppScope.of(context).click();
    _timer?.cancel();
    setState(() {
      _playing = true;
      _finished = false;
      _index = 0;
      _carLane = 1;
      for (var i = 0; i < _laneQuestions.length; i++) {
        _picks[i] = null;
        _seconds[i] = 30;
      }
    });
    _armTimer();
  }

  void _armTimer() {
    _timer?.cancel();
    if (!_playing || _finished || _answered) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || !_playing || _finished || _answered) {
        timer.cancel();
        return;
      }
      if (_seconds[_index] <= 1) {
        timer.cancel();
        setState(() {
          _seconds[_index] = 0;
          _picks[_index] = -1;
        });
        return;
      }
      setState(() => _seconds[_index]--);
    });
  }

  void _pickLane(int lane) {
    if (_answered || !_playing || _finished) return;
    AppScope.of(context).click();
    _timer?.cancel();
    setState(() {
      _picks[_index] = lane;
      _carLane = lane;
    });
  }

  void _next() {
    if (!_answered || !_playing) return;
    AppScope.of(context).click();
    if (_last) {
      _finish();
      return;
    }
    _timer?.cancel();
    setState(() {
      _index++;
      _carLane = _picks[_index] ?? 1;
    });
    _armTimer();
  }

  void _back() {
    if (_index == 0) return;
    AppScope.of(context).click();
    _timer?.cancel();
    setState(() {
      _index--;
      _carLane = _picks[_index] ?? 1;
    });
  }

  void _finish() {
    if (_finished) return;
    _timer?.cancel();
    AppScope.of(context).recordChallenge(
      _score,
      total: _laneQuestions.length,
      sessionId: 2,
    );
    setState(() {
      _playing = false;
      _finished = true;
    });
  }

  void _playAgain() {
    _start();
  }

  void _howToPlay() {
    showHowToPlayDialog(
      context,
      title: l10n(
        context,
        'Session 2 · Choose the Lane',
        'Sesyon 2 · Piliin ang Lane',
      ),
      steps: [
        l10n(
          context,
          'Read the sentence at the top of the track.',
          'Basahin ang pangungusap sa itaas ng track.',
        ),
        l10n(
          context,
          'Tap SPEED when it tells only how fast something moves.',
          'I-tap ang SPEED kapag sinasabi lang kung gaano kabilis gumalaw.',
        ),
        l10n(
          context,
          'Tap VELOCITY when it tells how fast and the direction.',
          'I-tap ang VELOCITY kapag sinasabi ang bilis at direksyon.',
        ),
        l10n(
          context,
          'Tap ACCELERATION when the speed or direction changes.',
          'I-tap ang ACCELERATION kapag nagbabago ang bilis o direksyon.',
        ),
        l10n(
          context,
          'Answer 8 questions. Each correct lane gives +10 points.',
          'Sagutin ang 8 tanong. Bawat tamang lane ay +10 puntos.',
        ),
      ],
      example: l10n(
        context,
        'Example: “12 m/s” is speed. “12 m/s east” is velocity. “Speeds up from 3 to 9 m/s” is acceleration.',
        'Halimbawa: “12 m/s” ay speed. “12 m/s pakanluran” ay velocity. “Bumibilis mula 3 hanggang 9 m/s” ay acceleration.',
      ),
    );
  }

  String _laneLabel(int lane, bool tagalog) => switch (lane) {
        0 => l10n(context, 'SPEED', 'BILIS'),
        1 => l10n(context, 'VELOCITY', 'BELOSIDAD'),
        _ => l10n(context, 'ACCELERATION', 'AKSELERASYON'),
      };

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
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
          child: LayoutBuilder(
            builder: (context, box) {
              final sceneHeight =
                  (box.maxHeight * .32).clamp(200.0, 300.0).toDouble();
              return Column(
                children: [
                  _header(tagalog),
                  SizedBox(
                    height: sceneHeight,
                    child: _scene(),
                  ),
                  Expanded(child: _panel(tagalog)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- header

  Widget _header(bool tagalog) {
    final time = _finished
        ? '--'
        : _playing
            ? _seconds[_index]
            : 30;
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
                    const Icon(Icons.flag_rounded, color: C.amber, size: 13),
                    const SizedBox(width: 4),
                    Text(
                      widget.onNextLevel == null
                          ? l10n(context, 'CHALLENGE', 'HAMON')
                          : l10n(context, 'LEVEL 1', 'ANTAS 1'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: l10n(context, 'CHOOSE THE ', 'PILIIN ANG '),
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
                          text: l10n(context, 'LANE', 'LANE'),
                          style: const TextStyle(
                            color: C.amber,
                            fontSize: 25,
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
                    'Speed, Velocity, or Acceleration?',
                    'Bilis, Belosidad, o Akselerasyon?',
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
                l10n(context, 'YOUR PROGRESS', 'PROGRESO'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .62),
                  fontSize: 6.2,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .6,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                width: 86,
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(20),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: .18)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star_rounded, color: C.amber, size: 14),
                    const SizedBox(width: 3),
                    Text(
                      '$_score/${_laneQuestions.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 86,
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF061B45),
                  borderRadius: BorderRadius.circular(11),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: .16)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.timer_outlined,
                            color: Colors.white.withValues(alpha: .7), size: 9),
                        const SizedBox(width: 3),
                        Text(
                          l10n(context, 'TIME', 'ORAS'),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .72),
                            fontSize: 6.6,
                            fontWeight: FontWeight.w900,
                            letterSpacing: .8,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$time',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            height: 1,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (!_finished) ...[
                          const SizedBox(width: 2),
                          Text(
                            l10n(context, 'SEC', 'SEG'),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: .72),
                              fontSize: 6.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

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

  // ----------------------------------------------------------------- scene

  Widget _scene() {
    final animate = AppScope.of(context).animation;
    return AnimatedBuilder(
      animation: _drive,
      builder: (context, _) {
        final phase = _drive.value;
        return LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth;
            final height = box.maxHeight;
            const carWidth = 64.0;
            const carBottom = 46.0;
            final carHeight = carWidth * .84;
            // The lanes narrow toward the horizon. Place the car at the
            // centre of its lane at the car's own height, not at the bottom
            // edge of the screen, so it stays inside the lane markings.
            final roadTop = height * .365;
            final carCenterY = height - carBottom - carHeight / 2;
            final laneT = ((carCenterY - roadTop) / (height - roadTop))
                .clamp(0.0, 1.0)
                .toDouble();
            final topCenter = width / 2 + (_carLane - 1) * width * .064;
            final bottomCenter = (_carLane + .5) * width / 3;
            final laneCenter = topCenter + (bottomCenter - topCenter) * laneT;
            return Stack(
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(painter: _LaneScenePainter(phase)),
                  ),
                ),
                AnimatedPositioned(
                  duration: animate
                      ? const Duration(milliseconds: 480)
                      : Duration.zero,
                  curve: Curves.easeOutCubic,
                  left: laneCenter - carWidth / 2,
                  bottom: carBottom,
                  width: carWidth,
                  height: carHeight,
                  child: const _RearCar(),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ----------------------------------------------------------------- panel

  Widget _panel(bool tagalog) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 14,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: _finished
            ? _finishedBody(tagalog)
            : _playing
                ? _playBody(tagalog)
                : _introBody(tagalog),
      ),
    );
  }

  Widget _playBody(bool tagalog) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 14),
      children: [
        _panelHeader(tagalog),
        const SizedBox(height: 8),
        _questionCard(tagalog),
        const SizedBox(height: 8),
        _laneButtons(tagalog),
        const SizedBox(height: 8),
        if (!_answered) ...[
          _tapHint(tagalog),
          const SizedBox(height: 8),
          _rememberCard(tagalog),
        ] else ...[
          _feedbackBar(tagalog),
          const SizedBox(height: 7),
          _explanationCard(tagalog),
          const SizedBox(height: 7),
          _rememberCard(tagalog),
          const SizedBox(height: 9),
          _nextButton(tagalog),
        ],
      ],
    );
  }

  Widget _panelHeader(bool tagalog) {
    return Row(
      children: [
        _backChip(),
        const SizedBox(width: 8),
        const Icon(Icons.sports_score_rounded, color: C.purple, size: 18),
        const SizedBox(width: 5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n(context, 'CHALLENGE', 'HAMON'),
                style: const TextStyle(
                  color: C.navy,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .4,
                  height: 1.1,
                ),
              ),
              Text(
                l10n(
                  context,
                  'Question ${_index + 1} of ${_laneQuestions.length}',
                  'Tanong ${_index + 1} sa ${_laneQuestions.length}',
                ),
                style: TextStyle(
                  color: C.navy.withValues(alpha: .7),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: C.green.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: C.green.withValues(alpha: .22)),
          ),
          child: Text(
            l10n(context, '+10 PTS', '+10 PUNTOS'),
            style: const TextStyle(
              color: Color(0xFF1B7A4B),
              fontSize: 8.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  Widget _backChip() {
    final enabled = _index > 0;
    return Material(
      color: enabled ? C.blue.withValues(alpha: .12) : const Color(0xFFE9EEF5),
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: enabled ? _back : null,
        borderRadius: BorderRadius.circular(9),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.arrow_back_rounded,
                color: enabled ? C.blue : C.navy.withValues(alpha: .28),
                size: 13,
              ),
              const SizedBox(width: 2),
              Text(
                l10n(context, 'BACK', 'BALIK'),
                style: TextStyle(
                  color: enabled ? C.blue : C.navy.withValues(alpha: .28),
                  fontSize: 8.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _questionCard(bool tagalog) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEDF8FF), Color(0xFFD7ECFF)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFB9DCF7), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140B1F4B),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: C.amber,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lightbulb_rounded, color: C.navy, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tagalog ? _question.promptTl : _question.promptEn,
                  style: const TextStyle(
                    color: C.navy,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n(
                    context,
                    'Which lane describes this?',
                    'Aling lane ang tumutukoy dito?',
                  ),
                  style: TextStyle(
                    color: C.blue.withValues(alpha: .9),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _laneButtons(bool tagalog) {
    return Row(
      children: [
        for (var lane = 0; lane < 3; lane++) ...[
          if (lane > 0) const SizedBox(width: 7),
          Expanded(child: _laneButton(lane, tagalog)),
        ],
      ],
    );
  }

  Widget _laneButton(int lane, bool tagalog) {
    final answered = _answered;
    final isCorrectLane = lane == _question.lane;
    final isPick = _pick == lane;
    final dimmed = answered && !isCorrectLane && !isPick;
    final fill = answered && isCorrectLane
        ? C.answerGreen
        : answered && isPick
            ? C.answerRed
            : _laneColors[lane];
    final border = answered && isCorrectLane
        ? Colors.white
        : answered && isPick
            ? Colors.white
            : Colors.white.withValues(alpha: .85);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: dimmed ? .45 : 1,
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(14),
        elevation: 3,
        shadowColor: fill.withValues(alpha: .45),
        child: InkWell(
          onTap: answered ? null : () => _pickLane(lane),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 84,
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border, width: 2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    answered && isCorrectLane
                        ? Icons.check_rounded
                        : answered && isPick
                            ? Icons.close_rounded
                            : _laneIcons[lane],
                    color: Colors.white,
                    size: 19,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _laneLabel(lane, tagalog),
                    maxLines: 1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tapHint(bool tagalog) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F7FF),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          const Icon(Icons.touch_app_rounded, color: C.blue, size: 16),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              l10n(
                context,
                'Tap the lane that matches the sentence.',
                'I-tap ang lane na tumutugma sa pangungusap.',
              ),
              style: TextStyle(
                color: C.navy.withValues(alpha: .72),
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _feedbackBar(bool tagalog) {
    final correct = _correct;
    final timeout = _pick == -1;
    final color = correct ? C.answerGreen : C.answerRed;
    final title = correct
        ? l10n(context, 'CORRECT!', 'TAMA!')
        : timeout
            ? l10n(context, "TIME'S UP!", 'UBOS NA ANG ORAS!')
            : l10n(context, 'WRONG!', 'MALI!');
    final correctLane = _laneLabel(_question.lane, tagalog);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: .3),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            correct
                ? Icons.check_circle_rounded
                : timeout
                    ? Icons.timer_rounded
                    : Icons.cancel_rounded,
            color: Colors.white,
            size: 21,
          ),
          const SizedBox(width: 6),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Spacer(),
          if (correct)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .22),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: .4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.star_rounded, color: C.amber, size: 12),
                  const SizedBox(width: 2),
                  Text(
                    l10n(context, '+10 POINTS', '+10 PUNTOS'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            )
          else
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  l10n(context, 'LANE: $correctLane', 'LANE: $correctLane'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _explanationCard(bool tagalog) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 8, 10, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF6FF),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFC8E4F8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.format_quote_rounded, color: C.blue, size: 16),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              tagalog ? _question.whyTl : _question.whyEn,
              style: const TextStyle(
                color: C.navy,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rememberCard(bool tagalog) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0B2A5B),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.push_pin_rounded, color: C.amber, size: 14),
              const SizedBox(width: 6),
              Text(
                l10n(context, 'REMEMBER', 'TANDAAN'),
                style: const TextStyle(
                  color: C.amber,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _rememberItem(
                  color: const Color(0xFF67B7FF),
                  icon: Icons.speed_rounded,
                  title: l10n(context, 'SPEED', 'BILIS'),
                  body: l10n(context, 'how fast only', 'bilis lang'),
                ),
              ),
              _rememberDivider(),
              Expanded(
                child: _rememberItem(
                  color: const Color(0xFF8DECAA),
                  icon: Icons.explore_rounded,
                  title: l10n(context, 'VELOCITY', 'BELOSIDAD'),
                  body: l10n(context, 'speed + direction', 'bilis + direksyon'),
                ),
              ),
              _rememberDivider(),
              Expanded(
                child: _rememberItem(
                  color: const Color(0xFFC3A6FF),
                  icon: Icons.trending_up_rounded,
                  title: l10n(context, 'ACCELERATION', 'AKSELERASYON'),
                  body: l10n(context, 'speed or direction changes',
                      'pagbabago ng bilis o direksyon'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _rememberItem({
    required Color color,
    required IconData icon,
    required String title,
    required String body,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 3),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10.2,
            fontWeight: FontWeight.w900,
            letterSpacing: .2,
          ),
        ),
        Text(
          body,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: .72),
            fontSize: 9,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _rememberDivider() => Container(
        width: 1,
        height: 42,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        color: Colors.white.withValues(alpha: .14),
      );

  Widget _nextButton(bool tagalog) {
    return SizedBox(
      width: double.infinity,
      height: 45,
      child: FilledButton(
        onPressed: _next,
        style: FilledButton.styleFrom(
          backgroundColor: C.amber,
          foregroundColor: C.navy,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _last
                  ? l10n(context, 'FINISH CHALLENGE', 'TAPUSIN ANG HAMON')
                  : l10n(context, 'NEXT QUESTION', 'SUSUNOD NA TANONG'),
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                letterSpacing: .2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------------- intro

  Widget _introBody(bool tagalog) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      children: [
        Row(
          children: [
            for (var lane = 0; lane < 3; lane++) ...[
              if (lane > 0) const SizedBox(width: 6),
              Expanded(
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: _laneColors[lane],
                    borderRadius: BorderRadius.circular(11),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: .7)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(_laneIcons[lane], color: Colors.white, size: 16),
                      const SizedBox(width: 3),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _laneLabel(lane, tagalog),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE9F7FF), Color(0xFFD3ECFF)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFB9DCF7)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n(context, 'READY TO RACE?', 'HANDA NA BANG SUMALANG?'),
                style: const TextStyle(
                  color: C.navy,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  letterSpacing: -.3,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                l10n(
                  context,
                  'Read each sentence, then tap the lane that describes it. Your car drives into the lane you choose!',
                  'Basahin ang bawat pangungusap, pagkatapos i-tap ang lane na tumutukoy dito. Dudiretso ang kotse sa lane na pipiliin mo!',
                ),
                style: TextStyle(
                  color: C.navy.withValues(alpha: .72),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  _statChip('8', l10n(context, 'QUESTIONS', 'TANONG')),
                  const SizedBox(width: 6),
                  _statChip('30', l10n(context, 'SECONDS', 'SEGUNDO')),
                  const SizedBox(width: 6),
                  _statChip('+10', l10n(context, 'POINTS', 'PUNTOS')),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: FilledButton(
            onPressed: _start,
            style: FilledButton.styleFrom(
              backgroundColor: C.amber,
              foregroundColor: C.navy,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.flag_rounded, size: 19),
                const SizedBox(width: 6),
                Text(
                  l10n(context, 'START CHALLENGE', 'SIMULAN ANG HAMON'),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .2,
                  ),
                ),
              ],
            ),
          ),
        ),
        Center(
          child: TextButton.icon(
            onPressed: _howToPlay,
            icon: const Icon(Icons.help_outline_rounded, size: 16),
            label: Text(
              l10n(context, 'How to Play', 'Paano Laruin'),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            style: TextButton.styleFrom(
              foregroundColor: C.blue,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              minimumSize: const Size(0, 34),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ),
        const SizedBox(height: 4),
        _rememberCard(tagalog),
      ],
    );
  }

  Widget _statChip(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .72),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: const Color(0xFFC8E4F8)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: C.navy,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: C.navy.withValues(alpha: .58),
                fontSize: 6.8,
                fontWeight: FontWeight.w800,
                letterSpacing: .3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------- finished

  Widget _finishedBody(bool tagalog) {
    final perfect = _score == _laneQuestions.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFEAF7FF), Color(0xFFD2EBFF)],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFB9DCF7)),
          ),
          child: Column(
            children: [
              const Text('🏁', style: TextStyle(fontSize: 42)),
              const SizedBox(height: 4),
              Text(
                perfect
                    ? l10n(context, 'PERFECT LANES!', 'PERPEKTONG LANE!')
                    : widget.onNextLevel == null
                        ? l10n(context, 'CHALLENGE COMPLETE', 'TAPOS ANG HAMON')
                        : l10n(
                            context, 'LEVEL 1 COMPLETE!', 'TAPOS ANG ANTAS 1!'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: C.navy,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                l10n(
                  context,
                  '$_score of ${_laneQuestions.length} correct · ${_score * 10} points',
                  '$_score sa ${_laneQuestions.length} ang tama · ${_score * 10} puntos',
                ),
                style: TextStyle(
                  color: C.navy.withValues(alpha: .68),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _laneQuestions.length; i++)
                    Icon(
                      i < _score ? Icons.star_rounded : Icons.star_border,
                      color:
                          i < _score ? C.amber : C.navy.withValues(alpha: .22),
                      size: 19,
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _rememberCard(tagalog),
        const SizedBox(height: 12),
        SizedBox(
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
          height: 46,
          child: OutlinedButton(
            onPressed: widget.onNextLevel ??
                () => go(
                      context,
                      const IndividualChallengeScreen(
                        sessionId: 2,
                        stageTitle: 'Quiz',
                      ),
                    ),
            style: OutlinedButton.styleFrom(
              foregroundColor: C.blue,
              side: const BorderSide(color: C.blue, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              widget.onNextLevel == null
                  ? l10n(context, 'NEXT: SESSION QUIZ', 'SUSUNOD: PAGSUSULIT')
                  : l10n(context, 'NEXT: LEVEL 2', 'SUSUNOD: ANTAS 2'),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------- painter

/// Rear view of the red car used on the road. Keeping the car in the scene
/// painter makes it easy to slide it into the lane the student tapped.
class _RearCar extends StatelessWidget {
  const _RearCar();

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(painter: _RearCarPainter());
}

class _RearCarPainter extends CustomPainter {
  const _RearCarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * .5, h * .94),
        width: w * .88,
        height: h * .14,
      ),
      Paint()..color = Colors.black.withValues(alpha: .28),
    );

    final tire = Paint()..color = const Color(0xFF1C2733);
    final tireRadius = Radius.circular(w * .05);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .06, h * .58, w * .15, h * .30),
        tireRadius,
      ),
      tire,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .79, h * .58, w * .15, h * .30),
        tireRadius,
      ),
      tire,
    );

    final bodyRect = Rect.fromLTWH(w * .08, h * .05, w * .84, h * .88);
    final body = Path()
      ..moveTo(w * .10, h * .86)
      ..lineTo(w * .10, h * .42)
      ..quadraticBezierTo(w * .10, h * .32, w * .20, h * .29)
      ..lineTo(w * .25, h * .13)
      ..quadraticBezierTo(w * .27, h * .06, w * .34, h * .06)
      ..lineTo(w * .66, h * .06)
      ..quadraticBezierTo(w * .73, h * .06, w * .75, h * .13)
      ..lineTo(w * .80, h * .29)
      ..quadraticBezierTo(w * .90, h * .32, w * .90, h * .42)
      ..lineTo(w * .90, h * .86)
      ..quadraticBezierTo(w * .90, h * .93, w * .82, h * .93)
      ..lineTo(w * .18, h * .93)
      ..quadraticBezierTo(w * .10, h * .93, w * .10, h * .86)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF7A70), Color(0xFFE13A47), Color(0xFF9B1B2B)],
        ).createShader(bodyRect),
    );
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFF7A1220),
    );

    final window = Path()
      ..moveTo(w * .29, h * .30)
      ..lineTo(w * .33, h * .16)
      ..quadraticBezierTo(w * .34, h * .12, w * .38, h * .12)
      ..lineTo(w * .62, h * .12)
      ..quadraticBezierTo(w * .66, h * .12, w * .67, h * .16)
      ..lineTo(w * .71, h * .30)
      ..close();
    canvas.drawPath(window, Paint()..color = const Color(0xFFB9E8FA));
    canvas.drawLine(
      Offset(w * .5, h * .14),
      Offset(w * .5, h * .30),
      Paint()
        ..color = const Color(0xFF7194AA)
        ..strokeWidth = 1,
    );

    canvas.drawLine(
      Offset(w * .18, h * .49),
      Offset(w * .82, h * .49),
      Paint()
        ..color = Colors.black.withValues(alpha: .12)
        ..strokeWidth = 1,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .42, h * .54, w * .16, h * .035),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFB81E30),
    );

    final tail = Paint()..color = const Color(0xFFFFE08A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .13, h * .59, w * .17, h * .09),
        const Radius.circular(2),
      ),
      tail,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .70, h * .59, w * .17, h * .09),
        const Radius.circular(2),
      ),
      tail,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .42, h * .63, w * .16, h * .12),
        const Radius.circular(2),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .445, h * .665, w * .09, h * .055),
        const Radius.circular(1),
      ),
      Paint()..color = const Color(0xFF6B7C8F),
    );
    canvas.drawLine(
      Offset(w * .12, h * .86),
      Offset(w * .88, h * .86),
      Paint()
        ..color = const Color(0xFF7D1524)
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _RearCarPainter oldDelegate) => false;
}

class _LaneScenePainter extends CustomPainter {
  final double phase;
  const _LaneScenePainter(this.phase);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final all = Offset.zero & size;

    // Bright cartoon sky.
    canvas.drawRect(
      all,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4DB5F0), Color(0xFFC9EEFF)],
        ).createShader(all),
    );

    // Sun and clouds.
    canvas.drawCircle(
      Offset(w * .83, h * .15),
      h * .075,
      Paint()..color = Colors.white.withValues(alpha: .55),
    );
    _cloud(canvas, Offset(w * .16, h * .12), w * .10);
    _cloud(canvas, Offset(w * .55, h * .07), w * .075);
    _cloud(canvas, Offset(w * .93, h * .23), w * .055);

    // Skyline behind the road.
    final horizon = h * .30;
    _city(canvas, w, horizon);

    // Grass park and sidewalk strips.
    canvas.drawRect(
      Rect.fromLTWH(0, horizon, w, h * .055),
      Paint()..color = const Color(0xFF73C96B),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, horizon + h * .034, w, h * .03),
      Paint()..color = const Color(0xFFDDE5EE),
    );

    final topY = horizon + h * .065;
    final vanX = w * .5;
    const topLaneWidth = .064;
    final topTotal = w * topLaneWidth * 3;

    // Road base.
    final road = Path()
      ..moveTo(vanX - topTotal / 2, topY)
      ..lineTo(w * 1.02, h)
      ..lineTo(-w * .02, h)
      ..close();
    canvas.drawPath(road, Paint()..color = const Color(0xFF454E60));

    // Three coloured lanes.
    for (var lane = 0; lane < 3; lane++) {
      final topLeft = vanX + (lane - 1.5) * w * topLaneWidth;
      final topRight = vanX + (lane - .5) * w * topLaneWidth;
      final bottomLeft = w * lane / 3;
      final bottomRight = w * (lane + 1) / 3;
      final path = Path()
        ..moveTo(topLeft, topY)
        ..lineTo(topRight, topY)
        ..lineTo(bottomRight, h)
        ..lineTo(bottomLeft, h)
        ..close();
      final bounds =
          Rect.fromLTRB(math.min(topLeft, bottomLeft), topY, bottomRight, h);
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _laneColors[lane].withValues(alpha: .86),
              _laneColors[lane],
            ],
          ).createShader(bounds),
      );
      _arrow(canvas, topLeft, topRight, bottomLeft, bottomRight, topY, h);
    }

    // White side lines.
    final side = Paint()
      ..color = Colors.white.withValues(alpha: .9)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(vanX - topTotal / 2, topY),
      Offset(-2, h),
      side,
    );
    canvas.drawLine(
      Offset(vanX + topTotal / 2, topY),
      Offset(w + 2, h),
      side,
    );

    // Dashed lane dividers animate towards the viewer.
    final dash = Paint()
      ..color = Colors.white.withValues(alpha: .92)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    for (final lane in [1, 2]) {
      final top = Offset(vanX + (lane - 1.5) * w * topLaneWidth, topY);
      final bottom = Offset(w * lane / 3, h);
      _dashes(canvas, top, bottom, dash);
    }

    // Soft shadow where the road meets the grass.
    canvas.drawRect(
      Rect.fromLTWH(0, topY - 2, w, 3),
      Paint()..color = Colors.black.withValues(alpha: .12),
    );
  }

  void _arrow(
    Canvas canvas,
    double topLeft,
    double topRight,
    double bottomLeft,
    double bottomRight,
    double topY,
    double h,
  ) {
    const t = .57;
    final left = topLeft + (bottomLeft - topLeft) * t;
    final right = topRight + (bottomRight - topRight) * t;
    final cx = (left + right) / 2;
    final cy = topY + (h - topY) * t;
    final half = ((right - left) * .075).clamp(4.0, 9.0).toDouble();
    final tip = half * 1.8;
    final shaft = half * .9;
    final path = Path()
      ..moveTo(cx, cy - tip)
      ..lineTo(cx + half, cy - tip + half)
      ..lineTo(cx + shaft, cy - tip + half)
      ..lineTo(cx + shaft, cy + tip)
      ..lineTo(cx - shaft, cy + tip)
      ..lineTo(cx - shaft, cy - tip + half)
      ..lineTo(cx - half, cy - tip + half)
      ..close();
    canvas.drawPath(
      path,
      Paint()..color = Colors.white.withValues(alpha: .72),
    );
  }

  void _dashes(Canvas canvas, Offset top, Offset bottom, Paint paint) {
    const segments = 9;
    for (var i = 0; i < segments; i++) {
      final start = ((i + phase) % segments) / segments;
      final end = math.min(start + .055, 1.0);
      if (end <= start) continue;
      canvas.drawLine(
        Offset.lerp(top, bottom, start)!,
        Offset.lerp(top, bottom, end)!,
        paint,
      );
    }
  }

  void _cloud(Canvas canvas, Offset center, double radius) {
    final paint = Paint()..color = Colors.white.withValues(alpha: .8);
    canvas.drawCircle(center, radius * .55, paint);
    canvas.drawCircle(
        center + Offset(radius * .55, radius * .08), radius * .42, paint);
    canvas.drawCircle(
        center - Offset(radius * .5, radius * .06), radius * .37, paint);
    canvas.drawOval(
      Rect.fromCenter(
          center: center + Offset(0, radius * .25),
          width: radius * 1.9,
          height: radius * .6),
      paint,
    );
  }

  void _city(Canvas canvas, double w, double horizon) {
    final rnd = math.Random(7);
    var x = -8.0;
    while (x < w + 8) {
      final bw = 15 + rnd.nextDouble() * 30;
      final bh = horizon * (.30 + rnd.nextDouble() * .48);
      final r = Rect.fromLTWH(x, horizon - bh, bw, bh);
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(2)),
        Paint()..color = const Color(0xFF7CB7DA).withValues(alpha: .88),
      );
      final window = Paint()..color = Colors.white.withValues(alpha: .5);
      for (var wy = r.top + 4; wy < r.bottom - 3; wy += 7) {
        for (var wx = r.left + 3; wx < r.right - 3; wx += 7) {
          if (rnd.nextDouble() > .45) {
            canvas.drawRect(Rect.fromLTWH(wx, wy, 2.2, 3.2), window);
          }
        }
      }
      x += bw + 3 + rnd.nextDouble() * 5;
    }
  }

  @override
  bool shouldRepaint(_LaneScenePainter oldDelegate) =>
      oldDelegate.phase != phase;
}
