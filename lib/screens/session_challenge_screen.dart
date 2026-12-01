import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../data/content.dart';
import '../services/online_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/session_page_navigation.dart';
import 'individual_challenge_screen.dart';
import 'direction_dash_challenge_screen.dart';
import 'formula_master_challenge_screen.dart';
import 'graph_builder_challenge_screen.dart';
import 'net_force_challenge_screen.dart';
import 'result_screen.dart';
import 'teacher_challenge_play_screen.dart';

/// Session 1 uses the three-level Acceleration Rush challenge; other sessions
/// use their question-based mission sequence.
class SessionChallengeScreen extends StatefulWidget {
  final int sessionId;
  const SessionChallengeScreen({super.key, required this.sessionId});

  @override
  State<SessionChallengeScreen> createState() =>
      _SessionChallengeDispatchState();
}

class _SessionChallengeDispatchState extends State<SessionChallengeScreen> {
  Widget? _replacement;

  @override
  void initState() {
    super.initState();
    _checkTeacherChallenges();
  }

  /// Teacher-made challenges replace the built-in missions for this session.
  void _checkTeacherChallenges() async {
    final s = OnlineService.I.student;
    if (s == null) return;
    final list =
        await OnlineService.I.challengesForCode(s.classCode, widget.sessionId);
    if (!mounted || list.isEmpty) return;
    setState(() {
      _replacement = TeacherChallengePlayScreen(sessionId: widget.sessionId);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_replacement != null) return _replacement!;
    return _builtIn();
  }

  Widget _builtIn() => widget.sessionId == 1
      ? const AccelerationRushScreen()
      : widget.sessionId == 2
          ? const SessionTwoQuizScreen()
          : widget.sessionId == 3
              ? const NetForceChallengeScreen()
              : widget.sessionId == 4
                  ? const FormulaMasterChallengeScreen()
                  : widget.sessionId == 5
                      ? const DirectionDashChallengeScreen()
                      : widget.sessionId == 6
                          ? const SessionSixGraphBuilderScreen()
                          : widget.sessionId == 7
                              ? const TrafficMissionChallengeScreen()
                              : _SessionQuizChallengeScreen(
                                  sessionId: widget.sessionId);
}

class _AccelerationMission {
  final String title;
  final String prompt;
  final List<String> choices;
  final int answer;
  final String explanation;

  const _AccelerationMission({
    required this.title,
    required this.prompt,
    required this.choices,
    required this.answer,
    required this.explanation,
  });
}

const _sessionEightMissions = <_AccelerationMission>[
  _AccelerationMission(
    title: 'Acceleration Race',
    prompt:
        'A car changes from 5 m/s to 20 m/s in 5 seconds. What is its acceleration?',
    choices: ['3 m/s²', '4 m/s²', '5 m/s²', '6 m/s²'],
    answer: 0,
    explanation: 'a = (20 − 5) ÷ 5 = 3 m/s².',
  ),
  _AccelerationMission(
    title: 'Target Acceleration',
    prompt:
        'A car starts at 10 m/s and accelerates at 5 m/s² for 5 seconds. What is its final velocity?',
    choices: ['20 m/s', '25 m/s', '30 m/s', '35 m/s'],
    answer: 3,
    explanation: 'vf = vi + at = 10 + (5 × 5) = 35 m/s.',
  ),
  _AccelerationMission(
    title: 'Graph Builder',
    prompt:
        'Which velocity–time graph shows a car speeding up in the positive direction?',
    choices: [
      'An upward-sloping line',
      'A horizontal line',
      'A downward-sloping line'
    ],
    answer: 0,
    explanation:
        'An upward slope means velocity increases, so acceleration is positive.',
  ),
  _AccelerationMission(
    title: 'Traffic Challenge',
    prompt: 'The traffic light turns red. What should the driver do?',
    choices: ['Accelerate', 'Maintain speed', 'Brake and stop'],
    answer: 2,
    explanation: 'Brake and stop safely at a red light.',
  ),
  _AccelerationMission(
    title: 'Acceleration Quiz Battle',
    prompt: 'When does acceleration happen?',
    choices: [
      'When speed changes',
      'When direction changes',
      'When speed or direction changes',
      'Only when an object moves backward',
    ],
    answer: 2,
    explanation:
        'Acceleration happens whenever velocity changes, including a change in speed or direction.',
  ),
];

class SessionEightChallengeScreen extends StatefulWidget {
  const SessionEightChallengeScreen({super.key});

  @override
  State<SessionEightChallengeScreen> createState() =>
      _SessionEightChallengeScreenState();
}

class _SessionEightChallengeScreenState
    extends State<SessionEightChallengeScreen>
    with SingleTickerProviderStateMixin {
  final List<int?> _selections =
      List<int?>.filled(_sessionEightMissions.length, null);
  bool _started = false;
  int _current = 0;
  AnimationController? _visualAnimation;

  AnimationController get _animation =>
      _visualAnimation ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2200),
      )..repeat();

  @override
  void dispose() {
    _visualAnimation?.dispose();
    super.dispose();
  }

  int get _completed => List.generate(_selections.length, (index) => index)
      .where(
          (index) => _selections[index] == _sessionEightMissions[index].answer)
      .length;

  @override
  Widget build(BuildContext context) {
    final allComplete = _completed == _sessionEightMissions.length;
    return Scaffold(
      backgroundColor: _started ? null : const Color(0xFF063F9B),
      appBar: AppBar(
        actions: const [SessionHomeButton()],
        title: Text(l10n(context, 'Session 8 · Challenge', 'Sesyon 8 · Hamon')),
      ),
      bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
        SessionContinueBar(
          label: l10n(context, 'NEXT: QUIZ', 'SUSUNOD: PAGSUSULIT'),
          enabled: allComplete,
          onTap: () => go(
            context,
            IndividualChallengeScreen(sessionId: 8, stageTitle: 'Quiz'),
          ),
        ),
        const SessionPageNavigationBar(
          sessionId: 8,
          currentPage: SessionPage.challenge,
        ),
      ]),
      body: !_started
          ? Container(
              color: const Color(0xFF063F9B), child: _introBody(context))
          : _missionBody(context, allComplete),
    );
  }

  Widget _introBody(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 4),
        ChallengeIntroCard(
          title: l10n(context, 'CHALLENGE: ACCELLAB MISSION',
              'HAMON: MISYON NG ACCELLAB'),
          description: l10n(
              context,
              'One mission shows at a time — Mission 1 first, then Mission 2, and so on. Answer correctly to move to the next one. Your progress saves as you go.',
              'Isang misyon ang lumilitaw nang sabay-sabay — Misyon 1 muna, pagkatapos Misyon 2, at iba pa. Sagutin nang tama upang makapagpatuloy. Mananatili ang iyong progreso.'),
          startLabel: l10n(context, 'START CHALLENGE!', 'SIMULAN ANG HAMON!'),
          onStart: () => setState(() => _started = true),
          stats: [
            l10n(context, '${_sessionEightMissions.length} MISSIONS',
                '${_sessionEightMissions.length} NA MISYON'),
            l10n(context, 'MULTIPLE CHOICE', 'PILING SAGOT'),
            l10n(context, '+10 PTS', '+10 PUNTOS'),
          ],
        ),
      ],
    );
  }

  Widget _banner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xff0755ce),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        const Icon(Icons.emoji_events_rounded, color: C.yellow, size: 30),
        const SizedBox(width: 9),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              l10n(context, 'CHALLENGE: ACCELLAB MISSION',
                  'HAMON: MISYON NG ACCELLAB'),
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 15),
            ),
            const SizedBox(height: 3),
            Text(
              l10n(
                  context,
                  'Complete all 5 missions. Choose the correct answer.',
                  'Tapusin ang 5 misyon. Piliin ang tamang sagot.'),
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _missionBody(BuildContext context, bool allComplete) {
    final mission = _sessionEightMissions[_current];
    final answeredCorrect = _selections[_current] == mission.answer;
    final isLast = _current == _sessionEightMissions.length - 1;
    return LayoutBuilder(builder: (context, constraints) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 22),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _banner(context),
                const SizedBox(height: 9),
                AppCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  color: C.blue.withValues(alpha: .08),
                  child: Row(children: [
                    const Icon(Icons.flag_rounded, color: C.orange),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                          l10n(
                              context,
                              'MISSION ${_current + 1} OF ${_sessionEightMissions.length}',
                              'MISYON ${_current + 1} SA ${_sessionEightMissions.length}'),
                          style: const TextStyle(
                              color: C.blue, fontWeight: FontWeight.w900)),
                    ),
                    Text('$_completed / ${_sessionEightMissions.length}',
                        style: const TextStyle(
                            color: C.blue, fontWeight: FontWeight.w900)),
                  ]),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: _completed / _sessionEightMissions.length,
                    minHeight: 6,
                    backgroundColor: Colors.black.withValues(alpha: .12),
                    valueColor: const AlwaysStoppedAnimation<Color>(C.green),
                  ),
                ),
                const Spacer(flex: 2),
                _buildMission(context, _current),
                const Spacer(flex: 3),
                if (allComplete) ...[
                  const SizedBox(height: 8),
                  AppCard(
                    color: C.green.withValues(alpha: .12),
                    child: Row(children: [
                      const Icon(Icons.emoji_events_rounded,
                          color: C.orange, size: 30),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          l10n(
                              context,
                              'Mission complete! You are an AccelLab acceleration master!',
                              'Tapos na ang misyon! Dalubhasa ka na sa akselerasyon!'),
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ]),
                  ),
                ],
                const SizedBox(height: 12),
                Row(children: [
                  if (_current > 0) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() => _current--),
                        icon: const Icon(Icons.arrow_back_rounded, size: 19),
                        label: Text(l10n(context, 'BACK', 'BALIK')),
                      ),
                    ),
                    if (answeredCorrect) const SizedBox(width: 8),
                  ],
                  if (answeredCorrect && !isLast)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => setState(() => _current++),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                        label: Text(
                            l10n(context, 'NEXT MISSION', 'SUSUNOD NA MISYON'),
                            style:
                                const TextStyle(fontWeight: FontWeight.w900)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: C.blue,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(46),
                        ),
                      ),
                    ),
                ]),
                if (!answeredCorrect && !allComplete) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n(context, 'Choose the correct answer to continue.',
                        'Piliin ang tamang sagot upang magpatuloy.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: subText(context), fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildMission(BuildContext context, int index) {
    final mission = _sessionEightMissions[index];
    final selected = _selections[index];
    final isCorrect = selected == mission.answer;
    final colors = [C.red, C.blue, C.green, C.purple, C.orange];
    final color = colors[index];

    return AppCard(
      padding: const EdgeInsets.all(14),
      color: color.withValues(alpha: .07),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: color,
            child: Text('${index + 1}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(mission.title,
                style: TextStyle(
                    color: color, fontSize: 14.5, fontWeight: FontWeight.w900)),
          ),
          if (isCorrect)
            const Icon(Icons.check_circle_rounded, color: C.green, size: 22),
        ]),
        const SizedBox(height: 9),
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Expanded(
            child: Text(mission.prompt,
                style: const TextStyle(
                    fontSize: 14.5, height: 1.3, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 9),
          _buildMissionVisual(index),
        ]),
        const SizedBox(height: 12),
        for (var choice = 0; choice < mission.choices.length; choice++) ...[
          _choiceTile(context, index, choice),
          if (choice != mission.choices.length - 1) const SizedBox(height: 8),
        ],
        if (selected != null) ...[
          const SizedBox(height: 10),
          Text(
            isCorrect
                ? mission.explanation
                : l10n(context, 'Try again. Review the choices.',
                    'Subukan muli. Suriin ang mga pagpipilian.'),
            style: TextStyle(
                color: isCorrect ? const Color(0xFF16834F) : C.red,
                fontSize: 13,
                fontWeight: FontWeight.w700),
          ),
        ],
      ]),
    );
  }

  Widget _choiceTile(BuildContext context, int index, int choice) {
    final mission = _sessionEightMissions[index];
    final selected = _selections[index];
    final answered = selected != null;
    final isAnswer = choice == mission.answer;
    final isPick = selected == choice;
    final background = !answered
        ? Colors.white
        : isAnswer
            ? const Color(0xFFD9F5E1)
            : isPick
                ? const Color(0xFFFFD8D8)
                : Colors.white.withValues(alpha: .55);
    final border = !answered
        ? C.blue.withValues(alpha: .25)
        : isAnswer
            ? C.green
            : isPick
                ? C.red
                : C.blue.withValues(alpha: .12);
    final badge = [C.red, C.blue, C.green, C.purple][choice % 4];
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () {
          AppScope.of(context).click();
          setState(() => _selections[index] = choice);
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Row(children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: badge,
              child: Text(String.fromCharCode(65 + choice),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(mission.choices[choice],
                  style: const TextStyle(
                      color: C.navy,
                      fontSize: 15,
                      fontWeight: FontWeight.w800)),
            ),
            if (answered && isAnswer)
              const Icon(Icons.check_circle_rounded, color: C.green, size: 21),
            if (answered && isPick && !isAnswer)
              const Icon(Icons.cancel_rounded, color: C.red, size: 21),
          ]),
        ),
      ),
    );
  }

  Widget _buildMissionVisual(int index) {
    final animation = _animation;
    return Container(
      width: 118,
      height: 70,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .85),
        borderRadius: BorderRadius.circular(9),
      ),
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final phase = animation.value * math.pi * 2;
          final illustration = switch (index) {
            0 => Transform.translate(
                offset: Offset(math.sin(phase) * 4, 0),
                child: VehicleWidget(
                    type: VehicleType.car, width: 104, color: C.red),
              ),
            1 => Transform.translate(
                offset: Offset(math.sin(phase) * 4, 0),
                child: VehicleWidget(
                    type: VehicleType.car, width: 104, color: C.blue),
              ),
            2 => SizedBox(
                width: 100,
                height: 56,
                child: CustomPaint(
                    painter: _MissionGraphPainter(progress: animation.value)),
              ),
            3 => Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                      color: const Color(0xff263746),
                      borderRadius: BorderRadius.circular(8)),
                  child:
                      const Column(mainAxisSize: MainAxisSize.min, children: [
                    _SignalLamp(color: C.red, active: true),
                    _SignalLamp(color: C.yellow),
                    _SignalLamp(color: C.green),
                  ]),
                ),
                const SizedBox(width: 5),
                Transform.rotate(
                  angle: math.sin(phase) * .14,
                  child: const Icon(Icons.turn_right_rounded,
                      color: C.orange, size: 30),
                ),
              ]),
            _ => Transform.translate(
                offset: Offset(0, math.sin(phase) * 2),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.directions_car_rounded, color: C.red, size: 26),
                  Icon(Icons.directions_bus_rounded, color: C.blue, size: 26),
                  Icon(Icons.pedal_bike_rounded, color: C.green, size: 26),
                ]),
              ),
          };
          return illustration;
        },
      ),
    );
  }
}

class _SignalLamp extends StatelessWidget {
  final Color color;
  final bool active;

  const _SignalLamp({required this.color, this.active = false});

  @override
  Widget build(BuildContext context) => Container(
        width: 9,
        height: 9,
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? color : color.withValues(alpha: .25),
          boxShadow: active
              ? [BoxShadow(color: color.withValues(alpha: .6), blurRadius: 5)]
              : null,
        ),
      );
}

class _MissionGraphPainter extends CustomPainter {
  final double progress;

  const _MissionGraphPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final axes = Paint()
      ..color = const Color(0xff334155)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final line = Paint()
      ..color = C.red
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final left = size.width * .12;
    final right = size.width * .90;
    final top = size.height * .12;
    final bottom = size.height * .82;
    canvas.drawLine(Offset(left, top), Offset(left, bottom), axes);
    canvas.drawLine(Offset(left, bottom), Offset(right, bottom), axes);
    final start = Offset(left + 5, bottom - 4);
    final end = Offset(right - 6, top + 5);
    final current = Offset.lerp(start, end, progress)!;
    canvas.drawLine(start, current, line);
    canvas.drawCircle(current, 3, Paint()..color = C.red);
  }

  @override
  bool shouldRepaint(covariant _MissionGraphPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _TrafficMission {
  final String situation;
  final String situationTl;
  final String correctAction;
  final String explanation;
  final String explanationTl;
  final IconData icon;
  const _TrafficMission({
    required this.situation,
    required this.situationTl,
    required this.correctAction,
    required this.explanation,
    required this.explanationTl,
    required this.icon,
  });
}

const _trafficMissions = <_TrafficMission>[
  _TrafficMission(
    situation: 'The traffic light turns RED. What should you do?',
    situationTl: 'NAGPULA ang ilaw-trapiko. Ano ang dapat mong gawin?',
    correctAction: 'brake',
    explanation: 'Correct! Brake and stop at the red light.',
    explanationTl: 'Tama! Magpreno at huminto sa pulang ilaw.',
    icon: Icons.traffic_rounded,
  ),
  _TrafficMission(
    situation: 'The road is clear. Increase your speed.',
    situationTl: 'Maluwag ang kalsada. Bilisan ang takbo.',
    correctAction: 'accelerate',
    explanation: 'Correct! The clear road is safe for accelerating.',
    explanationTl: 'Tama! Ligtas bumilis dahil maluwag ang kalsada.',
    icon: Icons.add_road_rounded,
  ),
  _TrafficMission(
    situation: 'Turn left at the corner. Watch for pedestrians.',
    situationTl: 'Kumaliwa sa kanto. Mag-ingat sa mga tumatawid.',
    correctAction: 'left',
    explanation:
        'Correct! Turning left changes the vehicle’s direction and velocity.',
    explanationTl:
        'Tama! Binabago ng pagliko sa kaliwa ang direksyon at velocity.',
    icon: Icons.turn_left_rounded,
  ),
  _TrafficMission(
    situation: 'A bus ahead is slowing down. What should you do?',
    situationTl: 'Bumabagal ang bus sa unahan. Ano ang dapat mong gawin?',
    correctAction: 'brake',
    explanation: 'Correct! Brake to slow down safely behind the bus.',
    explanationTl: 'Tama! Magpreno upang ligtas na bumagal sa likod ng bus.',
    icon: Icons.directions_bus_rounded,
  ),
  _TrafficMission(
    situation: 'There is an obstacle in the road. What should you do?',
    situationTl: 'May harang sa kalsada. Ano ang dapat mong gawin?',
    correctAction: 'brake',
    explanation: 'Correct! Brake to avoid the obstacle safely.',
    explanationTl: 'Tama! Magpreno upang ligtas na maiwasan ang harang.',
    icon: Icons.warning_rounded,
  ),
];

class TrafficMissionChallengeScreen extends StatefulWidget {
  const TrafficMissionChallengeScreen({super.key});

  @override
  State<TrafficMissionChallengeScreen> createState() =>
      _TrafficMissionChallengeScreenState();
}

class _TrafficMissionChallengeScreenState
    extends State<TrafficMissionChallengeScreen> {
  Timer? _timer;
  Timer? _feedbackTimer;
  int _secondsLeft = 60;
  int _lives = 3;
  int _score = 0;
  int _missionIndex = 0;
  int _correctCount = 0;
  double _speed = 20;
  double _lanePosition = 0;
  String _direction = 'east';
  String? _feedback;
  bool? _feedbackIsCorrect;
  bool _finished = false;
  bool _won = false;
  bool _intro = true;

  void _exitIntro() {
    AppScope.of(context).click();
    setState(() => _intro = false);
    _startClock();
  }

  void _startClock() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _finished) return;
      if (_secondsLeft <= 1) {
        setState(() => _secondsLeft = 0);
        _finish(false);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  _TrafficMission get _mission => _trafficMissions[_missionIndex];
  int get _level => _missionIndex < 2
      ? 1
      : _missionIndex < 4
          ? 2
          : 3;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _feedbackTimer?.cancel();
    super.dispose();
  }

  void _act(String action) {
    if (_finished || _feedback != null) return;
    AppScope.of(context).click();
    setState(() {
      switch (action) {
        case 'accelerate':
          _speed += 5;
          break;
        case 'brake':
          _speed = (_speed - 8).clamp(0, 100).toDouble();
          break;
        case 'left':
          _lanePosition = (_lanePosition - .7).clamp(-1, 1).toDouble();
          _direction = 'west';
          break;
        case 'right':
          _lanePosition = (_lanePosition + .7).clamp(-1, 1).toDouble();
          _direction = 'east';
          break;
      }

      final correct = action == _mission.correctAction;
      _feedbackIsCorrect = correct;
      if (correct) {
        _score += 10;
        _correctCount++;
        _feedback = _mission.explanation;
      } else {
        _score = (_score - 5).clamp(0, 9999).toInt();
        _lives--;
        _feedback = 'Not quite. Try again: ${_mission.situation}';
      }
    });

    if (_lives <= 0) {
      _feedbackTimer = Timer(const Duration(milliseconds: 900), () {
        if (mounted) _finish(false);
      });
    } else if (_feedbackIsCorrect == true) {
      _feedbackTimer = Timer(const Duration(milliseconds: 950), () {
        if (!mounted || _finished) return;
        if (_missionIndex == _trafficMissions.length - 1) {
          _finish(true);
        } else {
          setState(() {
            _missionIndex++;
            _lanePosition = 0;
            _direction = 'east';
            _feedback = null;
            _feedbackIsCorrect = null;
          });
        }
      });
    } else {
      _feedbackTimer = Timer(const Duration(milliseconds: 1400), () {
        if (mounted && !_finished) {
          setState(() {
            _lanePosition = 0;
            _direction = 'east';
            _feedback = null;
            _feedbackIsCorrect = null;
          });
        }
      });
    }
  }

  void _finish(bool won) {
    if (_finished) return;
    _timer?.cancel();
    _feedbackTimer?.cancel();
    AppScope.of(context).recordChallenge(_correctCount, total: 5, sessionId: 7);
    setState(() {
      _lanePosition = 0;
      _direction = 'east';
      _finished = true;
      _won = won;
    });
  }

  void _restart() {
    _timer?.cancel();
    _feedbackTimer?.cancel();
    setState(() {
      _secondsLeft = 60;
      _lives = 3;
      _score = 0;
      _missionIndex = 0;
      _correctCount = 0;
      _speed = 20;
      _lanePosition = 0;
      _direction = 'east';
      _feedback = null;
      _feedbackIsCorrect = null;
      _finished = false;
      _won = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _finished) return;
      if (_secondsLeft <= 1) {
        setState(() => _secondsLeft = 0);
        _finish(false);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    if (_intro) {
      return Scaffold(
        appBar: AppBar(
          actions: const [SessionHomeButton()],
          title:
              Text(l10n(context, 'Session 7 · Challenge', 'Sesyon 7 · Hamon')),
        ),
        bottomNavigationBar: const SessionPageNavigationBar(
          sessionId: 7,
          currentPage: SessionPage.challenge,
        ),
        body: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF063F9B),
          ),
          child: SafeArea(
            bottom: false,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              const SizedBox(height: 4),
              ChallengeIntroCard(
                title: l10n(context, 'CHALLENGE: TRAFFIC MISSIONS',
                    'HAMON: MGA MISYON SA TRAPIKO'),
                description: l10n(
                    context,
                    '5 missions — react to each traffic situation and choose the correct action. Reach the goal before the 60-second clock runs out. You have 3 lives!',
                    '5 na misyon — tumugon sa bawat sitwasyon sa kalsada at piliin ang tamang kilos. Umabot sa layunin bago matapos ang 60 segundo. Mayroon kang 3 buhay!'),
                startLabel: l10n(context, 'START DRIVING!', 'MAGMANEHO NGA!'),
                onStart: _exitIntro,
                stats: [
                  l10n(context, '5 MISSIONS', '5 NA MISYON'),
                  l10n(context, '60 SECONDS', '60 SEGUNDO'),
                  l10n(context, '3 LIVES', '3 NA BUHAY'),
                ],
              ),
            ]),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        actions: const [SessionHomeButton()],
        title: Text(l10n(context, 'Session 7 · Challenge', 'Sesyon 7 · Hamon')),
      ),
      bottomNavigationBar: const SessionPageNavigationBar(
        sessionId: 7,
        currentPage: SessionPage.challenge,
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFC8E7FF),
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 18),
          children: [
            _challengeHeader(context),
            const SizedBox(height: 8),
            _scoreboard(context),
            const SizedBox(height: 8),
            _currentScene(),
            const SizedBox(height: 8),
            _situationCard(tagalog),
            const SizedBox(height: 8),
            _actionButtons(context),
            if (_feedback != null) ...[
              const SizedBox(height: 7),
              _feedbackCard(tagalog),
            ],
            const SizedBox(height: 10),
            _missionStrip(context),
            const SizedBox(height: 9),
            _mechanicsAndLevels(context),
            if (_finished) ...[
              const SizedBox(height: 10),
              _resultPanel(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _challengeHeader(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF0873E6),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Row(children: [
          const Icon(Icons.sports_esports_rounded,
              color: Color(0xFFFFD839), size: 32),
          const SizedBox(width: 8),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  l10n(context, 'CHALLENGE: Traffic Challenge',
                      'HAMON: Hamon sa Trapiko'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      height: 1.05)),
              Text(
                  l10n(
                      context,
                      'React to traffic situations and choose the correct action.',
                      'Tumugon sa mga sitwasyon sa kalsada at piliin ang tamang kilos.'),
                  style: const TextStyle(
                      color: C.navy,
                      fontSize: 10,
                      fontWeight: FontWeight.w800)),
            ]),
          ),
        ]),
      );

  Widget _scoreboard(BuildContext context) => Row(children: [
        Expanded(
          child: _scoreBox(
            icon: Icons.star_rounded,
            label: 'SCORE',
            value: '$_score',
            color: C.blue,
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: _scoreBox(
            icon: Icons.favorite_rounded,
            label: 'LIVES',
            value: '♥' * _lives,
            color: C.red,
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: _scoreBox(
            icon: Icons.timer_rounded,
            label: 'TIME',
            value: '$_secondsLeft s',
            color: _secondsLeft <= 10 ? C.red : C.navy,
          ),
        ),
      ]);

  Widget _scoreBox({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(11),
          boxShadow: const [
            BoxShadow(
                color: Color(0x330B1F4B), blurRadius: 4, offset: Offset(0, 2))
          ],
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: Colors.white, size: 17),
          const SizedBox(width: 4),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 8,
                    fontWeight: FontWeight.w900)),
            Text(value,
                maxLines: 1,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900)),
          ]),
        ]),
      );

  Widget _currentScene() => Container(
        height: 205,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [
            BoxShadow(
                color: Color(0x330B1F4B), blurRadius: 6, offset: Offset(0, 3))
          ],
        ),
        child: Stack(children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _TrafficScenePainter(missionIndex: _missionIndex),
            ),
          ),
          AnimatedAlign(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            alignment: Alignment(_lanePosition * .58, .65),
            child: const SizedBox(
              width: 96,
              height: 68,
              child: CustomPaint(painter: _PlayerCarPainter()),
            ),
          ),
          Positioned(
            left: 8,
            bottom: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                  color: C.navy.withValues(alpha: .8),
                  borderRadius: BorderRadius.circular(7)),
              child: Text('$_speed m/s · $_direction',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900)),
            ),
          ),
        ]),
      );

  Widget _situationCard(bool tagalog) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: C.red.withValues(alpha: .65), width: 1.5),
      ),
      child: Row(children: [
        Icon(_mission.icon, color: C.red, size: 29),
        const SizedBox(width: 8),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                l10n(
                    context,
                    'CURRENT SITUATION · MISSION ${_missionIndex + 1}',
                    'KASALUKUYANG SITWASYON · MISYON ${_missionIndex + 1}'),
                style: const TextStyle(
                    color: C.red, fontSize: 10, fontWeight: FontWeight.w900)),
            Text(tagalog ? _mission.situationTl : _mission.situation,
                style: const TextStyle(
                    color: C.navy, fontSize: 13, fontWeight: FontWeight.w800)),
          ]),
        ),
      ]),
    );
  }

  Widget _actionButtons(BuildContext context) => Row(children: [
        _gameButton(context, 'ACCELERATE', 'BUMILIS', Icons.bolt_rounded,
            C.green, 'accelerate'),
        const SizedBox(width: 4),
        _gameButton(context, 'BRAKE', 'PRENO', Icons.stop_circle_rounded, C.red,
            'brake'),
        const SizedBox(width: 4),
        _gameButton(context, 'TURN LEFT', 'KALIWA', Icons.turn_left_rounded,
            C.blue, 'left'),
        const SizedBox(width: 4),
        _gameButton(context, 'TURN RIGHT', 'KANAN', Icons.turn_right_rounded,
            C.orange, 'right'),
      ]);

  Widget _gameButton(BuildContext context, String title, String titleTl,
          IconData icon, Color color, String action) =>
      Expanded(
        child: SizedBox(
          height: 58,
          child: FilledButton(
            onPressed:
                _finished || _feedback != null ? null : () => _act(action),
            style: FilledButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 19),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n(context, title, titleTl),
                    maxLines: 1,
                    style: const TextStyle(
                        fontSize: 8, fontWeight: FontWeight.w900)),
              ),
            ]),
          ),
        ),
      );

  Widget _feedbackCard(bool tagalog) => Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: _feedbackIsCorrect == true
              ? const Color(0xFFE2F6E8)
              : const Color(0xFFFFE8E5),
          borderRadius: BorderRadius.circular(10),
          border:
              Border.all(color: _feedbackIsCorrect == true ? C.green : C.red),
        ),
        child: Row(children: [
          Icon(
              _feedbackIsCorrect == true
                  ? Icons.check_circle_rounded
                  : Icons.error_rounded,
              color: _feedbackIsCorrect == true ? C.green : C.red),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              tagalog && _feedbackIsCorrect == true
                  ? _mission.explanationTl
                  : _feedbackIsCorrect == true
                      ? _mission.explanation
                      : tagalog
                          ? 'Maling kilos! Nawalan ka ng isang buhay at 5 puntos.'
                          : 'Wrong action! You lost one life and 5 points.',
              style: const TextStyle(
                  color: C.navy, fontSize: 11, fontWeight: FontWeight.w800),
            ),
          ),
        ]),
      );

  Widget _missionStrip(BuildContext context) => Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(l10n(context, 'MISSIONS', 'MGA MISYON'),
                style: const TextStyle(
                    color: C.navy, fontSize: 12, fontWeight: FontWeight.w900)),
            Text('${_missionIndex + 1} / 5',
                style: const TextStyle(
                    color: C.navy, fontSize: 11, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            for (var i = 0; i < _trafficMissions.length; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: Container(
                  height: 29,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i < _missionIndex
                        ? C.green
                        : i == _missionIndex
                            ? C.blue
                            : const Color(0xFFE5EDF5),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    i < _missionIndex ? '✓' : '${i + 1}',
                    style: TextStyle(
                        color: i <= _missionIndex ? Colors.white : C.navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ]),
        ]),
      );

  Widget _mechanicsAndLevels(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _infoPanel(
              icon: Icons.settings_rounded,
              title: l10n(context, 'GAME MECHANICS', 'MEKANIKA'),
              children: [
                'Correct action: +10 points',
                'Wrong action: −5 points',
                '3 lives · 60 seconds',
              ],
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _infoPanel(
              icon: Icons.emoji_events_rounded,
              title: l10n(context, 'LEVEL $_level', 'ANTAS $_level'),
              children: [
                '1 · Basic motion',
                '2 · Traffic situations',
                '3 · Direction challenge',
              ],
            ),
          ),
        ],
      );

  Widget _infoPanel({
    required IconData icon,
    required String title,
    required List<String> children,
  }) =>
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(11)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, size: 15, color: C.orange),
            const SizedBox(width: 4),
            Expanded(
              child: Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: C.navy, fontSize: 9, fontWeight: FontWeight.w900)),
            ),
          ]),
          const SizedBox(height: 4),
          for (final line in children)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text('• $line',
                  style: const TextStyle(
                      color: C.navy, fontSize: 8, fontWeight: FontWeight.w600)),
            ),
        ]),
      );

  Widget _resultPanel(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _won ? const Color(0xFFFFF5C8) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: _won ? C.yellow : C.red, width: 2),
        ),
        child: Column(children: [
          Icon(_won ? Icons.emoji_events_rounded : Icons.sentiment_dissatisfied,
              size: 48, color: _won ? C.yellow : C.red),
          const SizedBox(height: 5),
          Text(
            _won
                ? l10n(context, 'Traffic Master!', 'Dalubhasa sa Trapiko!')
                : l10n(context, 'Challenge over', 'Tapos na ang hamon'),
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: C.navy, fontSize: 19, fontWeight: FontWeight.w900),
          ),
          Text(
            _won
                ? l10n(
                    context,
                    'You can identify acceleration in real-life situations!',
                    'Kaya mong tukuyin ang akselerasyon sa mga totoong sitwasyon!')
                : l10n(
                    context,
                    'Try again to complete all five traffic missions.',
                    'Subukan muli upang matapos ang limang misyon sa trapiko.'),
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: C.navy, fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text('Score: $_score  ·  Missions correct: $_correctCount / 5',
              style:
                  const TextStyle(color: C.navy, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          BigButton(l10n(context, 'PLAY AGAIN', 'MAGLARO MULI'),
              color: C.blue, onTap: _restart),
          if (_won) ...[
            const SizedBox(height: 6),
            BigButton(
              l10n(context, 'NEXT: QUIZ', 'SUSUNOD: PAGSUSULIT'),
              color: C.orange,
              onTap: () => go(
                context,
                const IndividualChallengeScreen(
                    sessionId: 7, stageTitle: 'Quiz'),
              ),
            ),
          ],
        ]),
      );
}

class _PlayerCarPainter extends CustomPainter {
  const _PlayerCarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * .5, h * .87), width: w * .8, height: h * .2),
      Paint()..color = Colors.black.withValues(alpha: .38),
    );
    final tire = Paint()..color = const Color(0xFF172331);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * .12, h * .6, w * .16, h * .32),
          const Radius.circular(6)),
      tire,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * .72, h * .6, w * .16, h * .32),
          const Radius.circular(6)),
      tire,
    );

    final body = Path()
      ..moveTo(w * .05, h * .72)
      ..lineTo(w * .12, h * .46)
      ..quadraticBezierTo(w * .17, h * .39, w * .33, h * .36)
      ..lineTo(w * .4, h * .17)
      ..quadraticBezierTo(w * .5, h * .1, w * .6, h * .17)
      ..lineTo(w * .68, h * .36)
      ..quadraticBezierTo(w * .84, h * .39, w * .89, h * .46)
      ..lineTo(w * .96, h * .72)
      ..lineTo(w * .91, h * .83)
      ..lineTo(w * .09, h * .83)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF756C), Color(0xFFE92738), Color(0xFF9F1024)],
          stops: [0, .42, 1],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      body,
      Paint()
        ..color = const Color(0xFFFFB1A8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final rearWindow = Path()
      ..moveTo(w * .35, h * .39)
      ..lineTo(w * .42, h * .2)
      ..quadraticBezierTo(w * .5, h * .15, w * .58, h * .2)
      ..lineTo(w * .65, h * .39)
      ..close();
    canvas.drawPath(rearWindow, Paint()..color = const Color(0xFF9BDAF0));
    canvas.drawPath(
      rearWindow,
      Paint()
        ..color = Colors.white.withValues(alpha: .75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * .13, h * .53, w * .19, h * .12),
          const Radius.circular(3)),
      Paint()..color = const Color(0xFFFFD2A0),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * .68, h * .53, w * .19, h * .12),
          const Radius.circular(3)),
      Paint()..color = const Color(0xFFFFD2A0),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * .12, h * .7, w * .18, h * .08),
          const Radius.circular(3)),
      Paint()..color = const Color(0xFFFF263B),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * .7, h * .7, w * .18, h * .08),
          const Radius.circular(3)),
      Paint()..color = const Color(0xFFFF263B),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * .35, h * .76, w * .3, h * .05),
          const Radius.circular(3)),
      Paint()..color = const Color(0xFFCCD6DE),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TrafficScenePainter extends CustomPainter {
  final int missionIndex;
  const _TrafficScenePainter({required this.missionIndex});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF53C5F7), Color(0xFFD4F2FF)],
        ).createShader(Offset.zero & size),
    );
    final terrain = Path()
      ..moveTo(0, h * .43)
      ..quadraticBezierTo(w * .25, h * .38, w * .48, h * .44)
      ..quadraticBezierTo(w * .76, h * .38, w, h * .43)
      ..lineTo(w, h * .7)
      ..lineTo(0, h * .7)
      ..close();
    canvas.drawPath(
      terrain,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF91D983), Color(0xFF38A95D)],
        ).createShader(Rect.fromLTWH(0, h * .38, w, h * .32)),
    );

    for (var i = 0; i < 11; i++) {
      final depth = .45 + (i % 5) * .11;
      final bw = w * (.032 + (i % 3) * .009) * depth;
      final bh = h * (.22 + (i % 4) * .055) * depth;
      final x = w * i / 10 - bw / 2;
      final y = h * .43 - bh;
      final rect = Rect.fromLTWH(x, y, bw, bh);
      final sideDepth = math.max(2.0, bw * .2).toDouble();
      final side = Path()
        ..moveTo(rect.right, rect.top)
        ..lineTo(rect.right + sideDepth, rect.top - sideDepth * .35)
        ..lineTo(rect.right + sideDepth, rect.bottom - sideDepth * .35)
        ..lineTo(rect.right, rect.bottom)
        ..close();
      canvas.drawPath(side, Paint()..color = const Color(0xFF315E85));
      final roof = Path()
        ..moveTo(rect.left, rect.top)
        ..lineTo(rect.left + sideDepth, rect.top - sideDepth * .35)
        ..lineTo(rect.right + sideDepth, rect.top - sideDepth * .35)
        ..lineTo(rect.right, rect.top)
        ..close();
      canvas.drawPath(roof, Paint()..color = const Color(0xFF8EC3DC));
      canvas.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF78B1CE), Color(0xFF3678A7)],
          ).createShader(rect),
      );
      final windowW = math.max(2.0, bw * .12).toDouble();
      final windowH = math.max(3.0, bh * .075).toDouble();
      for (var wx = x + bw * .16; wx + windowW < x + bw * .9; wx += bw * .25) {
        for (var wy = y + bh * .13;
            wy + windowH < rect.bottom - 3;
            wy += bh * .19) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(wx, wy, windowW, windowH),
                const Radius.circular(1)),
            Paint()..color = const Color(0xFFE5F8FF),
          );
        }
      }
    }

    _drawTree(canvas, Offset(w * .09, h * .61), .55);
    _drawTree(canvas, Offset(w * .17, h * .55), .38);
    _drawTree(canvas, Offset(w * .9, h * .61), .55);
    _drawTree(canvas, Offset(w * .82, h * .55), .38);

    // Raised sidewalks sit between the grass and the sloping road shoulders.
    final leftWalk = Path()
      ..moveTo(w * .41, h * .43)
      ..lineTo(w * .43, h * .43)
      ..lineTo(w * .04, h)
      ..lineTo(0, h)
      ..close();
    final rightWalk = Path()
      ..moveTo(w * .57, h * .43)
      ..lineTo(w * .59, h * .43)
      ..lineTo(w, h)
      ..lineTo(w * .96, h)
      ..close();
    canvas.drawPath(leftWalk, Paint()..color = const Color(0xFFCCD5D8));
    canvas.drawPath(rightWalk, Paint()..color = const Color(0xFFCCD5D8));

    final road = Path()
      ..moveTo(w * .43, h * .43)
      ..lineTo(w * .57, h * .43)
      ..lineTo(w * 1.04, h)
      ..lineTo(-w * .04, h)
      ..close();
    canvas.drawPath(
      road,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF596573), Color(0xFF273342)],
        ).createShader(Rect.fromLTWH(0, h * .43, w, h * .57)),
    );
    final edgePaint = Paint()
      ..color = const Color(0xFFFFF1CE)
      ..strokeWidth = 3;
    canvas.drawLine(Offset(w * .43, h * .43), Offset(-w * .04, h), edgePaint);
    canvas.drawLine(Offset(w * .57, h * .43), Offset(w * 1.04, h), edgePaint);
    final dashPaint = Paint()..color = Colors.white;
    for (var i = 0; i < 4; i++) {
      final t = (i + 1) / 5;
      final y = h * (.45 + t * .51);
      final dashW = w * (.009 + t * .019);
      final dashH = h * (.018 + t * .035);
      final dash = Path()
        ..moveTo(w * .5 - dashW * .4, y - dashH / 2)
        ..lineTo(w * .5 + dashW * .4, y - dashH / 2)
        ..lineTo(w * .5 + dashW / 2, y + dashH / 2)
        ..lineTo(w * .5 - dashW / 2, y + dashH / 2)
        ..close();
      canvas.drawPath(dash, dashPaint);
    }

    // Roadside signal: red for the red-light mission, amber near the bus,
    // and green when the road is clear.
    final pole = Paint()
      ..color = const Color(0xFF263643)
      ..strokeWidth = 4;
    canvas.drawLine(Offset(w * .2, h * .35), Offset(w * .2, h * .69), pole);
    canvas.drawLine(Offset(w * .2 + 2, h * .69), Offset(w * .2 + 8, h * .69),
        pole..strokeWidth = 3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * .16, h * .26, w * .08, h * .2),
          const Radius.circular(5)),
      Paint()..color = const Color(0xFF202A34),
    );
    final activeSignal = missionIndex == 0
        ? 0
        : missionIndex == 3
            ? 1
            : 2;
    final signalColors = [
      const Color(0xFFF14747),
      const Color(0xFFFFD35D),
      const Color(0xFF4CBB78),
    ];
    for (var i = 0; i < signalColors.length; i++) {
      canvas.drawCircle(
        Offset(w * .2, h * (.3 + i * .06)),
        4.4,
        Paint()
          ..color = i == activeSignal
              ? signalColors[i]
              : signalColors[i].withValues(alpha: .24),
      );
    }

    // A roadside speed-limit sign adds another recognizable traffic cue.
    canvas.drawLine(
      Offset(w * .87, h * .4),
      Offset(w * .87, h * .57),
      Paint()
        ..color = const Color(0xFF475867)
        ..strokeWidth = 3,
    );
    final speedSign = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * .82, h * .29, w * .1, h * .13),
      const Radius.circular(6),
    );
    canvas.drawRRect(speedSign, Paint()..color = Colors.white);
    canvas.drawRRect(
      speedSign,
      Paint()
        ..color = C.red
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final signText = TextPainter(
      text: const TextSpan(
          text: '50',
          style: TextStyle(
              color: C.navy, fontSize: 10, fontWeight: FontWeight.w900)),
      textDirection: TextDirection.ltr,
    )..layout();
    signText.paint(
      canvas,
      Offset(speedSign.left + (speedSign.width - signText.width) / 2,
          speedSign.top + (speedSign.height - signText.height) / 2),
    );
    if (missionIndex == 1 || missionIndex == 3) {
      if (missionIndex == 1) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(w * .61, h * .52, w * .15, h * .09),
              const Radius.circular(6)),
          Paint()..color = C.yellow,
        );
        canvas.drawRect(Rect.fromLTWH(w * .64, h * .49, w * .08, h * .05),
            Paint()..color = const Color(0xFF9BE4F5));
      } else {
        _drawSlowingBus(canvas, w, h);
      }
    }
    if (missionIndex == 2) {
      final sign = Paint()..color = C.yellow;
      canvas.drawRect(Rect.fromLTWH(w * .79, h * .24, 3, h * .19),
          Paint()..color = const Color(0xFF394B58));
      final diamond = Path()
        ..moveTo(w * .81, h * .22)
        ..lineTo(w * .87, h * .27)
        ..lineTo(w * .81, h * .32)
        ..lineTo(w * .75, h * .27)
        ..close();
      canvas.drawPath(diamond, sign);
      canvas.drawLine(
          Offset(w * .79, h * .28),
          Offset(w * .83, h * .26),
          Paint()
            ..color = C.navy
            ..strokeWidth = 2);

      // Pedestrian zebra crossing across the road.
      double tOf(double y) => (y - .43) / .57;
      double xL(double t) => .43 - .47 * t;
      double xR(double t) => .57 + .47 * t;
      const double crossTop = .52, crossBottom = .66;
      final tT = tOf(crossTop), tB = tOf(crossBottom);
      final spanT = xR(tT) - xL(tT), spanB = xR(tB) - xL(tB);
      final zebra = Paint()..color = Colors.white.withValues(alpha: .9);
      for (var k = 0; k < 6; k++) {
        final a = .03 + k * .155;
        final stripe = Path()
          ..moveTo(w * (xL(tT) + spanT * a), h * crossTop)
          ..lineTo(w * (xL(tT) + spanT * (a + .105)), h * crossTop)
          ..lineTo(w * (xL(tB) + spanB * (a + .105)), h * crossBottom)
          ..lineTo(w * (xL(tB) + spanB * a), h * crossBottom)
          ..close();
        canvas.drawPath(stripe, zebra);
      }

      // Big pedestrians walking across the zebra crossing (right side).
      final walker = TextPainter(
        text: const TextSpan(text: '🚶', style: TextStyle(fontSize: 19)),
        textDirection: TextDirection.ltr,
      )..layout();
      walker.paint(canvas, Offset(w * .595 - walker.width / 2, h * .55));
      walker.paint(canvas, Offset(w * .66 - walker.width / 2, h * .60));
    }
    if (missionIndex == 4) {
      // Obstacle sits in the middle of the road, directly ahead of the car.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .45, h * .52, w * .11, h * .07),
            const Radius.circular(4)),
        Paint()..color = const Color(0xFFE24A3B),
      );
      canvas.drawLine(
          Offset(w * .44, h * .51),
          Offset(w * .57, h * .60),
          Paint()
            ..color = Colors.white
            ..strokeWidth = 3);
    }
  }

  /// Rear view of the city bus ahead that is slowing down (Mission 4).
  void _drawSlowingBus(Canvas canvas, double w, double h) {
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * .553, h * .668),
          width: w * .125,
          height: h * .014),
      Paint()..color = const Color(0x44122638),
    );
    final bodyTop = Rect.fromLTRB(w * .50, h * .47, w * .61, h * .66);
    final body = Path()
      ..moveTo(w * .510, h * .475)
      ..lineTo(w * .597, h * .475)
      ..lineTo(w * .610, h * .655)
      ..lineTo(w * .497, h * .655)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4E86D9), Color(0xFF2A5590)],
        ).createShader(bodyTop),
    );
    // Rear window.
    final window = Path()
      ..moveTo(w * .518, h * .492)
      ..lineTo(w * .589, h * .492)
      ..lineTo(w * .586, h * .538)
      ..lineTo(w * .521, h * .538)
      ..close();
    canvas.drawPath(window, Paint()..color = const Color(0xFF9BE4F5));
    canvas.drawPath(
      window,
      Paint()
        ..color = const Color(0xFF173049)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    // Route sign strip above the window.
    canvas.drawRect(
      Rect.fromLTWH(w * .546, h * .480, w * .016, h * .008),
      Paint()..color = const Color(0xFFFFD343),
    );
    // Brake lights (the bus is slowing down, so they glow).
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(w * .512, h * .553, w * .019, h * .030),
          const Radius.circular(2)),
      Paint()..color = C.red,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(w * .577, h * .553, w * .019, h * .030),
          const Radius.circular(2)),
      Paint()..color = C.red,
    );
    // Licence plate.
    canvas.drawRect(
      Rect.fromLTWH(w * .549, h * .600, w * .016, h * .014),
      Paint()..color = Colors.white,
    );
    // Bumper and wheels.
    canvas.drawRect(
      Rect.fromLTWH(w * .497, h * .636, w * .113, h * .019),
      Paint()..color = const Color(0xFFD7DEE5),
    );
    final wheel = Paint()..color = const Color(0xFF1B2432);
    canvas.drawCircle(Offset(w * .517, h * .665), w * .012, wheel);
    canvas.drawCircle(Offset(w * .591, h * .665), w * .012, wheel);
  }

  void _drawTree(Canvas canvas, Offset base, double scale) {
    final shadow = Paint()..color = const Color(0x330D3425);
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(base.dx, base.dy + 2 * scale),
          width: 42 * scale,
          height: 9 * scale),
      shadow,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
            base.dx - 4 * scale, base.dy - 30 * scale, 8 * scale, 32 * scale),
        Radius.circular(2 * scale),
      ),
      Paint()..color = const Color(0xFF805A3C),
    );
    final foliage = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF8FE76E), Color(0xFF188A52)],
      ).createShader(Rect.fromCircle(
          center: Offset(base.dx, base.dy - 37 * scale), radius: 25 * scale));
    canvas.drawCircle(
        Offset(base.dx, base.dy - 38 * scale), 20 * scale, foliage);
    canvas.drawCircle(Offset(base.dx - 11 * scale, base.dy - 29 * scale),
        12 * scale, Paint()..color = const Color(0xFF36AC5B));
    canvas.drawCircle(Offset(base.dx + 12 * scale, base.dy - 29 * scale),
        12 * scale, Paint()..color = const Color(0xFF42B963));
    canvas.drawCircle(
        Offset(base.dx - 6 * scale, base.dy - 45 * scale),
        5 * scale,
        Paint()..color = const Color(0xFFBEF493).withValues(alpha: .8));
  }

  @override
  bool shouldRepaint(_TrafficScenePainter oldDelegate) =>
      oldDelegate.missionIndex != missionIndex;
}

/// A session-specific mission sequence with immediate feedback and progress.
class _SessionQuizChallengeScreen extends StatefulWidget {
  final int sessionId;
  const _SessionQuizChallengeScreen({required this.sessionId});

  @override
  State<_SessionQuizChallengeScreen> createState() =>
      _SessionChallengeScreenState();
}

class _SessionChallengeScreenState extends State<_SessionQuizChallengeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int index = 0;
  int? selected;
  int score = 0;
  bool finished = false;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 4))
          ..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppScope.of(context).animation) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = .55;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Quiz> get questions => sessionQuizzes[widget.sessionId]!
      .take(widget.sessionId == 1 ? 3 : 5)
      .toList();

  void _choose(int option) {
    if (selected != null || finished) return;
    AppScope.of(context).click();
    final question = questions[index];
    AppScope.of(context).recordAttempt(
        lessonId: question.lessonId,
        correct: option == question.answer,
        source: 'quiz');
    setState(() {
      selected = option;
      if (option == question.answer) score++;
    });
  }

  void _next() {
    if (index == questions.length - 1) {
      AppScope.of(context).recordChallenge(score,
          total: questions.length, sessionId: widget.sessionId);
      setState(() => finished = true);
      return;
    }
    setState(() {
      index++;
      selected = null;
    });
  }

  void _restart() => setState(() {
        index = 0;
        selected = null;
        score = 0;
        finished = false;
      });

  @override
  Widget build(BuildContext context) {
    final q = questions[index];
    final tagalog = AppScope.of(context).tagalog;
    final lesson = lessons[widget.sessionId - 1];
    return Scaffold(
      appBar: AppBar(
          actions: const [SessionHomeButton()],
          title: Text(l10n(context, 'Session ${widget.sessionId} Challenge',
              'Hamon sa Sesyon ${widget.sessionId}'))),
      bottomNavigationBar: SessionPageNavigationBar(
        sessionId: widget.sessionId,
        currentPage: SessionPage.challenge,
      ),
      body: finished
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.emoji_events_rounded,
                      color: C.yellow, size: 64),
                  const SizedBox(height: 12),
                  Text(lesson.titleFor(tagalog),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 23, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                      l10n(
                          context,
                          'Missions complete: $score / ${questions.length}',
                          'Mga natapos na misyon: $score / ${questions.length}'),
                      style: const TextStyle(fontSize: 18)),
                  const SizedBox(height: 16),
                  BigButton(l10n(context, 'TRY AGAIN', 'SUBUKAN MULI'),
                      onTap: _restart),
                  const SizedBox(height: 10),
                  BigButton(
                      l10n(
                          context, 'NEXT: SESSION QUIZ', 'SUSUNOD: PAGSUSULIT'),
                      color: C.orange,
                      onTap: () => go(
                          context,
                          IndividualChallengeScreen(
                              sessionId: widget.sessionId,
                              stageTitle: 'Quiz'))),
                ]),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SizedBox(
                  height: 104,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(children: [
                      Positioned.fill(
                          child: Container(color: const Color(0xFF303A4A))),
                      Positioned(
                          left: 0,
                          right: 0,
                          bottom: 22,
                          child: Container(height: 4, color: Colors.white70)),
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) => Align(
                          alignment: Alignment(-1 + 2 * _controller.value, 0),
                          child: VehicleWidget(
                            type: widget.sessionId == 1
                                ? VehicleType.autoRickshaw
                                : widget.sessionId == 2
                                    ? VehicleType.bicycle
                                    : widget.sessionId == 7
                                        ? VehicleType.bus
                                        : VehicleType.car,
                            width: 70,
                            spin: _controller.value * 18,
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
                const SizedBox(height: 12),
                AppCard(
                  color: C.orange.withValues(alpha: .12),
                  child: Row(children: [
                    const Icon(Icons.flag_rounded, color: C.orange, size: 30),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                l10n(context, 'MISSION ${index + 1}',
                                    'MISYON ${index + 1}'),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 17)),
                            Text(lesson.titleFor(tagalog),
                                style: TextStyle(color: subText(context))),
                          ]),
                    ),
                    Text('$score pts',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                ),
                const SizedBox(height: 12),
                AnimatedBar(
                    value:
                        (index + (selected == null ? 0 : 1)) / questions.length,
                    color: C.orange),
                const SizedBox(height: 6),
                Text(
                    l10n(context, 'Mission ${index + 1} of ${questions.length}',
                        'Misyon ${index + 1} sa ${questions.length}'),
                    style: TextStyle(color: subText(context))),
                const SizedBox(height: 12),
                AppCard(
                    child: Text(q.questionFor(tagalog),
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            height: 1.4))),
                const SizedBox(height: 12),
                for (int i = 0; i < q.options.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton(
                      onPressed: () => _choose(i),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(14),
                        backgroundColor: selected == null
                            ? null
                            : i == q.answer
                                ? C.green.withValues(alpha: .16)
                                : selected == i
                                    ? C.red.withValues(alpha: .14)
                                    : null,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                            '${String.fromCharCode(65 + i)}. ${q.optionsFor(tagalog)[i]}'),
                      ),
                    ),
                  ),
                if (selected != null) ...[
                  AppCard(
                    color: (selected == q.answer ? C.green : C.orange)
                        .withValues(alpha: .14),
                    child: Text(q.whyFor(tagalog)),
                  ),
                  const SizedBox(height: 12),
                  BigButton(
                      l10n(
                          context,
                          index == questions.length - 1
                              ? 'FINISH MISSION'
                              : 'NEXT MISSION',
                          index == questions.length - 1
                              ? 'TAPUSIN ANG MISYON'
                              : 'SUSUNOD NA MISYON'),
                      color: C.orange,
                      onTap: _next),
                ],
              ],
            ),
    );
  }
}

class _RushLevel {
  final String title;
  final String subtitle;
  final double initialVelocity;
  final double targetVelocity;
  final int timeLimit;
  final Color color;
  const _RushLevel({
    required this.title,
    required this.subtitle,
    required this.initialVelocity,
    required this.targetVelocity,
    required this.timeLimit,
    required this.color,
  });
}

const _rushLevels = <_RushLevel>[
  _RushLevel(
      title: 'Starting Motion',
      subtitle: 'Accelerate from 5 m/s to the target.',
      initialVelocity: 5,
      targetVelocity: 15,
      timeLimit: 30,
      color: C.blue),
  _RushLevel(
      title: 'Speed Change',
      subtitle: 'Raise the speed from 10 m/s to 25 m/s.',
      initialVelocity: 10,
      targetVelocity: 25,
      timeLimit: 45,
      color: C.green),
  _RushLevel(
      title: 'Acceleration Master',
      subtitle: 'Choose acceleration to reach 28 m/s in time.',
      initialVelocity: 8,
      targetVelocity: 28,
      timeLimit: 40,
      color: C.purple),
];

String _rushNumber(double value) {
  final fixed = value.toStringAsFixed(2);
  if (fixed.endsWith('00')) return fixed.substring(0, fixed.length - 3);
  if (fixed.endsWith('0')) return fixed.substring(0, fixed.length - 1);
  return fixed;
}

class AccelerationRushScreen extends StatefulWidget {
  const AccelerationRushScreen({super.key});

  @override
  State<AccelerationRushScreen> createState() => _AccelerationRushScreenState();
}

class _AccelerationRushScreenState extends State<AccelerationRushScreen>
    with SingleTickerProviderStateMixin {
  Timer? _gameTimer;
  late final AnimationController _heroController;
  int _selectedLevel = 1;
  double _acceleration = 0;
  double _elapsed = 0;
  double _velocity = 5;
  int _runScore = 0;
  String _hint = 'Choose an acceleration, then start the level.';
  bool _running = false;
  bool? _won;
  bool _initialized = false;
  bool _showLevel = false;
  int? _openSection;
  final ScrollController _rushScroll = ScrollController();
  final List<GlobalKey> _levelSectionKeys =
      List<GlobalKey>.generate(3, (_) => GlobalKey());

  _RushLevel get _level => _rushLevels[_selectedLevel - 1];

  @override
  void initState() {
    super.initState();
    _velocity = _level.initialVelocity;
    _heroController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppScope.of(context).animation) {
      if (!_heroController.isAnimating) _heroController.repeat();
    } else {
      _heroController.stop();
      _heroController.value = .5;
    }
    if (_initialized) return;
    final unlocked = AppScope.of(context).session1RushUnlocked;
    _selectedLevel = unlocked.clamp(1, 3).toInt();
    _acceleration = 0;
    _velocity = _level.initialVelocity;
    _initialized = true;
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _heroController.dispose();
    _rushScroll.dispose();
    super.dispose();
  }

  void _selectLevel(int level) {
    final state = AppScope.of(context);
    if (_running || level > state.session1RushUnlocked) return;
    setState(() {
      _selectedLevel = level;
      _acceleration = 0;
      _elapsed = 0;
      _velocity = _level.initialVelocity;
      _won = null;
      _runScore = 0;
      _hint = _levelQuestion(level);
    });
  }

  void _openLevel(int level) {
    final state = AppScope.of(context);
    if (_running || level > state.session1RushUnlocked) return;
    _selectLevel(level);
    setState(() => _showLevel = true);
  }

  void _backToLevels() {
    _gameTimer?.cancel();
    setState(() {
      _running = false;
      _won = null;
      _showLevel = false;
    });
  }

  void _startLevel() {
    final state = AppScope.of(context);
    if (_running || _selectedLevel > state.session1RushUnlocked) return;
    state.click();
    setState(() {
      _running = true;
      _won = null;
      _elapsed = 0;
      _velocity = _level.initialVelocity;
      _runScore = 0;
      _hint =
          'Watch the speed and adjust acceleration while the bao-bao moves.';
    });
    _gameTimer?.cancel();
    _gameTimer =
        Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  void _tick() {
    if (!mounted || !_running) return;
    const dt = .1;
    final elapsed = (_elapsed + dt).clamp(0.0, _level.timeLimit.toDouble());
    final velocity = (_velocity + _acceleration * dt)
        .clamp(0.0, _level.targetVelocity)
        .toDouble();
    // The written acceleration is rounded to two decimals. Treat a result
    // within one displayed tenth of a m/s as reaching the target.
    if (velocity >= _level.targetVelocity - 0.1) {
      final reachedVelocity = _level.targetVelocity;
      setState(() {
        _elapsed = elapsed;
        _velocity = reachedVelocity;
      });
      _finishRun(won: true);
      return;
    }
    if (elapsed >= _level.timeLimit) {
      setState(() {
        _elapsed = elapsed;
        _velocity = velocity;
      });
      _finishRun(won: false);
      return;
    }
    setState(() {
      _elapsed = elapsed;
      _velocity = velocity;
      final remainingSeconds = _level.timeLimit - elapsed;
      final needed = remainingSeconds <= 0
          ? double.infinity
          : (_level.targetVelocity - velocity) / remainingSeconds;
      _hint = _acceleration < 0
          ? 'Negative acceleration is slowing the bao-bao down.'
          : _acceleration == 0
              ? 'Zero acceleration keeps the current speed steady.'
              : _acceleration < needed
                  ? "You're accelerating too slowly. Increase acceleration."
                  : 'Good pace. Keep the target in sight!';
    });
  }

  void _finishRun({required bool won}) {
    _gameTimer?.cancel();
    if (won) {
      _runScore = 10;
      AppScope.of(context).completeRushLevel(_selectedLevel);
      _hint = _selectedLevel == 3
          ? 'Acceleration Master! You completed all three levels.'
          : 'Target reached! +10 points. Great acceleration!';
    } else {
      _hint =
          "TIME'S UP! Final speed: ${fmt(_velocity)} m/s. Review a = (vf − vi) / t, then try again.";
    }
    setState(() {
      _running = false;
      _won = won;
    });
  }

  String _levelQuestion(int level) => switch (level) {
        1 => 'What is the acceleration?',
        2 => 'What acceleration should you use?',
        _ => 'What acceleration will reach the target in time?',
      };

  void _primaryAction() {
    final state = AppScope.of(context);
    if (!_showLevel && state.session1RushUnlocked < 4) {
      _openLevel(state.session1RushUnlocked);
      return;
    }
    if (state.session1RushUnlocked >= 4) {
      go(context,
          const IndividualChallengeScreen(sessionId: 1, stageTitle: 'Quiz'));
      return;
    }
    if (_won == true) {
      _openLevel(state.session1RushUnlocked);
      return;
    }
    _startLevel();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final unlocked = state.session1RushUnlocked;
    final allComplete = unlocked >= 4;
    final actionLabel = allComplete
        ? l10n(context, 'NEXT: SESSION QUIZ', 'SUSUNOD: PAGSUSULIT')
        : _won == true
            ? l10n(context, 'NEXT LEVEL', 'SUSUNOD NA ANTAS')
            : _won == false
                ? l10n(context, 'RETRY LEVEL', 'ULITIN ANG ANTAS')
                : l10n(context, 'START LEVEL $_selectedLevel',
                    'SIMULAN ANG ANTAS $_selectedLevel');

    if (!_showLevel) {
      return Scaffold(
        backgroundColor: const Color(0xFF8FD2F2),
        bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
          if (allComplete)
            SessionContinueBar(
              label: actionLabel,
              enabled: !_running,
              onTap: _primaryAction,
            ),
          const SessionPageNavigationBar(
            sessionId: 1,
            currentPage: SessionPage.challenge,
          ),
        ]),
        body: _buildRushHome(context, state, unlocked),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n(context, 'Back to levels', 'Bumalik sa mga antas'),
          onPressed: _backToLevels,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
            l10n(context, 'LEVEL $_selectedLevel', 'ANTAS $_selectedLevel')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text(_rushTitle(_selectedLevel, state.tagalog),
                  style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
            ),
          ),
          const SessionHomeButton(),
        ],
      ),
      bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
        SessionContinueBar(
          label: actionLabel,
          enabled: !_running,
          onTap: _primaryAction,
        ),
        const SessionPageNavigationBar(
          sessionId: 1,
          currentPage: SessionPage.challenge,
        ),
      ]),
      body: _buildLevelDetail(context),
    );
  }

  Widget _buildRushHome(BuildContext context, AppState state, int unlocked) {
    final tagalog = state.tagalog;
    return ListView(
      controller: _rushScroll,
      padding: EdgeInsets.zero,
      children: [
        _RushHero(
          animation: _heroController,
          progress: '${(unlocked - 1).clamp(0, 3)}/3',
          subtitle: l10n(context, 'Can you become an Acceleration Master?',
              'Kaya mo bang maging dalubhasa sa akselerasyon?'),
          onGear: _showHowToPlay,
          onBack: () => Navigator.of(context).maybePop(),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 2),
          child: Column(
            children: [
              for (var i = 0; i < _rushLevels.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: _RushLevelPill(
                    number: i + 1,
                    level: _rushLevels[i],
                    title: _rushTitle(i + 1, tagalog),
                    unlocked: i + 1 <= unlocked,
                    expanded: _openSection == i,
                    onTap: () => _toggleSection(i),
                  ),
                ),
                if (_openSection == i)
                  Padding(
                    key: _levelSectionKeys[i],
                    padding: const EdgeInsets.only(bottom: 6),
                    child: _RushLevelSection(
                      number: i + 1,
                      level: _rushLevels[i],
                      title: _rushTitle(i + 1, tagalog),
                      description: tagalog
                          ? _rushSubtitleTl(i + 1)
                          : _rushLevels[i].subtitle,
                      question: _levelQuestion(i + 1),
                      unlocked: i + 1 <= unlocked,
                      completed: i + 1 < unlocked,
                      onStart: () => _openLevel(i + 1),
                    ),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  void _toggleSection(int index) {
    final opening = _openSection != index;
    setState(() => _openSection = opening ? index : null);
    if (!opening) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _levelSectionKeys[index].currentContext;
      if (ctx == null) return;
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic);
    });
  }

  void _showHowToPlay() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n(context, 'How to play', 'Paano laruin')),
        content: Text(l10n(
            context,
            '1. Pick a level.\n2. Choose the acceleration with the slider.\n3. Tap START LEVEL and reach the target speed before time runs out.\n4. Win the level to unlock the next one.',
            '1. Pumili ng antas.\n2. Piliin ang akselerasyon gamit ang slider.\n3. Pindutin ang SIMULAN at abutin ang target bago maubos ang oras.\n4. Manalo upang mabuksan ang susunod na antas.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n(context, 'GOT IT', 'SIGE')),
          ),
        ],
      ),
    );
  }

  Widget _calculationPanel(BuildContext context) {
    final change = _level.targetVelocity - _level.initialVelocity;
    final required = change / _level.timeLimit;
    final exact = _selectedLevel == 3;
    return AppCard(
      color: _level.color.withValues(alpha: .1),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l10n(context, 'ACCELERATION FORMULA', 'PORMULA NG AKSELERASYON'),
            style: TextStyle(
                color: _level.color,
                fontSize: 12,
                fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        const Text('a = (vf − vi) ÷ t',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
        const SizedBox(height: 3),
        Text(
          'a = (${fmt(_level.targetVelocity)} − ${fmt(_level.initialVelocity)}) ÷ ${_level.timeLimit}',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        Text(
          'a = ${fmt(change)} ÷ ${_level.timeLimit} ${exact ? '=' : '≈'} ${_rushNumber(required)} m/s²',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 3),
        Text(
          l10n(context, 'Set the acceleration with the game control.',
              'Itakda ang akselerasyon gamit ang kontrol ng laro.'),
          style: TextStyle(color: subText(context), fontSize: 11),
        ),
      ]),
    );
  }

  Widget _buildLevelDetail(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    final liveVelocity = _velocity;
    final remaining =
        (_level.timeLimit - _elapsed).ceil().clamp(0, _level.timeLimit);
    final estimatedFinal = _velocity + _acceleration * remaining;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: C.navy,
          ),
          child: Row(children: [
            const Icon(Icons.flag_rounded, color: Colors.white, size: 26),
            const SizedBox(width: 8),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('${tagalog ? 'ANTAS' : 'LEVEL'} $_selectedLevel',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 19)),
                  Text(_rushTitle(_selectedLevel, tagalog),
                      style: const TextStyle(color: Colors.white70)),
                ])),
            Text(
                _selectedLevel == 1
                    ? '🔵'
                    : _selectedLevel == 2
                        ? '🟢'
                        : '🟣',
                style: const TextStyle(fontSize: 25)),
          ]),
        ),
        const SizedBox(height: 12),
        AppCard(
          color: _level.color.withValues(alpha: .1),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.track_changes_rounded, color: _level.color),
              const SizedBox(width: 7),
              Text(l10n(context, 'CHALLENGE', 'HAMON'),
                  style: const TextStyle(fontWeight: FontWeight.bold))
            ]),
            const SizedBox(height: 5),
            Text(
                '${_levelQuestion(_selectedLevel)} ${fmt(_level.initialVelocity)} m/s → ${fmt(_level.targetVelocity)} m/s',
                style: TextStyle(color: subText(context))),
            const SizedBox(height: 4),
            Text('Time limit: ${_level.timeLimit} seconds',
                style: TextStyle(color: subText(context), fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 10),
        Row(children: [
          _RushStat(
              label: l10n(context, 'TIME LEFT', 'NATITIRANG ORAS'),
              value: '$remaining s'),
          _RushStat(
              label: l10n(context, 'START', 'SIMULA'),
              value: '${fmt(_level.initialVelocity)} m/s'),
          _RushStat(
              label: l10n(context, 'TARGET', 'TARGET'),
              value: '${fmt(_level.targetVelocity)} m/s'),
        ]),
        const SizedBox(height: 10),
        _calculationPanel(context),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final p = AppScope.of(context).animation
                ? (_elapsed / _level.timeLimit).clamp(0.0, 1.0)
                : 0.0;
            final left = 8 + (constraints.maxWidth - 104) * p;
            return Container(
              height: 126,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xff91d2f3), Color(0xffd9f0ff)])),
              child: Stack(children: [
                const Positioned.fill(
                    child: CustomPaint(painter: _RushCityPainter())),
                Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 38,
                    child: Container(color: const Color(0xff394454))),
                Positioned(
                    left: 0,
                    right: 0,
                    bottom: 17,
                    height: 3,
                    child: Container(color: Colors.white70)),
                Positioned(
                    left: left,
                    bottom: 22,
                    child: VehicleWidget(
                        type: VehicleType.autoRickshaw,
                        width: 96,
                        spin: p * 16)),
                Positioned(
                    top: 8,
                    right: 8,
                    child: Text('${fmt(liveVelocity)} m/s',
                        style: const TextStyle(fontWeight: FontWeight.bold))),
              ]),
            );
          },
        ),
        const SizedBox(height: 10),
        AppCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                l10n(
                    context, 'ACCELERATION CONTROL', 'KONTROL NG AKSELERASYON'),
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('${_rushNumber(_acceleration)} m/s²',
                style: TextStyle(
                    color: _level.color,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            Slider(
              value: _acceleration.clamp(-5.0, 5.0).toDouble(),
              min: -5,
              max: 5,
              divisions: 1000,
              onChanged: (value) => setState(() {
                _acceleration = value;
                _won = null;
                if (_running) {
                  _hint = 'Acceleration changed to ${fmt(value)} m/s².';
                }
              }),
            ),
            Text(
                l10n(
                    context,
                    'Current: ${fmt(liveVelocity)} m/s   •   Target: ${fmt(_level.targetVelocity)} m/s   •   Score: $_runScore',
                    'Kasalukuyan: ${fmt(liveVelocity)} m/s   •   Target: ${fmt(_level.targetVelocity)} m/s   •   Puntos: $_runScore'),
                style: TextStyle(color: subText(context))),
            const SizedBox(height: 6),
            Text(
                'Predicted after ${_level.timeLimit} s: ${fmt(estimatedFinal)} m/s',
                style: TextStyle(color: subText(context))),
          ]),
        ),
        if (_won != null) ...[
          const SizedBox(height: 10),
          AppCard(
            color: (_won! ? C.green : C.orange).withValues(alpha: .15),
            child: Text(
                _won!
                    ? l10n(
                        context,
                        _selectedLevel == 3
                            ? 'TARGET REACHED! Acceleration Master! +10 points'
                            : 'TARGET REACHED! +10 points',
                        _selectedLevel == 3
                            ? 'NAABOT ANG TARGET! Acceleration Master! +10 puntos'
                            : 'NAABOT ANG TARGET! +10 puntos')
                    : l10n(
                        context,
                        "TIME'S UP! Final speed ${fmt(_velocity)} m/s of ${fmt(_level.targetVelocity)} m/s. Review the formula and retry.",
                        'UBOS NA ANG ORAS! Huling bilis: ${fmt(_velocity)} m/s sa target na ${fmt(_level.targetVelocity)} m/s. Balikan ang pormula at subukan muli.'),
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _won! ? C.green : C.orange)),
          ),
        ],
        const SizedBox(height: 10),
        Text(_hint, style: TextStyle(color: subText(context))),
      ],
    );
  }
}

class _RushHero extends StatelessWidget {
  final Animation<double> animation;
  final String progress;
  final String subtitle;
  final VoidCallback onGear;
  final VoidCallback onBack;
  const _RushHero(
      {required this.animation,
      required this.progress,
      required this.subtitle,
      required this.onGear,
      required this.onBack});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 300,
        child: Stack(children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF3FA9DE), Color(0xFFAEDFF8)]),
              ),
            ),
          ),
          const Positioned.fill(
              child: CustomPaint(painter: _RushCloudPainter())),
          const Positioned(
              left: 0,
              right: 0,
              bottom: 52,
              height: 120,
              child: CustomPaint(painter: _RushCityPainter())),
          const Positioned(
              left: 0,
              right: 0,
              bottom: 44,
              height: 20,
              child: ColoredBox(color: Color(0xFF5FBF52))),
          const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 54,
              child: ColoredBox(color: Color(0xFF3C4657))),
          const Positioned(
              left: 0,
              right: 0,
              bottom: 26,
              height: 3,
              child: ColoredBox(color: Color(0xCCFFFFFF))),
          Positioned(
            left: 8,
            right: 8,
            bottom: 6,
            height: 66,
            child: AnimatedBuilder(
              animation: animation,
              builder: (context, _) => Align(
                alignment: Alignment(-1 + 2 * animation.value, 1),
                child: const VehicleWidget(
                    type: VehicleType.autoRickshaw, width: 84, spin: 4),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: Row(children: [
                  _RushRoundButton(
                      icon: Icons.arrow_back_rounded, onTap: onBack),
                  const SizedBox(width: 8),
                  _RushRoundButton(icon: Icons.settings_rounded, onTap: onGear),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: C.navy.withValues(alpha: .92),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFF35E7FF), width: 1.2),
                    ),
                    child: Row(children: [
                      const Icon(Icons.emoji_events_rounded,
                          color: C.yellow, size: 20),
                      const SizedBox(width: 6),
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                                l10n(context, 'YOUR PROGRESS',
                                    'IYONG PAG-UNLAD'),
                                style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 7.5,
                                    letterSpacing: .3,
                                    fontWeight: FontWeight.w800)),
                            Text(progress,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    height: 1.1,
                                    fontWeight: FontWeight.w900)),
                          ]),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
          Positioned(
            top: 78,
            left: 16,
            right: 16,
            child: Column(children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF7B4DDB),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white70, width: 1.2),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.star_rounded, color: C.yellow, size: 14),
                  const SizedBox(width: 4),
                  Text(l10n(context, 'CHALLENGE', 'HAMON'),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w900)),
                ]),
              ),
              const SizedBox(height: 6),
              const _RushOutlineText('ACCELERATION',
                  fontSize: 30, color: Colors.white, stroke: Color(0xFF123E8C)),
              const _RushOutlineText('RUSH',
                  fontSize: 42, color: C.yellow, stroke: Color(0xFF123E8C)),
              const SizedBox(height: 7),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: C.navy.withValues(alpha: .88),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800)),
              ),
            ]),
          ),
        ]),
      );
}

class _RushRoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RushRoundButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white.withValues(alpha: .9),
        shape: const CircleBorder(),
        elevation: 2,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, size: 21, color: C.navy),
          ),
        ),
      );
}

class _RushOutlineText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color color;
  final Color stroke;
  const _RushOutlineText(this.text,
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

class _RushLevelPill extends StatelessWidget {
  final int number;
  final _RushLevel level;
  final String title;
  final bool unlocked;
  final bool expanded;
  final VoidCallback onTap;
  const _RushLevelPill(
      {required this.number,
      required this.level,
      required this.title,
      required this.unlocked,
      required this.expanded,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = unlocked ? level.color : const Color(0xFF6E7B8B);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
                colors: [color, Color.lerp(color, Colors.white, .2)!]),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                  color: color.withValues(alpha: .35),
                  blurRadius: 10,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Row(children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
              child: Text('$number',
                  style: TextStyle(
                      color: color, fontSize: 17, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n(context, 'LEVEL $number', 'ANTAS $number'),
                        style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 9.5,
                            letterSpacing: .9,
                            fontWeight: FontWeight.w900)),
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            height: 1.15,
                            fontWeight: FontWeight.w900)),
                  ]),
            ),
            Icon(
                unlocked
                    ? (expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded)
                    : Icons.lock_rounded,
                color: Colors.white,
                size: 24),
          ]),
        ),
      ),
    );
  }
}

class _RushLevelSection extends StatelessWidget {
  final int number;
  final _RushLevel level;
  final String title;
  final String description;
  final String question;
  final bool unlocked;
  final bool completed;
  final VoidCallback onStart;
  const _RushLevelSection(
      {required this.number,
      required this.level,
      required this.title,
      required this.description,
      required this.question,
      required this.unlocked,
      required this.completed,
      required this.onStart});

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    final color = level.color;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: dark ? C.navy : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: .55), width: 2),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: .08),
              blurRadius: 12,
              offset: const Offset(0, 5)),
        ],
      ),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: [color, Color.lerp(color, Colors.black, .18)!]),
          ),
          child: Row(children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
              child: Text('$number',
                  style: TextStyle(
                      color: color, fontSize: 15, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n(context, 'LEVEL $number', 'ANTAS $number'),
                        style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 9.5,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w900)),
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            height: 1.15,
                            fontWeight: FontWeight.w900)),
                  ]),
            ),
            for (var s = 0; s < 3; s++)
              Icon(completed ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: completed ? C.yellow : Colors.white70, size: 16),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _RushMiniScene(level: level),
            const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                    color: color.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(Icons.flag_rounded, color: color, size: 16),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n(context, 'CHALLENGE', 'HAMON').toUpperCase(),
                          style: TextStyle(
                              color: color,
                              fontSize: 10.5,
                              letterSpacing: .8,
                              fontWeight: FontWeight.w900)),
                      const SizedBox(height: 1),
                      Text(description,
                          style: TextStyle(
                              fontSize: 12.5,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                              color: dark ? Colors.white : C.navy)),
                    ]),
              ),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              _RushInfoTile(
                  label: l10n(context, 'TOTAL TIME', 'KABUUANG ORAS'),
                  value: '${level.timeLimit} s',
                  color: color),
              const SizedBox(width: 8),
              _RushInfoTile(
                  label: l10n(context, 'STARS', 'MGA BITUIN'),
                  value: completed ? '3/3' : '0/3',
                  color: color),
              const SizedBox(width: 8),
              _RushInfoTile(
                  label: l10n(context, 'CONTROL', 'KONTROL'),
                  value: '1–5',
                  color: color),
            ]),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                  color: C.yellow.withValues(alpha: dark ? .12 : .2),
                  borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                const Icon(Icons.help_rounded, size: 17, color: C.orange),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(question,
                      style: const TextStyle(
                          fontSize: 11.5, fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: unlocked ? onStart : null,
                icon: Icon(
                    unlocked ? Icons.play_arrow_rounded : Icons.lock_rounded,
                    size: 20),
                label: Text(
                    unlocked
                        ? l10n(context, 'START LEVEL $number',
                            'SIMULAN ANG ANTAS $number')
                        : l10n(context, 'FINISH LEVEL ${number - 1} FIRST',
                            'TAPUSIN MUNA ANG ANTAS ${number - 1}'),
                    style: const TextStyle(
                        fontSize: 13,
                        letterSpacing: .4,
                        fontWeight: FontWeight.w900)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: unlocked ? color : null,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFF9AA6B4),
                  disabledForegroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _RushMiniScene extends StatelessWidget {
  final _RushLevel level;
  const _RushMiniScene({required this.level});

  @override
  Widget build(BuildContext context) => Container(
        height: 108,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: level.color.withValues(alpha: .35)),
          gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF8FD4F2), Color(0xFFD9F0FF)]),
        ),
        child: Stack(children: [
          const Positioned.fill(
              child: CustomPaint(painter: _RushCityPainter())),
          const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 28,
              child: ColoredBox(color: Color(0xFF3C4657))),
          const Positioned(
              left: 0,
              right: 0,
              bottom: 22,
              height: 2.5,
              child: ColoredBox(color: Color(0xCCFFFFFF))),
          const Positioned(
            bottom: 2,
            left: 12,
            child: VehicleWidget(
                type: VehicleType.autoRickshaw, width: 74, spin: 3),
          ),
          Positioned(
            top: 8,
            right: 8,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              _RushSpeedChip(
                  label: 'TARGET',
                  value: '${fmt(level.targetVelocity)} m/s',
                  color: C.green),
              const SizedBox(height: 4),
              _RushSpeedChip(
                  label: 'START',
                  value: '${fmt(level.initialVelocity)} m/s',
                  color: level.color),
            ]),
          ),
        ]),
      );
}

class _RushSpeedChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _RushSpeedChip(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: C.navy.withValues(alpha: .88),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color, width: 1.2),
        ),
        child: Text('$label  $value',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w800)),
      );
}

class _RushInfoTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _RushInfoTile(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
              color: color.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(9)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 8,
                    letterSpacing: .3,
                    fontWeight: FontWeight.w800,
                    color: subText(context))),
            const SizedBox(height: 2),
            Text(value,
                style: const TextStyle(
                    fontSize: 12.5, fontWeight: FontWeight.w900)),
          ]),
        ),
      );
}

class _RushCloudPainter extends CustomPainter {
  const _RushCloudPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: .92);
    void cloud(double cx, double cy, double w) {
      canvas.drawCircle(Offset(cx, cy), w * .3, paint);
      canvas.drawCircle(Offset(cx + w * .26, cy - w * .12), w * .26, paint);
      canvas.drawCircle(Offset(cx + w * .5, cy), w * .22, paint);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(cx - w * .3, cy, w * .95, w * .24),
              Radius.circular(w * .12)),
          paint);
    }

    cloud(size.width * .2, 46, 54);
    cloud(size.width * .66, 70, 44);
    cloud(size.width * .9, 30, 58);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RushStat extends StatelessWidget {
  final String label;
  final String value;
  const _RushStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: cardColor(context),
              borderRadius: BorderRadius.circular(10)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 9, color: subText(context))),
            const SizedBox(height: 3),
            Text(value,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ]),
        ),
      );
}

String _rushSubtitleTl(int level) => switch (level) {
      1 => 'Paandarin ang bao-bao mula sa paghinto.',
      2 => 'Abutin ang target mula sa umaandar nang sasakyan.',
      _ => 'Pumili ng tiyak na akselerasyon upang maabot ang target.',
    };

String _rushTitle(int level, bool tagalog) => !tagalog
    ? _rushLevels[level - 1].title
    : switch (level) {
        1 => 'Pagsisimula ng Galaw',
        2 => 'Pagbabago ng Bilis',
        _ => 'Dalubhasa sa Akselerasyon',
      };

class _RushCityPainter extends CustomPainter {
  const _RushCityPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    paint.color = const Color(0x22355f83);
    canvas.drawCircle(Offset(size.width * .84, size.height * .23), 19, paint);
    final buildings = <Rect>[
      Rect.fromLTWH(size.width * .02, size.height * .31, 27, size.height * .37),
      Rect.fromLTWH(size.width * .14, size.height * .18, 34, size.height * .5),
      Rect.fromLTWH(size.width * .30, size.height * .34, 25, size.height * .34),
      Rect.fromLTWH(size.width * .47, size.height * .12, 37, size.height * .56),
      Rect.fromLTWH(size.width * .66, size.height * .29, 27, size.height * .39),
      Rect.fromLTWH(size.width * .81, size.height * .17, 31, size.height * .51),
      Rect.fromLTWH(size.width * .93, size.height * .32, 27, size.height * .36),
    ];
    for (var i = 0; i < buildings.length; i++) {
      paint.color =
          i.isEven ? const Color(0xff8bc8e8) : const Color(0xff73b9dc);
      canvas.drawRRect(
          RRect.fromRectAndRadius(buildings[i], const Radius.circular(3)),
          paint);
      paint.color = const Color(0xffe8f7ff);
      final rect = buildings[i];
      for (double x = rect.left + 6; x < rect.right - 3; x += 10) {
        for (double y = rect.top + 8; y < rect.bottom - 4; y += 12) {
          canvas.drawRect(Rect.fromLTWH(x, y, 3, 4), paint);
        }
      }
    }
    paint.color = const Color(0xff4eaf68);
    canvas.drawRect(
        Rect.fromLTWH(0, size.height * .67, size.width, size.height * .08),
        paint);
    paint.color = const Color(0xff293746);
    canvas.drawRect(
        Rect.fromLTWH(0, size.height * .75, size.width, size.height * .25),
        paint);
    paint.color = const Color(0xffffde63);
    for (double x = 0; x < size.width; x += 42) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, size.height * .88, 22, 3),
              const Radius.circular(2)),
          paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Session 2 quiz — game-show poster style: intro screen, timed questions with
/// instant CORRECT! feedback, category gauge badge and a completed scoreboard.
class SessionTwoQuizScreen extends StatefulWidget {
  final bool finalQuiz;
  const SessionTwoQuizScreen({super.key, this.finalQuiz = false});

  @override
  State<SessionTwoQuizScreen> createState() => _SessionTwoQuizScreenState();
}

class _SessionTwoQuizScreenState extends State<SessionTwoQuizScreen>
    with SingleTickerProviderStateMixin {
  static const List<String> _categories = [
    'SPEED',
    'VELOCITY',
    'VELOCITY',
    'VELOCITY',
    'DIRECTION',
  ];

  late final List<Quiz> _questions;
  late final AnimationController _road;
  Timer? _timer;
  bool _playing = false;
  bool _finished = false;
  int _index = 0;
  int _seconds = 30;
  int _lap = 0;
  List<int?> _picks = <int?>[];
  final List<int> _wrong = <int>[];

  Quiz get _current => _questions[_index];

  bool get _dark => isDark(context);
  Color get _txt => _dark ? Colors.white : C.navy;

  @override
  void initState() {
    super.initState();
    _questions = sessionQuizzes[2]!.take(5).toList();
    _road =
        AnimationController(vsync: this, duration: const Duration(seconds: 4));
    _road.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _lap++);
        _road.forward(from: 0);
      }
    });
    _road.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppScope.of(context).animation) {
      if (!_road.isAnimating) _road.forward(from: 0);
    } else {
      _road.stop();
      _road.value = .55;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _road.dispose();
    super.dispose();
  }

  int get _score {
    var score = 0;
    for (var i = 0; i < _questions.length; i++) {
      if (_picks[i] == _questions[i].answer) score++;
    }
    return score;
  }

  void _start() {
    setState(() {
      _playing = true;
      _finished = false;
      _index = 0;
      _picks = List<int?>.filled(_questions.length, null);
      _wrong.clear();
    });
    _armTimer();
  }

  void _armTimer() {
    _timer?.cancel();
    _seconds = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_playing || _finished || _picks[_index] != null) {
        timer.cancel();
        return;
      }
      if (_seconds <= 1) {
        timer.cancel();
        setState(() {
          _seconds = 0;
          _picks[_index] = -1; // time's up — counts as a miss
          _wrong.add(_questions[_index].lessonId);
        });
        return;
      }
      setState(() => _seconds--);
    });
  }

  void _choose(int option) {
    if (_picks[_index] != null || _finished) return;
    AppScope.of(context).click();
    _timer?.cancel();
    final question = _current;
    AppScope.of(context).recordAttempt(
        lessonId: question.lessonId,
        correct: option == question.answer,
        source: 'quiz');
    setState(() {
      _picks[_index] = option;
      if (option != question.answer) _wrong.add(question.lessonId);
    });
  }

  void _next() {
    if (_index == _questions.length - 1) {
      _timer?.cancel();
      final s = AppScope.of(context);
      s.recordChallenge(_score, total: _questions.length, sessionId: 2);
      if (widget.finalQuiz) {
        s.completeLesson(2);
        go(
          context,
          ResultScreen(
            score: _score,
            total: _questions.length,
            wrong: List<int>.of(_wrong),
            sessionId: 2,
            stageTitle: 'Quiz',
          ),
        );
        return;
      }
      setState(() {
        _finished = true;
        _playing = false;
      });
      return;
    }
    setState(() => _index++);
    _armTimer();
  }

  void _back() {
    if (_index == 0) return;
    setState(() => _index--);
    _armTimer();
  }

  void _newTrials() => setState(() {
        _playing = false;
        _finished = false;
        _timer?.cancel();
      });

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    final q = _questions[_index];
    final pick = _picks.isNotEmpty ? _picks[_index] : null;
    return Scaffold(
      appBar: AppBar(
          actions: const [SessionHomeButton()],
          title: Text(l10n(context, 'Session 2', 'Sesyon 2'))),
      bottomNavigationBar: SessionPageNavigationBar(
        sessionId: 2,
        currentPage:
            widget.finalQuiz ? SessionPage.quiz : SessionPage.challenge,
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF063F9B),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(children: [
            _header(tagalog),
            Expanded(
              child: _playing
                  ? _questionBody(context, q, pick, tagalog)
                  : _finished
                      ? _completeBody(context, tagalog)
                      : _introBody(context, tagalog),
            ),
            if (_playing) _roadStrip(),
          ]),
        ),
      ),
    );
  }

  Widget _header(bool tagalog) {
    if (!_playing) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      child: Row(children: [
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(9)),
          child: Text(
              l10n(context, 'Question ${_index + 1} of ${_questions.length}',
                  'Tanong ${_index + 1} sa ${_questions.length}'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900)),
        ),
        const SizedBox(width: 8),
        _timeChip(),
      ]),
    );
  }

  Widget _timeChip() {
    final out = _seconds <= 10;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: out
            ? const Color(0xFFFFE0E2)
            : _dark
                ? const Color(0xFF223052)
                : Colors.white,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(children: [
        Text('TIME',
            style: TextStyle(
                color: out
                    ? const Color(0xFFD9333F)
                    : _dark
                        ? Colors.white
                        : C.navy,
                fontSize: 10,
                fontWeight: FontWeight.w900)),
        const SizedBox(width: 5),
        Text('0:${_seconds.toString().padLeft(2, '0')}',
            style: TextStyle(
                color: out
                    ? const Color(0xFFD9333F)
                    : _dark
                        ? Colors.white
                        : C.navy,
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                fontFeatures: const [FontFeature.tabularFigures()])),
      ]),
    );
  }

  Widget _introBody(BuildContext context, bool tagalog) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const SizedBox(height: 6),
      ChallengeIntroCard(
        title: l10n(context, 'QUIZ: Test Your Understanding',
            'QUIZ: Subukan ang Iyong Pag-unawa'),
        description: l10n(
            context,
            'Answer 5 multiple-choice questions correctly. Get 10 points for every correct answer and get instant feedback!',
            'Sagutin nang tama ang 5 na multiple-choice na tanong. May 10 puntos sa bawat tamang sagot at agarang pabalik!'),
        startLabel: l10n(context, 'START QUIZ!', 'SIMULAN ANG QUIZ!'),
        onStart: _start,
        stats: [
          l10n(context, '5 QUESTIONS', 'MGA TANONG'),
          l10n(context, '30 SEC EACH', '30 SEGUNDO'),
          l10n(context, '+10 PTS', '+10 PUNTOS'),
        ],
      ),
    ]);
  }

  Widget _questionBody(BuildContext context, Quiz q, int? pick, bool tagalog) {
    final answered = pick != null;
    final correct = pick == q.answer;
    return ListView(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: cardColor(context),
                borderRadius: BorderRadius.circular(18)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(
                            width: 4,
                            height: 14,
                            color: C.blue,
                            margin: const EdgeInsets.only(right: 7)),
                        Text(
                            l10n(
                                context,
                                'QUESTION ${_index + 1} OF ${_questions.length}',
                                'TANONG ${_index + 1} SA ${_questions.length}'),
                            style: const TextStyle(
                                color: C.blue,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: .5)),
                      ]),
                      const SizedBox(height: 7),
                      Text(q.questionFor(tagalog),
                          style: TextStyle(
                              color: _txt,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              height: 1.35)),
                    ]),
              ),
              const SizedBox(width: 10),
              _QuizGauge(label: _categories[_index]),
            ]),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < q.options.length; i++) ...[
            _answerButton(q, i, tagalog),
            const SizedBox(height: 9),
          ],
          if (answered) ...[
            const SizedBox(height: 3),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                  color: correct
                      ? const Color(0xFFDDF5E5)
                      : const Color(0xFFFFE0E2),
                  borderRadius: BorderRadius.circular(14)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(
                          correct
                              ? Icons.check_circle_rounded
                              : pick == -1
                                  ? Icons.timer_rounded
                                  : Icons.cancel_rounded,
                          color: correct ? C.green : C.red,
                          size: 21),
                      const SizedBox(width: 7),
                      Text(
                          correct
                              ? l10n(context, 'CORRECT!', 'TAMA!')
                              : pick == -1
                                  ? l10n(context, "TIME'S UP!",
                                      'UBOS NA ANG ORAS!')
                                  : l10n(context, 'WRONG', 'MALI!'),
                          style: TextStyle(
                              color: correct
                                  ? const Color(0xFF1B7A4B)
                                  : const Color(0xFFD9333F),
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900)),
                      const Spacer(),
                      if (correct)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                              color: C.green,
                              borderRadius: BorderRadius.circular(8)),
                          child: Text(l10n(context, '+10 POINTS', '+10 PUNTOS'),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900)),
                        ),
                    ]),
                    const SizedBox(height: 7),
                    Text(q.whyFor(tagalog),
                        style: TextStyle(
                            color: Colors.grey.shade800,
                            fontSize: 13,
                            height: 1.4)),
                  ]),
            ),
            const SizedBox(height: 12),
            Row(children: [
              if (_index > 0)
                FilledButton(
                  onPressed: _back,
                  style: FilledButton.styleFrom(
                      backgroundColor: C.navy,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  child: Text(l10n(context, 'BACK', 'BALIK'),
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, fontSize: 13)),
                ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .16),
                    borderRadius: BorderRadius.circular(10)),
                child: Text(
                    l10n(
                        context, '${_score * 10} PTS', '${_score * 10} PUNTOS'),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _next,
                style: FilledButton.styleFrom(
                    backgroundColor: C.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                child: Text(
                    l10n(
                        context,
                        _index == _questions.length - 1
                            ? 'FINISH QUIZ'
                            : 'NEXT QUESTION',
                        _index == _questions.length - 1
                            ? 'TAPUSIN ANG QUIZ'
                            : 'SUSUNOD NA TANONG'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, fontSize: 13)),
              ),
            ]),
          ],
        ]);
  }

  Widget _answerButton(Quiz q, int i, bool tagalog) {
    final pick = _picks[_index];
    final answered = pick != null;
    final isAnswer = i == q.answer;
    final isPick = pick == i;
    final bg = !answered
        ? const Color(0xFFFFC94B)
        : isAnswer
            ? const Color(0xFF7BC67E)
            : isPick
                ? const Color(0xFFEF6A6E)
                : const Color(0xFFFFC94B).withValues(alpha: .35);
    final fg = !answered
        ? C.navy
        : (isAnswer || isPick)
            ? Colors.white
            : C.navy.withValues(alpha: .55);
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: () => _choose(i),
        borderRadius: BorderRadius.circular(13),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: answered && (isAnswer || isPick)
                      ? Colors.white
                      : Colors.white.withValues(alpha: .8),
                  shape: BoxShape.circle),
              child: Text(String.fromCharCode(65 + i),
                  style: const TextStyle(
                      color: C.navy,
                      fontSize: 14,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(q.optionsFor(tagalog)[i],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: fg, fontSize: 14, fontWeight: FontWeight.w700)),
            ),
            if (answered && isAnswer)
              const Icon(Icons.check_rounded, color: Colors.white, size: 20),
            if (answered && isPick && !isAnswer)
              const Icon(Icons.close_rounded, color: Colors.white, size: 20),
          ]),
        ),
      ),
    );
  }

  Widget _roadStrip() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
      child: SizedBox(
        height: 92,
        child: AnimatedBuilder(
          animation: _road,
          builder: (context, _) {
            // Vehicles alternate every lap: bao-bao, bicycle, bus, …
            final turn = _lap % 3;
            return ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(children: [
                const Positioned.fill(
                    child: CustomPaint(painter: _QuizCityPainter())),
                Align(
                  alignment: Alignment(-1.4 + 2.8 * _road.value, .62),
                  child: VehicleWidget(
                      type: turn == 0
                          ? VehicleType.autoRickshaw
                          : turn == 1
                              ? VehicleType.bicycle
                              : VehicleType.bus,
                      width: turn == 0
                          ? 52
                          : turn == 1
                              ? 44
                              : 66,
                      spin: _road.value * 18),
                ),
              ]),
            );
          },
        ),
      ),
    );
  }

  Widget _completeBody(BuildContext context, bool tagalog) {
    final score = _score;
    final comment = score == _questions.length
        ? l10n(context, 'Excellent!', 'Napakahusay!')
        : score >= 3
            ? l10n(context, 'Great job!', 'Magaling!')
            : l10n(context, 'Keep practicing!', 'Magpatuloy sa pagsasanay!');
    return ListView(padding: const EdgeInsets.all(14), children: [
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: cardColor(context), borderRadius: BorderRadius.circular(20)),
        child: Column(children: [
          const Text('🏆', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 8),
          Text(l10n(context, 'Quiz Completed!', 'Tapos na ang Quiz!'),
              style: TextStyle(
                  color: _txt, fontSize: 23, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text('$score / ${_questions.length} · $comment',
              style: TextStyle(
                  color: subText(context),
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
                color: C.yellow.withValues(alpha: .2),
                borderRadius: BorderRadius.circular(10)),
            child: Text(
                l10n(context, '+${score * 10} PTS', '+${score * 10} PUNTOS'),
                style: TextStyle(
                    color: _txt, fontSize: 14, fontWeight: FontWeight.w900)),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n(context, 'Remember!', 'Tandaan!'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          for (final tip in [
            (
              l10n(context, 'Speed = how fast, no direction.',
                  'Bilis = kung gaano kabilis, walang direksyon.'),
              Icons.speed_rounded
            ),
            (
              l10n(context, 'Velocity = speed plus direction.',
                  'Belosidad = bilis + direksyon.'),
              Icons.explore_rounded
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(children: [
                Icon(tip.$2, color: const Color(0xFF9BE8A8), size: 19),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(tip.$1,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600))),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 14),
      SizedBox(
        height: 50,
        child: FilledButton(
          onPressed: _newTrials,
          style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF6C445),
              foregroundColor: C.navy,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14))),
          child: Text(l10n(context, 'NEW TRIALS', 'BAGONG SUBOK'),
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
        ),
      ),
      const SizedBox(height: 10),
      BigButton(l10n(context, 'NEXT: SESSION QUIZ', 'SUSUNOD: PAGSUSULIT'),
          color: C.orange,
          onTap: () => go(
              context,
              const IndividualChallengeScreen(
                  sessionId: 2, stageTitle: 'Quiz'))),
    ]);
  }
}

/// Round gauge badge showing the question's topic, like the poster.
class _QuizGauge extends StatelessWidget {
  static const double _needleTurn = .62;
  final String label;
  const _QuizGauge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
          color: const Color(0xFFF3F8FF),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFB9C6DE), width: 1.5)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        SizedBox(
          width: 34,
          height: 24,
          child: CustomPaint(
              painter: _GaugePainter(turn: _needleTurn),
              child: const SizedBox.expand()),
        ),
        const SizedBox(height: 2),
        Text(label,
            maxLines: 1,
            style: const TextStyle(
                color: C.navy,
                fontSize: 6.8,
                fontWeight: FontWeight.w900,
                letterSpacing: .2)),
      ]),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double turn;
  _GaugePainter({required this.turn});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .78);
    final radius = size.width * .40;
    const start = math.pi + .1;
    const sweep = math.pi + .35;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFD9E3F2);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start,
        sweep, false, track);
    final value = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFF08A3C);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start,
        sweep * turn, false, value);
    final needle = Paint()
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFD9333F);
    final angle = start + sweep * turn;
    canvas.drawLine(
        center,
        Offset(center.dx + radius * .82 * math.cos(angle),
            center.dy + radius * .82 * math.sin(angle)),
        needle);
    canvas.drawCircle(center, 3.2, Paint()..color = const Color(0xFF0B1F4B));
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) =>
      oldDelegate.turn != turn;
}

/// Session 2 quiz stop: the rush city scene with soft clouds above.
class _QuizCityPainter extends _RushCityPainter {
  const _QuizCityPainter();

  void _cloud(Canvas canvas, Offset c, double s, Paint paint) {
    canvas.drawCircle(c, s, paint);
    canvas.drawCircle(Offset(c.dx - s * 1.15, c.dy + s * .4), s * .72, paint);
    canvas.drawCircle(Offset(c.dx + s * 1.1, c.dy + s * .35), s * .6, paint);
    canvas.drawCircle(Offset(c.dx + s * .25, c.dy - s * .6), s * .62, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    super.paint(canvas, size);
    final paint = Paint()..color = const Color(0xE6FFFFFF);
    _cloud(canvas, Offset(size.width * .15, size.height * .15),
        size.height * .10, paint);
    _cloud(canvas, Offset(size.width * .45, size.height * .10),
        size.height * .12, paint);
    _cloud(canvas, Offset(size.width * .68, size.height * .18),
        size.height * .09, paint);
    _cloud(canvas, Offset(size.width * .93, size.height * .11),
        size.height * .08, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Session 3 quiz — poster style: red number badges, force diagrams and a
/// 2×2 grid of lettered answer chips.
class SessionThreeQuizScreen extends StatefulWidget {
  final bool finalQuiz;
  const SessionThreeQuizScreen({super.key, this.finalQuiz = false});

  @override
  State<SessionThreeQuizScreen> createState() => _SessionThreeQuizScreenState();
}

class _SessionThreeQuizScreenState extends State<SessionThreeQuizScreen>
    with SingleTickerProviderStateMixin {
  late final List<Quiz> _questions;
  late final AnimationController _road;
  int _lap = 0;
  bool _playing = false;
  bool _finished = false;
  int _index = 0;
  List<int?> _picks = <int?>[];
  final List<int> _wrong = <int>[];

  Quiz get _current => _questions[_index];

  bool get _dark => isDark(context);
  Color get _txt => _dark ? Colors.white : C.navy;

  @override
  void initState() {
    super.initState();
    _questions = sessionQuizzes[3]!.take(5).toList();
    _road =
        AnimationController(vsync: this, duration: const Duration(seconds: 4));
    _road.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _lap++);
        _road.forward(from: 0);
      }
    });
    _road.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppScope.of(context).animation) {
      if (!_road.isAnimating) _road.forward(from: 0);
    } else {
      _road.stop();
      _road.value = .55;
    }
  }

  @override
  void dispose() {
    _road.dispose();
    super.dispose();
  }

  int get _score {
    var score = 0;
    for (var i = 0; i < _questions.length; i++) {
      if (_picks[i] == _questions[i].answer) score++;
    }
    return score;
  }

  void _start() => setState(() {
        _playing = true;
        _finished = false;
        _index = 0;
        _picks = List<int?>.filled(_questions.length, null);
        _wrong.clear();
      });

  void _choose(int option) {
    if (_picks[_index] != null || _finished) return;
    AppScope.of(context).click();
    final question = _current;
    AppScope.of(context).recordAttempt(
        lessonId: question.lessonId,
        correct: option == question.answer,
        source: 'quiz');
    setState(() {
      _picks[_index] = option;
      if (option != question.answer) _wrong.add(question.lessonId);
    });
  }

  void _next() {
    if (_index == _questions.length - 1) {
      final s = AppScope.of(context);
      s.recordChallenge(_score, total: _questions.length, sessionId: 3);
      if (widget.finalQuiz) {
        s.completeLesson(3);
        go(
          context,
          ResultScreen(
            score: _score,
            total: _questions.length,
            wrong: List<int>.of(_wrong),
            sessionId: 3,
            stageTitle: 'Quiz',
          ),
        );
        return;
      }
      setState(() {
        _finished = true;
        _playing = false;
      });
      return;
    }
    setState(() => _index++);
  }

  void _back() {
    if (_index == 0) return;
    setState(() => _index--);
  }

  void _newTrials() => setState(() {
        _playing = false;
        _finished = false;
      });

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    return Scaffold(
      appBar: AppBar(
          actions: const [SessionHomeButton()],
          title: Text(l10n(context, 'Session 3 Quiz', 'Quiz Sesyon 3'))),
      bottomNavigationBar: SessionPageNavigationBar(
        sessionId: 3,
        currentPage:
            widget.finalQuiz ? SessionPage.quiz : SessionPage.challenge,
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
                  ? _questionBody(context, tagalog)
                  : _finished
                      ? _completeBody(context, tagalog)
                      : _introBody(context, tagalog),
            ),
            if (_playing) _roadStrip(),
          ]),
        ),
      ),
    );
  }

  Widget _introBody(BuildContext context, bool tagalog) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const SizedBox(height: 4),
      ChallengeIntroCard(
        title: l10n(context, 'QUIZ: Net Force Causes Acceleration',
            'QUIZ: Ang Netong Puwersa at Nagdudulot ng Akselerasyon'),
        description: l10n(
            context,
            'Choose the best answer. Get 10 points for every correct answer and get instant feedback!',
            'Piliin ang pinakamahusay na sagot. May 10 puntos sa bawat tamang sagot at agarang pabalik!'),
        startLabel: l10n(context, 'START QUIZ!', 'SIMULAN ANG QUIZ!'),
        onStart: _start,
        stats: [
          l10n(context, '5 QUESTIONS', 'MGA TANONG'),
          l10n(context, 'MULTIPLE CHOICE', 'PILING SAGOT'),
          l10n(context, '+10 PTS', '+10 PUNTOS'),
        ],
      ),
    ]);
  }

  Widget _questionBody(BuildContext context, bool tagalog) {
    final q = _current;
    final pick = _picks[_index];
    final answered = pick != null;
    final correct = pick == q.answer;
    return ListView(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
        children: [
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
                color: cardColor(context),
                borderRadius: BorderRadius.circular(18)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                      color: Color(0xFFE23B3B), shape: BoxShape.circle),
                  child: Text('${_index + 1}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(q.questionFor(tagalog),
                      style: TextStyle(
                          color: _txt,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          height: 1.3)),
                ),
              ]),
              const SizedBox(height: 10),
              _illustration(context, _index),
            ]),
          ),
          const SizedBox(height: 12),
          for (var row = 0; row < 2; row++) ...[
            Row(children: [
              Expanded(child: _chip(q, row * 2, tagalog)),
              const SizedBox(width: 9),
              Expanded(child: _chip(q, row * 2 + 1, tagalog)),
            ]),
            const SizedBox(height: 9),
          ],
          if (answered) ...[
            const SizedBox(height: 3),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                  color: correct
                      ? const Color(0xFFDDF5E5)
                      : const Color(0xFFFFE0E2),
                  borderRadius: BorderRadius.circular(14)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(
                          correct
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          color: correct ? C.green : C.red,
                          size: 21),
                      const SizedBox(width: 7),
                      Text(
                          correct
                              ? l10n(context, 'CORRECT!', 'TAMA!')
                              : l10n(context, 'WRONG', 'MALI!'),
                          style: TextStyle(
                              color: correct
                                  ? const Color(0xFF1B7A4B)
                                  : const Color(0xFFD9333F),
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900)),
                      const Spacer(),
                      if (correct)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                              color: C.green,
                              borderRadius: BorderRadius.circular(8)),
                          child: Text(l10n(context, '+10 POINTS', '+10 PUNTOS'),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900)),
                        ),
                    ]),
                    const SizedBox(height: 7),
                    Text(q.whyFor(tagalog),
                        style: TextStyle(
                            color: Colors.grey.shade800,
                            fontSize: 13,
                            height: 1.4)),
                  ]),
            ),
            const SizedBox(height: 12),
            Row(children: [
              if (_index > 0)
                FilledButton(
                  onPressed: _back,
                  style: FilledButton.styleFrom(
                      backgroundColor: C.navy,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  child: Text(l10n(context, 'BACK', 'BALIK'),
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, fontSize: 13)),
                ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(
                    color: _dark
                        ? Colors.white.withValues(alpha: .12)
                        : Colors.white.withValues(alpha: .55),
                    borderRadius: BorderRadius.circular(10)),
                child: Text(
                    l10n(
                        context, '${_score * 10} PTS', '${_score * 10} PUNTOS'),
                    style: TextStyle(
                        color: _txt,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _next,
                style: FilledButton.styleFrom(
                    backgroundColor: C.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                child: Text(
                    l10n(
                        context,
                        _index == _questions.length - 1
                            ? 'FINISH QUIZ'
                            : 'NEXT QUESTION',
                        _index == _questions.length - 1
                            ? 'TAPUSIN ANG QUIZ'
                            : 'SUSUNOD NA TANONG'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, fontSize: 13)),
              ),
            ]),
          ],
        ]);
  }

  Widget _chip(Quiz q, int i, bool tagalog) {
    final pick = _picks[_index];
    final answered = pick != null;
    final isAnswer = i == q.answer;
    final isPick = pick == i;
    final bg = !answered
        ? const Color(0xFFFFC94B)
        : isAnswer
            ? const Color(0xFF7BC67E)
            : isPick
                ? const Color(0xFFEF6A6E)
                : const Color(0xFFFFC94B).withValues(alpha: .4);
    final fg = !answered
        ? C.navy
        : (isAnswer || isPick)
            ? Colors.white
            : C.navy.withValues(alpha: .55);
    final badge = const [C.red, C.orange, C.green, C.blue][i];
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _choose(i),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 86,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: badge, shape: BoxShape.circle),
              child: Text(String.fromCharCode(65 + i),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(q.optionsFor(tagalog)[i],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: fg, fontSize: 15, fontWeight: FontWeight.w800)),
            ),
            if (answered && isAnswer)
              const Icon(Icons.check_rounded, color: Colors.white, size: 22),
            if (answered && isPick && !isAnswer)
              const Icon(Icons.close_rounded, color: Colors.white, size: 22),
          ]),
        ),
      ),
    );
  }

  Widget _illustration(BuildContext context, int i) {
    Widget force(String label, {required bool left}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
              color: const Color(0xFFD9333F),
              borderRadius: BorderRadius.circular(8)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(left ? Icons.west_rounded : Icons.east_rounded,
                color: Colors.white, size: 15),
            const SizedBox(width: 3),
            Text(label,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900)),
          ]),
        );
    Widget crate() => Container(
          width: 46,
          height: 38,
          decoration: BoxDecoration(
              color: const Color(0xFFC0894D),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: const Color(0xFF8A5A2B), width: 1.5)),
          child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                    width: 30,
                    height: 2.5,
                    child: ColoredBox(color: Color(0xFF8A5A2B))),
                SizedBox(height: 4),
                SizedBox(
                    width: 30,
                    height: 2.5,
                    child: ColoredBox(color: Color(0xFF8A5A2B))),
              ]),
        );
    Widget cart(Color color) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 62,
                height: 22,
                decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(6),
                        topRight: Radius.circular(10),
                        bottomRight: Radius.circular(3),
                        bottomLeft: Radius.circular(3)))),
            Row(mainAxisSize: MainAxisSize.min, children: [
              const SizedBox(width: 10),
              Container(
                  width: 11,
                  height: 11,
                  decoration: const BoxDecoration(
                      color: Color(0xFF1B2432), shape: BoxShape.circle)),
              const SizedBox(width: 18),
              Container(
                  width: 11,
                  height: 11,
                  decoration: const BoxDecoration(
                      color: Color(0xFF1B2432), shape: BoxShape.circle)),
            ]),
          ],
        );
    Widget mass(String label) => Text(label,
        style: TextStyle(
            color: _dark ? const Color(0xFFD9E3F2) : C.navy,
            fontSize: 11,
            fontWeight: FontWeight.w800));
    Widget carMini(String letter, String m, Color color) => Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: _dark ? const Color(0xFF171D33) : Colors.white,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                  color: _dark
                      ? const Color(0xFF3A4666)
                      : const Color(0xFFB9C6DE))),
          child: Column(children: [
            cart(color),
            const SizedBox(height: 4),
            Text(letter,
                style: TextStyle(
                    color: _txt, fontSize: 12, fontWeight: FontWeight.w900)),
            Text(m,
                style: TextStyle(
                    color:
                        _dark ? const Color(0xFFB9C6DE) : Colors.grey.shade600,
                    fontSize: 10,
                    fontWeight: FontWeight.w700)),
          ]),
        );
    Widget child;
    switch (i) {
      case 0:
        child = Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            force('10 N', left: false),
            crate(),
            force('30 N', left: true),
          ]),
          const SizedBox(height: 6),
          mass('m = 5 kg'),
        ]);
      case 1:
        child = Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            force('50 N', left: false),
            cart(const Color(0xFFDE4B4B)),
          ]),
          const SizedBox(height: 6),
          mass('m = 10 kg'),
        ]);
      case 2:
        child = Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            force('20 N', left: false),
            force('30 N', left: false),
            crate(),
          ]),
          const SizedBox(height: 6),
          mass('m = 5 kg'),
        ]);
      case 3:
        child = Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            cart(const Color(0xFF3D6FB4)),
            force('45 N', left: true),
          ]),
          const SizedBox(height: 6),
          mass('m = 15 kg'),
        ]);
      default:
        child =
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          carMini(l10n(context, 'Car A', 'Kotse A'), 'm = 10 kg',
              const Color(0xFFDE4B4B)),
          carMini(l10n(context, 'Car B', 'Kotse B'), 'm = 40 kg',
              const Color(0xFF3D6FB4)),
        ]);
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
          color: _dark ? const Color(0xFF223052) : const Color(0xFFF3F8FF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color:
                  _dark ? const Color(0xFF3A4666) : const Color(0xFFD9E3F2))),
      child: Center(child: child),
    );
  }

  Widget _roadStrip() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
      child: SizedBox(
        height: 92,
        child: AnimatedBuilder(
          animation: _road,
          builder: (context, _) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(children: [
                const Positioned.fill(
                    child: CustomPaint(painter: _QuizCityPainter())),
                Align(
                  alignment: Alignment(-1.4 + 2.8 * _road.value, .62),
                  child: VehicleWidget(
                      type: VehicleType.autoRickshaw,
                      width: 52,
                      spin: _road.value * 18),
                ),
              ]),
            );
          },
        ),
      ),
    );
  }

  Widget _completeBody(BuildContext context, bool tagalog) {
    final score = _score;
    final comment = score == _questions.length
        ? l10n(context, 'Excellent!', 'Napakahusay!')
        : score >= 3
            ? l10n(context, 'Great job!', 'Magaling!')
            : l10n(context, 'Keep practicing!', 'Magpatuloy sa pagsasanay!');
    return ListView(padding: const EdgeInsets.all(14), children: [
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: cardColor(context), borderRadius: BorderRadius.circular(20)),
        child: Column(children: [
          const Text('🏆', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 8),
          Text(l10n(context, 'Quiz Completed!', 'Tapos na ang Quiz!'),
              style: TextStyle(
                  color: _txt, fontSize: 23, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text('$score / ${_questions.length} · $comment',
              style: TextStyle(
                  color: subText(context),
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
                color: C.yellow.withValues(alpha: .2),
                borderRadius: BorderRadius.circular(10)),
            child: Text(
                l10n(context, '+${score * 10} PTS', '+${score * 10} PUNTOS'),
                style: TextStyle(
                    color: _txt, fontSize: 14, fontWeight: FontWeight.w900)),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
            color: C.navy.withValues(alpha: .55),
            borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n(context, 'Remember!', 'Tandaan!'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          for (final tip in [
            (
              l10n(context, 'Net force = combined forces on an object.',
                  'Net force = pinagsamang puwersa sa isang bagay.'),
              Icons.flag_rounded
            ),
            (
              l10n(
                  context,
                  'a = Fnet / m — same force, smaller mass means bigger acceleration.',
                  'a = Fnet / m — parehong puwersa, mas maliit na masa mas malaking akselerasyon.'),
              Icons.functions_rounded
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(children: [
                Icon(tip.$2, color: const Color(0xFF9BD4FF), size: 19),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(tip.$1,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600))),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 14),
      SizedBox(
        height: 50,
        child: FilledButton(
          onPressed: _newTrials,
          style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF6C445),
              foregroundColor: C.navy,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14))),
          child: Text(l10n(context, 'NEW TRIALS', 'BAGONG SUBOK'),
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
        ),
      ),
      const SizedBox(height: 10),
      BigButton(l10n(context, 'NEXT: SESSION QUIZ', 'SUSUNOD: PAGSUSULIT'),
          color: C.orange,
          onTap: () => go(
              context,
              const IndividualChallengeScreen(
                  sessionId: 3, stageTitle: 'Quiz'))),
    ]);
  }
}

/// Session 4 quiz — poster style: trophy banner, stats row (progress dots,
/// time left, score) and a scene illustration with lettered answer chips.
class SessionFourQuizScreen extends StatefulWidget {
  final bool finalQuiz;
  const SessionFourQuizScreen({super.key, this.finalQuiz = false});

  @override
  State<SessionFourQuizScreen> createState() => _SessionFourQuizScreenState();
}

class _SessionFourQuizScreenState extends State<SessionFourQuizScreen>
    with SingleTickerProviderStateMixin {
  late final List<Quiz> _questions;
  late final AnimationController _road;
  Timer? _timer;
  bool _playing = false;
  bool _finished = false;
  int _index = 0;
  int _seconds = 30;
  List<int?> _picks = <int?>[];
  final List<int> _wrong = <int>[];

  Quiz get _current => _questions[_index];

  bool get _dark => isDark(context);
  Color get _txt => _dark ? Colors.white : C.navy;

  @override
  void initState() {
    super.initState();
    _questions = sessionQuizzes[4]!.take(5).toList();
    _road =
        AnimationController(vsync: this, duration: const Duration(seconds: 4));
    _road.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _road.forward(from: 0);
      }
    });
    _road.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppScope.of(context).animation) {
      if (!_road.isAnimating) _road.forward(from: 0);
    } else {
      _road.stop();
      _road.value = .55;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _road.dispose();
    super.dispose();
  }

  int get _score {
    var score = 0;
    for (var i = 0; i < _questions.length; i++) {
      if (_picks[i] == _questions[i].answer) score++;
    }
    return score;
  }

  void _start() {
    setState(() {
      _playing = true;
      _finished = false;
      _index = 0;
      _picks = List<int?>.filled(_questions.length, null);
      _wrong.clear();
    });
    _armTimer();
  }

  void _armTimer() {
    _timer?.cancel();
    _seconds = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_playing || _finished || _picks[_index] != null) {
        timer.cancel();
        return;
      }
      if (_seconds <= 1) {
        timer.cancel();
        setState(() {
          _seconds = 0;
          _picks[_index] = -1; // time's up — counts as a miss
          _wrong.add(_questions[_index].lessonId);
        });
        return;
      }
      setState(() => _seconds--);
    });
  }

  void _choose(int option) {
    if (_picks[_index] != null || _finished) return;
    AppScope.of(context).click();
    _timer?.cancel();
    final question = _current;
    AppScope.of(context).recordAttempt(
        lessonId: question.lessonId,
        correct: option == question.answer,
        source: 'quiz');
    setState(() {
      _picks[_index] = option;
      if (option != question.answer) _wrong.add(question.lessonId);
    });
  }

  void _next() {
    if (_index == _questions.length - 1) {
      _timer?.cancel();
      final s = AppScope.of(context);
      s.recordChallenge(_score, total: _questions.length, sessionId: 4);
      if (widget.finalQuiz) {
        s.completeLesson(4);
        go(
          context,
          ResultScreen(
            score: _score,
            total: _questions.length,
            wrong: List<int>.of(_wrong),
            sessionId: 4,
            stageTitle: 'Quiz',
          ),
        );
        return;
      }
      setState(() {
        _finished = true;
        _playing = false;
      });
      return;
    }
    setState(() => _index++);
    _armTimer();
  }

  void _newTrials() => setState(() {
        _playing = false;
        _finished = false;
        _timer?.cancel();
      });

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    return Scaffold(
      appBar: AppBar(
          actions: const [SessionHomeButton()],
          title: Text(l10n(context, 'Session 4 Quiz', 'Quiz Sesyon 4'))),
      bottomNavigationBar: SessionPageNavigationBar(
        sessionId: 4,
        currentPage:
            widget.finalQuiz ? SessionPage.quiz : SessionPage.challenge,
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF063F9B),
        ),
        child: SafeArea(
          bottom: false,
          child: _playing
              ? _questionView(tagalog)
              : _finished
                  ? _completeView(context, tagalog)
                  : _introView(context, tagalog),
        ),
      ),
    );
  }

  String get _mmss => '00:${_seconds.toString().padLeft(2, '0')}';

  Widget _introView(BuildContext context, bool tagalog) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const SizedBox(height: 4),
      ChallengeIntroCard(
        title: l10n(context, 'QUIZ: Acceleration Formula',
            'QUIZ: Pormula ng Akselerasyon'),
        description: l10n(
            context,
            'Apply the acceleration formula a = (vf − vi) / t. Answer 5 questions. 30 seconds each, 10 points per correct answer.',
            'Ilapat ang pormula ng akselerasyon a = (vf − vi) / t. Sagutin ang 5 na tanong. 30 segundo bawat isa, 10 puntos kada tamang sagot.'),
        startLabel: l10n(context, 'START QUIZ!', 'SIMULAN ANG QUIZ!'),
        onStart: _start,
        stats: [
          l10n(context, '5 QUESTIONS', 'MGA TANONG'),
          l10n(context, '30 SEC EACH', '30 SEGUNDO'),
          l10n(context, '+10 PTS', '+10 PUNTOS'),
        ],
      ),
    ]);
  }

  Widget _banner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
          color: const Color(0xFF0B3376),
          borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        const Icon(Icons.emoji_events_rounded, color: C.yellow, size: 26),
        const SizedBox(width: 8),
        Expanded(
          child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text(l10n(context, 'QUIZ:', 'PAGSUSULIT:'),
                style: const TextStyle(
                    color: Color(0xFFF6C445),
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900)),
            const SizedBox(width: 5),
            Text(
                l10n(context, 'ACCELERATION FORMULA',
                    'PORMULA NG AKSELERSASYON'),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900)),
          ]),
        ),
      ]),
    );
  }

  Widget _statChip(List<Widget> children) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
            color: cardColor(context), borderRadius: BorderRadius.circular(11)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [...children]),
      );

  Widget _questionView(bool tagalog) {
    return ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        children: [
          _banner(),
          const SizedBox(height: 9),
          Row(children: [
            Expanded(
              flex: 3,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        l10n(
                            context,
                            'Question ${_index + 1} of ${_questions.length}',
                            'Tanong ${_index + 1} sa ${_questions.length}'),
                        style: TextStyle(
                            color: _txt,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(height: 5),
                    Row(children: [
                      for (var i = 0; i < _questions.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(right: 5),
                          child: Container(
                            width: i == _index ? 11 : 9,
                            height: i == _index ? 11 : 9,
                            decoration: BoxDecoration(
                                color: i <= _index
                                    ? C.blue
                                    : const Color(0xFFD3DEEC),
                                shape: BoxShape.circle),
                          ),
                        ),
                    ]),
                  ]),
            ),
            Expanded(
              flex: 2,
              child: _statChip([
                const Icon(Icons.timer_rounded, color: C.navy, size: 17),
                const SizedBox(width: 4),
                Text(
                    l10n(context, 'Time Left', 'Natitira')
                        .split(' ')
                        .first, // compact
                    style: TextStyle(
                        color: _txt,
                        fontSize: 10,
                        fontWeight: FontWeight.w800)),
                const SizedBox(width: 3),
                Text(_mmss,
                    style: TextStyle(
                        color: _seconds <= 10 ? const Color(0xFFD9333F) : _txt,
                        fontSize: 13,
                        fontWeight: FontWeight.w900)),
              ]),
            ),
            const SizedBox(width: 7),
            Expanded(
              flex: 2,
              child: _statChip([
                const Icon(Icons.star_rounded, color: C.yellow, size: 19),
                const SizedBox(width: 4),
                Text(l10n(context, 'Score', 'Iskor'),
                    style: TextStyle(
                        color: _txt,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800)),
                const SizedBox(width: 3),
                Text('$_score',
                    style: TextStyle(
                        color: _txt,
                        fontSize: 13,
                        fontWeight: FontWeight.w900)),
              ]),
            ),
          ]),
          const SizedBox(height: 9),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
                color: cardColor(context),
                borderRadius: BorderRadius.circular(18)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_current.questionFor(tagalog),
                  style: TextStyle(
                      color: _txt,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      height: 1.3)),
              const SizedBox(height: 9),
              SizedBox(
                width: double.infinity,
                height: 104,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(children: [
                    const Positioned.fill(
                        child: CustomPaint(painter: _QuizCityPainter())),
                    AnimatedBuilder(
                      animation: _road,
                      builder: (context, _) => Align(
                        alignment: Alignment(-1.4 + 2.8 * _road.value, .68),
                        child: const VehicleWidget(
                            type: VehicleType.car, width: 60),
                      ),
                    ),
                  ]),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 11),
          for (int i = 0; i < _current.options.length; i++) ...[
            _option(_current, i, tagalog),
            const SizedBox(height: 8),
          ],
          if (_picks[_index] != null) ...[
            const SizedBox(height: 2),
            _feedback(tagalog),
          ],
          const SizedBox(height: 10),
          FilledButton(
            onPressed: _picks[_index] != null ? _next : null,
            style: FilledButton.styleFrom(
                backgroundColor: C.green,
                disabledBackgroundColor: C.green.withValues(alpha: .55),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13))),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(
                  l10n(
                      context,
                      _index == _questions.length - 1
                          ? 'Finish Quiz'
                          : 'Next Question',
                      _index == _questions.length - 1
                          ? 'Tapusin ang Quiz'
                          : 'Susunod na Tanong'),
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w900)),
              const SizedBox(width: 7),
              const Icon(Icons.east_rounded, size: 20),
            ]),
          ),
        ]);
  }

  Widget _option(Quiz q, int i, bool tagalog) {
    final pick = _picks[_index];
    final answered = pick != null;
    final isAnswer = i == q.answer;
    final isPick = pick == i;
    final bg = !answered
        ? _dark
            ? const Color(0xFF223052)
            : const Color(0xFFEAF3FF)
        : isAnswer
            ? const Color(0xFF7BC67E)
            : isPick
                ? const Color(0xFFEF6A6E)
                : _dark
                    ? const Color(0xFF223052).withValues(alpha: .55)
                    : const Color(0xFFEAF3FF);
    final fg = !answered
        ? _txt
        : (isAnswer || isPick)
            ? Colors.white
            : _txt.withValues(alpha: .55);
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => _choose(i),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Row(children: [
            Container(
              width: 29,
              height: 29,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: _dark ? const Color(0xFF0E1526) : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFB9C6DE))),
              child: Text(String.fromCharCode(65 + i),
                  style: TextStyle(
                      color: fg, fontSize: 13.5, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(q.optionsFor(tagalog)[i],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: fg, fontSize: 14.5, fontWeight: FontWeight.w800)),
            ),
            if (answered && isAnswer)
              const Icon(Icons.check_rounded, color: Colors.white, size: 20),
            if (answered && isPick && !isAnswer)
              const Icon(Icons.close_rounded, color: Colors.white, size: 20),
          ]),
        ),
      ),
    );
  }

  Widget _feedback(bool tagalog) {
    final q = _current;
    final pick = _picks[_index]!;
    final correct = pick == q.answer;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: correct ? const Color(0xFFDDF5E5) : const Color(0xFFFFE0E2),
          borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(
              correct
                  ? Icons.check_circle_rounded
                  : pick == -1
                      ? Icons.timer_rounded
                      : Icons.cancel_rounded,
              color: correct ? C.green : C.red,
              size: 20),
          const SizedBox(width: 7),
          Text(
              correct
                  ? l10n(context, 'CORRECT!', 'TAMA!')
                  : pick == -1
                      ? l10n(context, "TIME'S UP!", 'UBOS NA ANG ORAS!')
                      : l10n(context, 'WRONG', 'MALI!'),
              style: TextStyle(
                  color: correct
                      ? const Color(0xFF1B7A4B)
                      : const Color(0xFFD9333F),
                  fontSize: 14,
                  fontWeight: FontWeight.w900)),
          const Spacer(),
          if (correct)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                  color: C.green, borderRadius: BorderRadius.circular(8)),
              child: Text(l10n(context, '+10 POINTS', '+10 PUNTOS'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900)),
            ),
        ]),
        const SizedBox(height: 6),
        Text(q.whyFor(tagalog),
            style: TextStyle(
                color: Colors.grey.shade800, fontSize: 13, height: 1.4)),
      ]),
    );
  }

  Widget _completeView(BuildContext context, bool tagalog) {
    final score = _score;
    final comment = score == _questions.length
        ? l10n(context, 'Excellent!', 'Napakahusay!')
        : score >= 3
            ? l10n(context, 'Great job!', 'Magaling!')
            : l10n(context, 'Keep practicing!', 'Magpatuloy sa pagsasanay!');
    return ListView(padding: const EdgeInsets.all(14), children: [
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: cardColor(context), borderRadius: BorderRadius.circular(20)),
        child: Column(children: [
          const Text('🏆', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 8),
          Text(l10n(context, 'Quiz Completed!', 'Tapos na ang Quiz!'),
              style: TextStyle(
                  color: _txt, fontSize: 23, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text('$score / ${_questions.length} · $comment',
              style: TextStyle(
                  color: subText(context),
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
                color: C.yellow.withValues(alpha: .2),
                borderRadius: BorderRadius.circular(10)),
            child: Text(
                l10n(context, '+${score * 10} PTS', '+${score * 10} PUNTOS'),
                style: TextStyle(
                    color: _txt, fontSize: 14, fontWeight: FontWeight.w900)),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .16),
            borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n(context, 'Remember!', 'Tandaan!'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          for (final tip in [
            (
              l10n(context, 'a = (vf − vi) / t — change in velocity over time.',
                  'a = (vf − vi) / t — pagbabago ng bilis kada oras.'),
              Icons.functions_rounded
            ),
            (
              l10n(context, 'Slowing down gives negative acceleration.',
                  'Kapag bumabagal, negatibo ang akselerasyon.'),
              Icons.speed_rounded
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(children: [
                Icon(tip.$2, color: const Color(0xFF9BD4FF), size: 19),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(tip.$1,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600))),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 14),
      SizedBox(
        height: 50,
        child: FilledButton(
          onPressed: _newTrials,
          style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF6C445),
              foregroundColor: C.navy,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14))),
          child: Text(l10n(context, 'NEW TRIALS', 'BAGONG SUBOK'),
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
        ),
      ),
    ]);
  }
}

/// Session 5 quiz — poster style: one question at a time with vehicle
/// illustrations (velocity arrows) and full-width lettered answer rows.
class SessionFiveQuizScreen extends StatefulWidget {
  final bool finalQuiz;
  const SessionFiveQuizScreen({super.key, this.finalQuiz = false});

  @override
  State<SessionFiveQuizScreen> createState() => _SessionFiveQuizScreenState();
}

class _SessionFiveQuizScreenState extends State<SessionFiveQuizScreen> {
  late final List<Quiz> _questions;
  bool _playing = false;
  bool _finished = false;
  int _index = 0;
  List<int?> _picks = <int?>[];
  final List<int> _wrong = <int>[];

  Quiz get _current => _questions[_index];

  bool get _dark => isDark(context);
  Color get _txt => _dark ? Colors.white : C.navy;

  @override
  void initState() {
    super.initState();
    _questions = sessionQuizzes[5]!.take(5).toList();
  }

  int get _score {
    var score = 0;
    for (var i = 0; i < _questions.length; i++) {
      if (_picks[i] == _questions[i].answer) score++;
    }
    return score;
  }

  void _start() => setState(() {
        _playing = true;
        _finished = false;
        _index = 0;
        _picks = List<int?>.filled(_questions.length, null);
        _wrong.clear();
      });

  void _choose(int option) {
    if (_picks[_index] != null || _finished) return;
    AppScope.of(context).click();
    final question = _current;
    AppScope.of(context).recordAttempt(
        lessonId: question.lessonId,
        correct: option == question.answer,
        source: 'quiz');
    setState(() {
      _picks[_index] = option;
      if (option != question.answer) _wrong.add(question.lessonId);
    });
  }

  void _next() {
    if (_index == _questions.length - 1) {
      final s = AppScope.of(context);
      s.recordChallenge(_score, total: _questions.length, sessionId: 5);
      if (widget.finalQuiz) {
        s.completeLesson(5);
        go(
          context,
          ResultScreen(
            score: _score,
            total: _questions.length,
            wrong: List<int>.of(_wrong),
            sessionId: 5,
            stageTitle: 'Quiz',
          ),
        );
        return;
      }
      setState(() {
        _finished = true;
        _playing = false;
      });
      return;
    }
    setState(() => _index++);
  }

  void _back() {
    if (_index == 0) return;
    setState(() => _index--);
  }

  void _newTrials() => setState(() {
        _playing = false;
        _finished = false;
      });

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    return Scaffold(
      appBar: AppBar(
          actions: const [SessionHomeButton()],
          title: Text(l10n(context, 'Session 5 Quiz', 'Quiz Sesyon 5'))),
      bottomNavigationBar: SessionPageNavigationBar(
        sessionId: 5,
        currentPage:
            widget.finalQuiz ? SessionPage.quiz : SessionPage.challenge,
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
                  ? _questionBody(context, tagalog)
                  : _finished
                      ? _completeBody(context, tagalog)
                      : _introBody(context, tagalog),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _banner() {
    return Row(children: [
      Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
            color: C.yellow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: _dark ? const Color(0xFFB98A14) : Colors.white,
                width: 2)),
        child: const Center(child: Text('📋', style: TextStyle(fontSize: 21))),
      ),
      const SizedBox(width: 9),
      Expanded(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                  text: l10n(context, 'QUIZ: ', 'QUIZ: '),
                  style: TextStyle(
                      color: _txt, fontSize: 21, fontWeight: FontWeight.w900)),
              TextSpan(
                  text: l10n(context, 'Positive and Negative Acceleration',
                      'Positibo at Negatibong Akselerasyon'),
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
          Text(l10n(context, 'SESSION 5', 'SESYON 5'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900)),
        ]),
      ),
    ]);
  }

  Widget _ribbon() => Container(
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
    return ListView(padding: const EdgeInsets.all(16), children: [
      const SizedBox(height: 4),
      ChallengeIntroCard(
        title: l10n(context, 'QUIZ: Positive and Negative Acceleration',
            'QUIZ: Positibo at Negatibong Akselerasyon'),
        description: l10n(
            context,
            'One question shows at a time — start with Question 1 and keep going until Question 5!',
            'Isang tanong ang ipapakita sa isang beses — simulan sa Tanong 1 at ituloy hanggang Tanong 5!'),
        startLabel: l10n(context, 'START QUIZ!', 'SIMULAN ANG QUIZ!'),
        onStart: _start,
        stats: [
          l10n(context, '5 QUESTIONS', 'MGA TANONG'),
          l10n(context, 'MULTIPLE CHOICE', 'PILING SAGOT'),
          l10n(context, '+10 PTS', '+10 PUNTOS'),
        ],
      ),
    ]);
  }

  Widget _questionBody(BuildContext context, bool tagalog) {
    final q = _current;
    final pick = _picks[_index];
    final answered = pick != null;
    final correct = pick == q.answer;
    return LayoutBuilder(builder: (context, constraints) {
      return Column(children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - (answered ? 96 : 20)),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _banner(),
                    const SizedBox(height: 10),
                    _ribbon(),
                    const SizedBox(height: 10),
                    _progressRow(),
                    const Spacer(flex: 2),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                          color: cardColor(context),
                          borderRadius: BorderRadius.circular(18)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(
                                        color: Color(0xFFE23B3B),
                                        shape: BoxShape.circle),
                                    child: Text('${_index + 1}',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900)),
                                  ),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Text(q.questionFor(tagalog),
                                        style: TextStyle(
                                            color: _txt,
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w800,
                                            height: 1.3)),
                                  ),
                                ]),
                            const SizedBox(height: 12),
                            _illustration(_index),
                          ]),
                    ),
                    const SizedBox(height: 14),
                    for (var row = 0; row < q.options.length; row++) ...[
                      _chip(q, row, tagalog),
                      const SizedBox(height: 10),
                    ],
                    const Spacer(flex: 3),
                    if (answered)
                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                            color: correct
                                ? const Color(0xFFDDF5E5)
                                : const Color(0xFFFFE0E2),
                            borderRadius: BorderRadius.circular(14)),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Icon(
                                    correct
                                        ? Icons.check_circle_rounded
                                        : Icons.cancel_rounded,
                                    color: correct ? C.green : C.red,
                                    size: 21),
                                const SizedBox(width: 7),
                                Text(
                                    correct
                                        ? l10n(context, 'CORRECT!', 'TAMA!')
                                        : l10n(context, 'WRONG', 'MALI!'),
                                    style: TextStyle(
                                        color: correct
                                            ? const Color(0xFF1B7A4B)
                                            : const Color(0xFFD9333F),
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w900)),
                                const Spacer(),
                                if (correct)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                        color: C.green,
                                        borderRadius: BorderRadius.circular(8)),
                                    child: Text(
                                        l10n(context, '+10 POINTS',
                                            '+10 PUNTOS'),
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w900)),
                                  ),
                              ]),
                              const SizedBox(height: 7),
                              Text(q.whyFor(tagalog),
                                  style: TextStyle(
                                      color: Colors.grey.shade800,
                                      fontSize: 13,
                                      height: 1.4)),
                            ]),
                      )
                    else
                      _hintFooter(),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (answered)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: Row(children: [
              if (_index > 0)
                FilledButton(
                  onPressed: _back,
                  style: FilledButton.styleFrom(
                      backgroundColor: C.navy,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  child: Text(l10n(context, 'BACK', 'BALIK'),
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, fontSize: 13)),
                ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                    color: correct ? C.green : C.red,
                    borderRadius: BorderRadius.circular(10)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(correct ? Icons.check_rounded : Icons.close_rounded,
                      color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Text(
                      correct
                          ? l10n(context, 'CORRECT!', 'TAMA!')
                          : l10n(context, 'WRONG', 'MALI!'),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900)),
                ]),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _next,
                style: FilledButton.styleFrom(
                    backgroundColor: C.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                child: Text(
                    l10n(
                        context,
                        _index == _questions.length - 1
                            ? 'FINISH QUIZ'
                            : 'NEXT QUESTION',
                        _index == _questions.length - 1
                            ? 'TAPUSIN ANG QUIZ'
                            : 'SUSUNOD NA TANONG'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, fontSize: 13)),
              ),
            ]),
          ),
      ]);
    });
  }

  Widget _progressRow() => Row(children: [
        Expanded(
            child: AnimatedBar(
                value: (_index + (_picks[_index] != null ? 1 : 0)) /
                    _questions.length,
                color: C.green)),
        const SizedBox(width: 9),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(9)),
          child: Text(
              l10n(context, '${_index + 1} OF ${_questions.length}',
                  '${_index + 1} SA ${_questions.length}'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w900)),
        ),
      ]);

  Widget _scorePill() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
            color: _dark
                ? Colors.white.withValues(alpha: .12)
                : Colors.white.withValues(alpha: .55),
            borderRadius: BorderRadius.circular(10)),
        child: Text(
            l10n(context, '${_score * 10} PTS', '${_score * 10} PUNTOS'),
            style: TextStyle(
                color: _txt, fontSize: 12.5, fontWeight: FontWeight.w900)),
      );

  Widget _hintFooter() => Row(children: [
        const Icon(Icons.touch_app_rounded, color: Colors.white70, size: 17),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
              l10n(context, 'Tap an answer to check it!',
                  'I-tap ang sagot para suriin!'),
              style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w700)),
        ),
        _scorePill(),
      ]);

  Widget _chip(Quiz q, int i, bool tagalog) {
    final pick = _picks[_index];
    final answered = pick != null;
    final isAnswer = i == q.answer;
    final isPick = pick == i;
    final bg = !answered
        ? const Color(0xFFFFC94B)
        : isAnswer
            ? const Color(0xFF7BC67E)
            : isPick
                ? const Color(0xFFEF6A6E)
                : const Color(0xFFFFC94B).withValues(alpha: .4);
    final fg = !answered
        ? C.navy
        : (isAnswer || isPick)
            ? Colors.white
            : C.navy.withValues(alpha: .55);
    final badge = const [C.red, C.blue, C.red, C.blue][i];
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _choose(i),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 86,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: badge, shape: BoxShape.circle),
              child: Text(String.fromCharCode(65 + i),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(q.optionsFor(tagalog)[i],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: fg, fontSize: 15, fontWeight: FontWeight.w800)),
            ),
            if (answered && isAnswer)
              const Icon(Icons.check_rounded, color: Colors.white, size: 22),
            if (answered && isPick && !isAnswer)
              const Icon(Icons.close_rounded, color: Colors.white, size: 22),
          ]),
        ),
      ),
    );
  }

  Widget _vel(String label, Color color, {required bool left}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration:
            BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(left ? Icons.west_rounded : Icons.east_rounded,
              color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w900)),
        ]),
      );

  Widget _illustration(int i) {
    final labelStyle = TextStyle(
        color: _dark ? const Color(0xFFD9E3F2) : Colors.black87,
        fontSize: 12,
        fontWeight: FontWeight.w800);
    Widget child;
    switch (i) {
      case 0:
        child =
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          _vel('8 m/s', const Color(0xFF35A852), left: false),
          const VehicleWidget(
              type: VehicleType.car, width: 70, color: Color(0xFFDE4B4B)),
          _vel('18 m/s', const Color(0xFF35A852), left: false),
        ]);
      case 1:
        child =
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          _vel('28 m/s', const Color(0xFF35A852), left: false),
          const VehicleWidget(
              type: VehicleType.bus, width: 72, color: Color(0xFFF2A93B)),
          _vel('12 m/s', const Color(0xFF35A852), left: false),
        ]);
      case 2:
        child = Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.west_rounded, color: C.red, size: 24),
          const SizedBox(width: 8),
          const Text('🛹', style: TextStyle(fontSize: 34)),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('v = −4 m/s', style: labelStyle),
            Text('a = +3 m/s²', style: labelStyle),
          ]),
        ]);
      case 3:
        child = const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              VehicleWidget(
                  type: VehicleType.car, width: 70, color: Color(0xFF3D6FB4)),
              SizedBox(height: 4),
              Icon(Icons.east_rounded, color: Color(0xFF35A852), size: 21),
            ]);
      default:
        child = const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              VehicleWidget(
                  type: VehicleType.car, width: 70, color: Color(0xFFDE4B4B)),
              SizedBox(height: 4),
              Icon(Icons.west_rounded, color: C.red, size: 21),
            ]);
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
          color: _dark ? const Color(0xFF223052) : const Color(0xFFF3F8FF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color:
                  _dark ? const Color(0xFF3A4666) : const Color(0xFFD9E3F2))),
      child: Center(child: child),
    );
  }

  Widget _completeBody(BuildContext context, bool tagalog) {
    final score = _score;
    final comment = score == _questions.length
        ? l10n(context, 'Excellent!', 'Napakahusay!')
        : score >= 3
            ? l10n(context, 'Great job!', 'Magaling!')
            : l10n(context, 'Keep practicing!', 'Magpatuloy sa pagsasanay!');
    return ListView(padding: const EdgeInsets.all(14), children: [
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: cardColor(context), borderRadius: BorderRadius.circular(20)),
        child: Column(children: [
          const Text('🏆', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 8),
          Text(l10n(context, 'Quiz Completed!', 'Tapos na ang Quiz!'),
              style: TextStyle(
                  color: _txt, fontSize: 23, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text('$score / ${_questions.length} · $comment',
              style: TextStyle(
                  color: subText(context),
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
                color: C.yellow.withValues(alpha: .2),
                borderRadius: BorderRadius.circular(10)),
            child: Text(
                l10n(context, '+${score * 10} PTS', '+${score * 10} PUNTOS'),
                style: TextStyle(
                    color: _txt, fontSize: 14, fontWeight: FontWeight.w900)),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .16),
            borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n(context, 'Remember!', 'Tandaan!'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          for (final tip in [
            (
              l10n(
                  context,
                  'Positive acceleration: same direction as the motion — it speeds up.',
                  'Positibong acceleration: kapareho ng paggalaw — bumibilis.'),
              Icons.trending_up_rounded
            ),
            (
              l10n(
                  context,
                  'Negative acceleration opposite the motion slows it down.',
                  'Negatibong acceleration na kabaligtaran ng paggalaw — bumabagal.'),
              Icons.trending_down_rounded
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(children: [
                Icon(tip.$2, color: const Color(0xFF9BD4FF), size: 19),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(tip.$1,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600))),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 14),
      SizedBox(
        height: 50,
        child: FilledButton(
          onPressed: _newTrials,
          style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF6C445),
              foregroundColor: C.navy,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14))),
          child: Text(l10n(context, 'NEW TRIALS', 'BAGONG SUBOK'),
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
        ),
      ),
      const SizedBox(height: 10),
      BigButton(l10n(context, 'NEXT: SESSION QUIZ', 'SUSUNOD: PAGSUSULIT'),
          color: C.orange,
          onTap: () => go(
              context,
              const IndividualChallengeScreen(
                  sessionId: 5, stageTitle: 'Quiz'))),
    ]);
  }
}

/// Session 6 quiz — poster style: one question at a time with velocity–time
/// graph illustrations and a 2×2 grid of lettered answer chips.
class SessionSixQuizScreen extends StatefulWidget {
  final bool finalQuiz;
  const SessionSixQuizScreen({super.key, this.finalQuiz = false});

  @override
  State<SessionSixQuizScreen> createState() => _SessionSixQuizScreenState();
}

class _SessionSixQuizScreenState extends State<SessionSixQuizScreen> {
  late final List<Quiz> _questions;
  bool _playing = false;
  bool _finished = false;
  int _index = 0;
  List<int?> _picks = <int?>[];
  final List<int> _wrong = <int>[];

  Quiz get _current => _questions[_index];

  bool get _dark => isDark(context);
  Color get _txt => _dark ? Colors.white : C.navy;

  @override
  void initState() {
    super.initState();
    _questions = sessionQuizzes[6]!.take(5).toList();
  }

  int get _score {
    var score = 0;
    for (var i = 0; i < _questions.length; i++) {
      if (_picks[i] == _questions[i].answer) score++;
    }
    return score;
  }

  void _start() => setState(() {
        _playing = true;
        _finished = false;
        _index = 0;
        _picks = List<int?>.filled(_questions.length, null);
        _wrong.clear();
      });

  void _choose(int option) {
    if (_picks[_index] != null || _finished) return;
    AppScope.of(context).click();
    final question = _current;
    AppScope.of(context).recordAttempt(
        lessonId: question.lessonId,
        correct: option == question.answer,
        source: 'quiz');
    setState(() {
      _picks[_index] = option;
      if (option != question.answer) _wrong.add(question.lessonId);
    });
  }

  void _next() {
    if (_index == _questions.length - 1) {
      final s = AppScope.of(context);
      s.recordChallenge(_score, total: _questions.length, sessionId: 6);
      if (widget.finalQuiz) {
        s.completeLesson(6);
        go(
          context,
          ResultScreen(
            score: _score,
            total: _questions.length,
            wrong: List<int>.of(_wrong),
            sessionId: 6,
            stageTitle: 'Quiz',
          ),
        );
        return;
      }
      setState(() {
        _finished = true;
        _playing = false;
      });
      return;
    }
    setState(() => _index++);
  }

  void _back() {
    if (_index == 0) return;
    setState(() => _index--);
  }

  void _newTrials() => setState(() {
        _playing = false;
        _finished = false;
      });

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    return Scaffold(
      appBar: AppBar(
          actions: const [SessionHomeButton()],
          title: Text(l10n(context, 'Session 6 Quiz', 'Quiz Sesyon 6'))),
      bottomNavigationBar: SessionPageNavigationBar(
        sessionId: 6,
        currentPage:
            widget.finalQuiz ? SessionPage.quiz : SessionPage.challenge,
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
                  ? _questionBody(context, tagalog)
                  : _finished
                      ? _completeBody(context, tagalog)
                      : _introBody(context, tagalog),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _banner() {
    return Row(children: [
      Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
            color: C.yellow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: _dark ? const Color(0xFFB98A14) : Colors.white,
                width: 2)),
        child: const Center(child: Text('📋', style: TextStyle(fontSize: 21))),
      ),
      const SizedBox(width: 9),
      Expanded(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                  text: l10n(context, 'QUIZ: ', 'QUIZ: '),
                  style: TextStyle(
                      color: _txt, fontSize: 21, fontWeight: FontWeight.w900)),
              TextSpan(
                  text: l10n(context, 'Acceleration Graphs',
                      'Mga Graph ng Akselerasyon'),
                  style: const TextStyle(
                      color: C.red,
                      fontSize: 19,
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
          Text(l10n(context, 'SESSION 6', 'SESYON 6'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900)),
        ]),
      ),
    ]);
  }

  Widget _ribbon() => Container(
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
    return ListView(padding: const EdgeInsets.all(16), children: [
      const SizedBox(height: 4),
      ChallengeIntroCard(
        title: l10n(context, 'QUIZ: Acceleration Graphs',
            'QUIZ: Mga Graph ng Akselerasyon'),
        description: l10n(
            context,
            'One question shows at a time — start with Question 1 and keep going until Question 5. Choose the best answer for each question!',
            'Isang tanong ang ipapakita sa isang beses — simulan sa Tanong 1 at ituloy hanggang Tanong 5. Piliin ang pinakamahusay na sagot sa bawat tanong!'),
        startLabel: l10n(context, 'START QUIZ!', 'SIMULAN ANG QUIZ!'),
        onStart: _start,
        stats: [
          l10n(context, '5 QUESTIONS', 'MGA TANONG'),
          l10n(context, 'MULTIPLE CHOICE', 'PILING SAGOT'),
          l10n(context, '+10 PTS', '+10 PUNTOS'),
        ],
      ),
    ]);
  }

  Widget _questionBody(BuildContext context, bool tagalog) {
    final q = _current;
    final pick = _picks[_index];
    final answered = pick != null;
    final correct = pick == q.answer;
    return LayoutBuilder(builder: (context, constraints) {
      return Column(children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - (answered ? 96 : 20)),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _banner(),
                    const SizedBox(height: 10),
                    _ribbon(),
                    const SizedBox(height: 10),
                    _progressRow(),
                    const Spacer(flex: 2),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                          color: cardColor(context),
                          borderRadius: BorderRadius.circular(18)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(
                                        color: Color(0xFFE23B3B),
                                        shape: BoxShape.circle),
                                    child: Text('${_index + 1}',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900)),
                                  ),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Text(q.questionFor(tagalog),
                                        style: TextStyle(
                                            color: _txt,
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w800,
                                            height: 1.3)),
                                  ),
                                ]),
                            const SizedBox(height: 12),
                            _illustration(_index),
                          ]),
                    ),
                    const SizedBox(height: 14),
                    for (var row = 0; row < q.options.length; row++) ...[
                      _chip(q, row, tagalog),
                      const SizedBox(height: 10),
                    ],
                    const Spacer(flex: 3),
                    if (answered)
                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                            color: correct
                                ? const Color(0xFFDDF5E5)
                                : const Color(0xFFFFE0E2),
                            borderRadius: BorderRadius.circular(14)),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Icon(
                                    correct
                                        ? Icons.check_circle_rounded
                                        : Icons.cancel_rounded,
                                    color: correct ? C.green : C.red,
                                    size: 21),
                                const SizedBox(width: 7),
                                Text(
                                    correct
                                        ? l10n(context, 'CORRECT!', 'TAMA!')
                                        : l10n(context, 'WRONG', 'MALI!'),
                                    style: TextStyle(
                                        color: correct
                                            ? const Color(0xFF1B7A4B)
                                            : const Color(0xFFD9333F),
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w900)),
                                const Spacer(),
                                if (correct)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                        color: C.green,
                                        borderRadius: BorderRadius.circular(8)),
                                    child: Text(
                                        l10n(context, '+10 POINTS',
                                            '+10 PUNTOS'),
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w900)),
                                  ),
                              ]),
                              const SizedBox(height: 7),
                              Text(q.whyFor(tagalog),
                                  style: TextStyle(
                                      color: Colors.grey.shade800,
                                      fontSize: 13,
                                      height: 1.4)),
                            ]),
                      )
                    else
                      _hintFooter(),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (answered)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: Row(children: [
              if (_index > 0)
                FilledButton(
                  onPressed: _back,
                  style: FilledButton.styleFrom(
                      backgroundColor: C.navy,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  child: Text(l10n(context, 'BACK', 'BALIK'),
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, fontSize: 13)),
                ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                    color: correct ? C.green : C.red,
                    borderRadius: BorderRadius.circular(10)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(correct ? Icons.check_rounded : Icons.close_rounded,
                      color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Text(
                      correct
                          ? l10n(context, 'CORRECT!', 'TAMA!')
                          : l10n(context, 'WRONG', 'MALI!'),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900)),
                ]),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _next,
                style: FilledButton.styleFrom(
                    backgroundColor: C.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                child: Text(
                    l10n(
                        context,
                        _index == _questions.length - 1
                            ? 'FINISH QUIZ'
                            : 'NEXT QUESTION',
                        _index == _questions.length - 1
                            ? 'TAPUSIN ANG QUIZ'
                            : 'SUSUNOD NA TANONG'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, fontSize: 13)),
              ),
            ]),
          ),
      ]);
    });
  }

  Widget _progressRow() => Row(children: [
        Expanded(
            child: AnimatedBar(
                value: (_index + (_picks[_index] != null ? 1 : 0)) /
                    _questions.length,
                color: C.green)),
        const SizedBox(width: 9),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(9)),
          child: Text(
              l10n(context, '${_index + 1} OF ${_questions.length}',
                  '${_index + 1} SA ${_questions.length}'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w900)),
        ),
      ]);

  Widget _scorePill() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
            color: _dark
                ? Colors.white.withValues(alpha: .12)
                : Colors.white.withValues(alpha: .55),
            borderRadius: BorderRadius.circular(10)),
        child: Text(
            l10n(context, '${_score * 10} PTS', '${_score * 10} PUNTOS'),
            style: TextStyle(
                color: _txt, fontSize: 12.5, fontWeight: FontWeight.w900)),
      );

  Widget _hintFooter() => Row(children: [
        const Icon(Icons.touch_app_rounded, color: Colors.white70, size: 17),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
              l10n(context, 'Tap an answer to check it!',
                  'I-tap ang sagot para suriin!'),
              style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w700)),
        ),
        _scorePill(),
      ]);

  Widget _chip(Quiz q, int i, bool tagalog) {
    final pick = _picks[_index];
    final answered = pick != null;
    final isAnswer = i == q.answer;
    final isPick = pick == i;
    final bg = !answered
        ? const Color(0xFFFFC94B)
        : isAnswer
            ? const Color(0xFF7BC67E)
            : isPick
                ? const Color(0xFFEF6A6E)
                : const Color(0xFFFFC94B).withValues(alpha: .4);
    final fg = !answered
        ? C.navy
        : (isAnswer || isPick)
            ? Colors.white
            : C.navy.withValues(alpha: .55);
    final badge = const [C.red, C.blue, C.red, C.blue][i];
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _choose(i),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 86,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: badge, shape: BoxShape.circle),
              child: Text(String.fromCharCode(65 + i),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(q.optionsFor(tagalog)[i],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: fg, fontSize: 15, fontWeight: FontWeight.w800)),
            ),
            if (answered && isAnswer)
              const Icon(Icons.check_rounded, color: Colors.white, size: 22),
            if (answered && isPick && !isAnswer)
              const Icon(Icons.close_rounded, color: Colors.white, size: 22),
          ]),
        ),
      ),
    );
  }

  /// Mini velocity–time graph card: colored line per question — up (0),
  /// flat (1) or down (2).
  Widget _graphCard(int i) {
    Color line;
    int mode;
    switch (i) {
      case 0:
        line = const Color(0xFFE23B3B);
        mode = 0;
      case 1:
        line = const Color(0xFF35A852);
        mode = 1;
      case 2:
        line = const Color(0xFF3D6FB4);
        mode = 0;
      case 3:
        line = const Color(0xFF9B5DE5);
        mode = 1;
      default:
        line = const Color(0xFFD9333F);
        mode = 2;
    }
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
          color: _dark ? const Color(0xFF171D33) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color:
                  _dark ? const Color(0xFF3A4666) : const Color(0xFFD9E3F2))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(l10n(context, 'Velocity–Time Graph', 'Graph ng Velocity–Time'),
            style: const TextStyle(
                color: C.navy, fontSize: 10, fontWeight: FontWeight.w900)),
        const SizedBox(height: 3),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          RotatedBox(
            quarterTurns: -1,
            child: Text(l10n(context, 'Velocity (m/s)', 'Velocity (m/s)'),
                style: const TextStyle(
                    color: Color(0xFF6B7A8F),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700)),
          ),
          CustomPaint(
              size: const Size(150, 74),
              painter: _QuizGraphPainter(line, mode)),
        ]),
        Text(l10n(context, 'Time (s)', 'Oras (s)'),
            style: const TextStyle(
                color: Color(0xFF6B7A8F),
                fontSize: 9.5,
                fontWeight: FontWeight.w700)),
      ]),
    );
  }

  Widget _illustration(int i) {
    Widget child;
    switch (i) {
      case 0:
      case 1:
        child = _graphCard(i);
      case 2:
        child = Row(children: [
          Expanded(child: _graphCard(i)),
          const SizedBox(width: 8),
          const VehicleWidget(
              type: VehicleType.car, width: 52, color: Color(0xFFDE4B4B)),
        ]);
      case 3:
        child = Row(children: [
          Expanded(child: _graphCard(i)),
          const SizedBox(width: 8),
          const VehicleWidget(
              type: VehicleType.car, width: 52, color: Color(0xFF3D6FB4)),
        ]);
      default:
        child = Row(children: [
          Expanded(child: _graphCard(i)),
          const SizedBox(width: 8),
          const VehicleWidget(
              type: VehicleType.car, width: 52, color: Color(0xFFF2C33C)),
        ]);
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
          color: _dark ? const Color(0xFF223052) : const Color(0xFFF3F8FF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color:
                  _dark ? const Color(0xFF3A4666) : const Color(0xFFD9E3F2))),
      child: Center(child: child),
    );
  }

  Widget _completeBody(BuildContext context, bool tagalog) {
    final score = _score;
    final comment = score == _questions.length
        ? l10n(context, 'Excellent!', 'Napakahusay!')
        : score >= 3
            ? l10n(context, 'Great job!', 'Magaling!')
            : l10n(context, 'Keep practicing!', 'Magpatuloy sa pagsasanay!');
    return ListView(padding: const EdgeInsets.all(14), children: [
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: cardColor(context), borderRadius: BorderRadius.circular(20)),
        child: Column(children: [
          const Text('🏆', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 8),
          Text(l10n(context, 'Quiz Completed!', 'Tapos na ang Quiz!'),
              style: TextStyle(
                  color: _txt, fontSize: 23, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text('$score / ${_questions.length} · $comment',
              style: TextStyle(
                  color: subText(context),
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
                color: C.yellow.withValues(alpha: .2),
                borderRadius: BorderRadius.circular(10)),
            child: Text(
                l10n(context, '+${score * 10} PTS', '+${score * 10} PUNTOS'),
                style: TextStyle(
                    color: _txt, fontSize: 14, fontWeight: FontWeight.w900)),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .16),
            borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n(context, 'Remember!', 'Tandaan!'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          for (final tip in [
            (
              l10n(
                  context,
                  'Upward line: velocity is increasing — positive acceleration.',
                  'Pataas na guhit: tumataas ang velocity — positibong acceleration.'),
              Icons.trending_up_rounded
            ),
            (
              l10n(
                  context,
                  'Horizontal line: velocity is constant — zero acceleration.',
                  'Pahalang na guhit: hindi nagbabago ang velocity — serong acceleration.'),
              Icons.trending_flat_rounded
            ),
            (
              l10n(
                  context,
                  'Downward line: velocity is decreasing — negative acceleration.',
                  'Pababang guhit: bumababa ang velocity — negatibong acceleration.'),
              Icons.trending_down_rounded
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(children: [
                Icon(tip.$2, color: const Color(0xFF9BD4FF), size: 19),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(tip.$1,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600))),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 14),
      SizedBox(
        height: 50,
        child: FilledButton(
          onPressed: _newTrials,
          style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF6C445),
              foregroundColor: C.navy,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14))),
          child: Text(l10n(context, 'NEW TRIALS', 'BAGONG SUBOK'),
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
        ),
      ),
      const SizedBox(height: 10),
      BigButton(l10n(context, 'NEXT: SESSION QUIZ', 'SUSUNOD: PAGSUSULIT'),
          color: C.orange,
          onTap: () => go(
              context,
              const IndividualChallengeScreen(
                  sessionId: 6, stageTitle: 'Quiz'))),
    ]);
  }
}

/// Tiny velocity–time graph: grey axes and a colored slope line.
class _QuizGraphPainter extends CustomPainter {
  final Color line;
  final int mode; // 0 = up, 1 = flat, 2 = down
  const _QuizGraphPainter(this.line, this.mode);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final axis = Paint()
      ..color = const Color(0xFF8C99AB)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * .10, h * .02), Offset(w * .10, h * .88), axis);
    canvas.drawLine(Offset(w * .05, h * .88), Offset(w * .98, h * .88), axis);
    final double startY;
    final double endY;
    switch (mode) {
      case 0:
        startY = h * .76;
        endY = h * .12;
      case 1:
        startY = h * .40;
        endY = h * .40;
      default:
        startY = h * .12;
        endY = h * .76;
    }
    final pen = Paint()
      ..color = line
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * .17, startY), Offset(w * .91, endY), pen);
  }

  @override
  bool shouldRepaint(covariant _QuizGraphPainter oldDelegate) =>
      oldDelegate.line != line || oldDelegate.mode != mode;
}
