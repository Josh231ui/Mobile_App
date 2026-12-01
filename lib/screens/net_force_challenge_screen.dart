import 'dart:async';

import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/scene_art.dart';
import '../widgets/session_page_navigation.dart';

/// SESSION 3 - CHALLENGE: Net Force Causes Acceleration.
/// Drag force blocks into the two boxes, watch the Net Force and
/// Acceleration, then press RUN. Matching the target acceleration
/// (F = m·a makes the net force a·m) moves the car toward the GOAL.
class NetForceChallengeScreen extends StatefulWidget {
  const NetForceChallengeScreen({super.key});

  @override
  State<NetForceChallengeScreen> createState() =>
      _NetForceChallengeScreenState();
}

class _NFMission {
  final double mass; // kg
  final double targetA; // m/s², signed (+ = to the right, - = to the left)
  const _NFMission(this.mass, this.targetA);
}

// 5 missions — the required net force is mass × targetA,
// always buildable from one or two force blocks.
const _nfMissions = <_NFMission>[
  _NFMission(200, 0.50), // needs +100 N
  _NFMission(200, 1.00), // needs +200 N
  _NFMission(250, 0.40), // needs +100 N
  _NFMission(200, -1.00), // needs -200 N
  _NFMission(100, -1.50), // needs -150 N
];

// The six force blocks (N), index 0..5.
const _nfForces = <int>[50, 100, 150, -50, -100, -150];

const _nfRightColors = [Color(0xFFE0342B), Color(0xFFC22B23)];
const _nfLeftColors = [Color(0xFF1E7BD6), Color(0xFF155FA8)];

String _nfNum(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

class _NetForceChallengeScreenState extends State<NetForceChallengeScreen> {
  Timer? _advanceTimer;
  bool _playing = false;
  bool _finished = false;
  bool _won = false;
  int _mIndex = 0;
  int _score = 0;
  int _correctCount = 0;
  // The two drop boxes, each holding an index into _nfForces or null.
  String? _slot1;
  String? _slot2;
  String? _feedback;
  bool? _feedbackOk;
  // Mission indices whose first attempt has already been sent to the model.
  final Set<int> _logged = <int>{};

  _NFMission get _mission => _nfMissions[_mIndex];
  int get _requiredF => (_mission.targetA * _mission.mass).round();

  @override
  void dispose() {
    _advanceTimer?.cancel();
    super.dispose();
  }

  void _startGame() {
    AppScope.of(context).click();
    _advanceTimer?.cancel();
    setState(() {
      _playing = true;
      _finished = false;
      _won = false;
      _mIndex = 0;
      _score = 0;
      _correctCount = 0;
      _slot1 = null;
      _slot2 = null;
      _feedback = null;
      _feedbackOk = null;
      _logged.clear();
    });
  }

  static const int _shortWaitMs = 1200;

  void _nextMission(int waitMs) {
    _advanceTimer?.cancel();
    _advanceTimer = Timer(Duration(milliseconds: waitMs), () {
      if (!mounted || _finished) return;
      if (_mIndex == _nfMissions.length - 1) {
        _finish();
      } else {
        setState(() {
          _mIndex++;
          _slot1 = null;
          _slot2 = null;
          _feedback = null;
          _feedbackOk = null;
        });
      }
    });
  }

  void _finish() {
    if (_finished) return;
    _advanceTimer?.cancel();
    AppScope.of(context).recordChallenge(_correctCount,
        total: _nfMissions.length, sessionId: 3);
    setState(() {
      _playing = false;
      _finished = true;
      _won = _correctCount >= 4;
    });
  }

  void _drop(String slot, String? value) {
    AppScope.of(context).click();
    setState(() {
      if (slot == '1') {
        _slot1 = _slot1 == value ? null : value;
      } else {
        _slot2 = _slot2 == value ? null : value;
      }
      _feedback = null;
      _feedbackOk = null;
    });
  }

  int get _netForce =>
      (_slot1 == null ? 0 : _nfForces[int.parse(_slot1!)]) +
      (_slot2 == null ? 0 : _nfForces[int.parse(_slot2!)]);

  void _logAttempt(bool correct) {
    if (!_logged.add(_mIndex)) return;
    AppScope.of(context).recordAttempt(
      lessonId: 3,
      correct: correct,
      source: 'challenge',
    );
  }

  void _run() {
    if (_netForce == 0) return;
    AppScope.of(context).click();
    final a = _netForce / _mission.mass;
    final ok = (_netForce - _requiredF).abs() < 0.01;
    _logAttempt(ok);
    setState(() {
      _feedbackOk = ok;
      if (ok) {
        _score += 10;
        _correctCount++;
        _feedback = l10n(context, 'Yes! +10 — the cart rolls forward!',
            'Tama! +10 — umaabante ang cart!');
      } else {
        final right = _netForce > 0;
        _feedback = l10n(
            context,
            'Net force ${_nfNum(_netForce.toDouble())} N → a = ${_nfNum(a)} m/s² to the ${right ? 'right' : 'left'}. Match the target!',
            'Net force ${_nfNum(_netForce.toDouble())} N → a = ${_nfNum(a)} m/s² ${right ? 'pakanan' : 'pakaliwa'}. Tugunan ang target!');
      }
    });
    if (ok) _nextMission(_shortWaitMs);
  }

  @override
  Widget build(BuildContext context) {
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
              Text(l10n(context, 'Session 3 Challenge', 'Hamon sa Sesyon 3'))),
      bottomNavigationBar: const SessionPageNavigationBar(
        sessionId: 3,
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
                  ? _playBody()
                  : _finished
                      ? _completeBody()
                      : _introBody(),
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
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w900)),
            TextSpan(
                text: l10n(context, 'NET FORCE', 'NET FORCE'),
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
          Text(l10n(context, 'SESSION 3', 'SESYON 3'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900)),
        ]),
      ),
    ]);
  }

  // ---------------- intro ----------------

  Widget _introBody() {
    return LayoutBuilder(builder: (context, constraints) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
              minHeight:
                  (constraints.maxHeight - 32).clamp(0.0, double.infinity)),
          child: Center(
            child: ChallengeIntroCard(
              title: l10n(context, 'CHALLENGE: NET FORCE', 'HAMON: NET FORCE'),
              description: l10n(
                  context,
                  "Help the cart reach the finish line! Drag the correct force blocks to make the cart's acceleration match the target.",
                  'Tulungan ang cart na umabot sa finish line! I-drag ang tamang force blocks upang tumugma ang acceleration sa target.'),
              startLabel:
                  l10n(context, 'START MISSIONS!', 'SIMULAN ANG MISYON!'),
              onStart: _startGame,
              stats: [
                l10n(context, '5 MISSIONS', '5 NA MISYON'),
                l10n(context, 'DRAG & DROP', 'I-DRAG AT PAGSAMA'),
                l10n(context, '+10 PTS', '+10 PUNTOS'),
              ],
            ),
          ),
        ),
      );
    });
  }

  // ---------------- how to play ----------------

  void _showHowToPlay() {
    AppScope.of(context).click();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor(context),
        title: Row(children: [
          const Icon(Icons.sports_esports_rounded, color: C.purple),
          const SizedBox(width: 8),
          Expanded(
            child: Text(l10n(context, 'How to Play', 'Paano Laruin')),
          ),
        ]),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _howToStep(
                context,
                '1',
                l10n(
                  context,
                  'Read the target acceleration and the mass of the cart.',
                  'Basahin ang target na akselerasyon at ang masa ng cart.',
                ),
              ),
              _howToStep(
                context,
                '2',
                l10n(
                  context,
                  'Find the net force you need: Fnet = mass × target acceleration.',
                  'Hanapin ang kailangang net force: Fnet = masa × target na akselerasyon.',
                ),
              ),
              _howToStep(
                context,
                '3',
                l10n(
                  context,
                  'Drag one or two force blocks into the slots. Red/right is positive; blue/left is negative.',
                  'I-drag ang isa o dalawang force block sa mga slot. Pula/kanan ay positibo; asul/kaliwa ay negatibo.',
                ),
              ),
              _howToStep(
                context,
                '4',
                l10n(
                  context,
                  'Press RUN. Match the target to move the cart forward and earn +10 points.',
                  'Pindutin ang RUN. Tugunan ang target upang umabante ang cart at makakuha ng +10 puntos.',
                ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: C.yellow.withValues(alpha: .18),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: C.yellow.withValues(alpha: .55)),
                ),
                child: Text(
                  l10n(
                    context,
                    'Example: 200 kg × 0.50 m/s² = 100 N → choose +100 N.',
                    'Halimbawa: 200 kg × 0.50 m/s² = 100 N → piliin ang +100 N.',
                  ),
                  style: TextStyle(
                      color: ink(context),
                      fontSize: 12,
                      height: 1.35,
                      fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n(context, 'GOT IT', 'NAINTINDIHAN KO')),
          ),
        ],
      ),
    );
  }

  Widget _howToStep(BuildContext context, String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(
          radius: 11,
          backgroundColor: C.blue,
          child: Text(number,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style:
                  TextStyle(color: ink(context), fontSize: 13, height: 1.35)),
        ),
      ]),
    );
  }

  // ---------------- playing ----------------

  Widget _playBody() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(children: [
        _banner(),
        const SizedBox(height: 8),
        _statRow(),
        const SizedBox(height: 8),
        Expanded(
          child: Stack(children: [
            LayoutBuilder(builder: (context, constraints) {
              final label = Row(children: [
                Expanded(
                  child: Text(
                      l10n(context, 'Choose the forces to apply:',
                          'Pumili ng mga pwersa na gagamitin:'),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900)),
                ),
                const SizedBox(width: 6),
                TextButton.icon(
                  onPressed: _showHowToPlay,
                  icon: const Icon(Icons.help_outline_rounded, size: 15),
                  label: Text(l10n(context, 'How to Play', 'Paano Laruin')),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: .12),
                    textStyle: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w800),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: .25)),
                    ),
                  ),
                ),
              ]);
              final rows = <Widget>[
                label,
                const SizedBox(height: 8),
                _forcesRow(),
                const SizedBox(height: 12),
                _slotsRow(),
                const SizedBox(height: 12),
                _netRow(),
                const SizedBox(height: 12),
                _missionBanner(),
              ];
              // Fill the play area: the road scene takes whatever is left over
              // so the screen never ends with a band of empty navy.
              if (constraints.maxHeight >= 560) {
                return Column(children: [
                  Expanded(child: _sceneStrip()),
                  const SizedBox(height: 12),
                  ...rows,
                ]);
              }
              return SingleChildScrollView(
                child: Column(children: [
                  SizedBox(height: 130, child: _sceneStrip()),
                  const SizedBox(height: 10),
                  ...rows,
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

  Widget _statRow() {
    final right = _mission.targetA >= 0;
    return Row(children: [
      Expanded(
        flex: 3,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: C.red.withValues(alpha: .50),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: C.red, width: 1.4),
          ),
          child: Column(children: [
            Text(l10n(context, 'Target Acceleration', 'Target na Akselerasyon'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w900)),
            Text('${_nfNum(_mission.targetA)} m/s² ${right ? '→' : '←'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900)),
          ]),
        ),
      ),
      const SizedBox(width: 6),
      Expanded(
        flex: 2,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF2A3450),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF415080), width: 1.4),
          ),
          child: Column(children: [
            Text(l10n(context, 'Mass of Cart', 'Masa ng Cart'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Color(0xFFDCE6F2),
                    fontSize: 10,
                    fontWeight: FontWeight.w900)),
            Text('${_nfNum(_mission.mass)} kg',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900)),
          ]),
        ),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: C.yellow, width: 1.4),
          ),
          child: Column(children: [
            Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, size: 14, color: C.yellow),
                  const SizedBox(width: 2),
                  Flexible(
                    child: Text(l10n(context, 'Level', 'Antas'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w900)),
                  ),
                ]),
            Text('${_mIndex + 1} / ${_nfMissions.length}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900)),
          ]),
        ),
      ),
    ]);
  }

  // ---------------- scene strip ----------------

  Widget _sceneStrip() {
    final dark = isDark(context);
    double carX(int i) => -0.85 + 1.35 * i / _nfMissions.length;
    return LayoutBuilder(builder: (context, constraints) {
      final h = constraints.maxHeight.isFinite ? constraints.maxHeight : 108.0;
      final roadH = (h * .26).clamp(30.0, 92.0).toDouble();
      final skyH = h - roadH;
      final flagH = (h * .30).clamp(34.0, 96.0).toDouble();
      final flagW = flagH * .95;
      final cartScale = (h / 108).clamp(1.0, 1.35).toDouble();
      final carY = 2 * (h - roadH - 8) / h - 1;
      final pillShadow = [
        BoxShadow(
            color: Colors.black.withValues(alpha: .10),
            blurRadius: 6,
            offset: const Offset(0, 2)),
      ];
      return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF101A33) : const Color(0xFFE9F6FE),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: dark ? const Color(0xFF2A3A63) : const Color(0xFFCBEAFF),
              width: 1.2),
        ),
        child: Stack(clipBehavior: Clip.none, children: [
          // Green cartoon skyline sitting on the road.
          Positioned(
            left: 0,
            right: 0,
            bottom: roadH,
            height: skyH,
            child: Opacity(
                opacity: dark ? .45 : 1,
                child: CustomPaint(painter: CitySkylinePainter())),
          ),
          // Pine tree just before the finish line.
          Positioned(
            right: flagW + 18,
            bottom: roadH - 2,
            width: 64,
            height: flagH * .85,
            child: Opacity(
                opacity: dark ? .5 : 1,
                child: CustomPaint(painter: PineTreePainter())),
          ),
          // Road.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
                height: roadH,
                color:
                    dark ? const Color(0xFF242E42) : const Color(0xFF3F4657)),
          ),
          // Dashed centre line.
          Positioned(
            left: 0,
            right: 0,
            bottom: roadH / 2 - 2,
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                    10,
                    (_) => Container(
                        width: 18,
                        height: 3.5,
                        decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .85),
                            borderRadius: BorderRadius.circular(2))))),
          ),
          // Checkered flag planted on the road.
          Positioned(
              right: 8,
              bottom: roadH - 3,
              width: flagW,
              height: flagH,
              child: CustomPaint(painter: _GoalFlagPainter(dark: dark))),
          // GOAL chip above the flag.
          Positioned(
            right: 10,
            bottom: roadH + flagH + 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                  color: C.yellow,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: C.navy, width: 2),
                  boxShadow: [
                    BoxShadow(
                        color: C.navy.withValues(alpha: .18),
                        blurRadius: 6,
                        offset: const Offset(0, 2)),
                  ]),
              child: const Text('GOAL',
                  style: TextStyle(
                      color: C.navy,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2)),
            ),
          ),
          // "a = ?" bubble.
          Positioned(
            top: 8,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(11),
                  border:
                      Border.all(color: const Color(0xFF9AD4F5), width: 1.4),
                  boxShadow: pillShadow),
              child: const Text('a = ?',
                  style: TextStyle(
                      color: C.navy,
                      fontSize: 11,
                      fontWeight: FontWeight.w900)),
            ),
          ),
          // The cart (rolls forward after each solved mission).
          AnimatedAlign(
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            alignment: Alignment(carX(_correctCount), carY),
            child: Transform.scale(scale: cartScale, child: _nfCart()),
          ),
        ]),
      );
    });
  }

  // ---------------- cart ----------------

  /// A shopping cart like the reference picture, facing right: blue frame,
  /// light-blue basket, two wheels, and green/yellow/orange bags on top.
  Widget _nfCart() {
    return const SizedBox(
      width: 54,
      height: 40,
      child: CustomPaint(painter: _ShoppingCartPainter()),
    );
  }

  // ---------------- forces row ----------------

  Widget _forceBlock(int index,
      {double box = 64, double font = 13.5, bool dragging = false}) {
    final f = _nfForces[index];
    final right = f > 0;
    final colors = right ? _nfRightColors : _nfLeftColors;
    return Container(
      width: box,
      height: box - 6,
      decoration: BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.white.withValues(alpha: .92)]),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors[0], width: 2.2),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(right ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
            size: dragging ? 24 : 22, color: colors[1]),
        Text('${f.abs()} N',
            style: TextStyle(
                color: colors[1], fontSize: font, fontWeight: FontWeight.w900)),
      ]),
    );
  }

  Widget _draggable(int index) => Draggable<String>(
        data: '$index',
        feedback: _forceBlock(index, box: 70, dragging: true),
        childWhenDragging: Opacity(opacity: .4, child: _forceBlock(index)),
        child: _forceBlock(index),
      );

  Widget _forcesRow() => Row(children: [
        for (var i = 0; i < _nfForces.length; i++)
          Expanded(child: Center(child: _draggable(i))),
      ]);

  // ---------------- slots + run ----------------

  Widget _slot(String slot, String? value) {
    return DragTarget<String>(
      builder: (context, candidate, rejected) {
        final filled = value != null;
        final hovering = candidate.isNotEmpty && !filled;
        return GestureDetector(
          onTap: filled ? () => _drop(slot, value) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 104,
            height: 100,
            decoration: BoxDecoration(
              color: hovering
                  ? const Color(0xFFDFF3E0)
                  : filled
                      ? Colors.white
                      : Colors.white.withValues(alpha: .7),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                  color: filled
                      ? const Color(0xFF1E7BD6)
                      : hovering
                          ? C.green
                          : const Color(0xFF9AD4F5),
                  width: hovering || filled ? 2.4 : 1.8),
            ),
            child: Center(
              child: filled
                  ? _forceBlock(int.parse(value), box: 78, font: 13)
                  : Text(
                      l10n(context, 'Drag a force here',
                          'I-drag ang pwersa rito'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.black38,
                          fontSize: 10,
                          fontWeight: FontWeight.w900)),
            ),
          ),
        );
      },
      onWillAcceptWithDetails: (details) => value == null,
      onAcceptWithDetails: (details) => _drop(slot, details.data),
    );
  }

  Widget _slotsRow() {
    final canRun = _netForce != 0;
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      _slot('1', _slot1),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 6),
        child: Text('+',
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Colors.white)),
      ),
      _slot('2', _slot2),
      const Spacer(),
      Container(
        width: 96,
        height: 100,
        decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                canRun ? const Color(0xFF29B859) : Colors.grey.shade400,
                canRun ? const Color(0xFF178A3E) : Colors.grey.shade500,
              ]),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: .18),
                blurRadius: 5,
                offset: const Offset(0, 3)),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: canRun ? _run : null,
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.play_arrow_rounded,
                  size: 38,
                  color: Colors.white.withValues(alpha: canRun ? 1 : .7)),
              Text('RUN',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: canRun ? 1 : .75),
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1)),
            ]),
          ),
        ),
      ),
    ]);
  }

  Widget _netRow() {
    final dark = isDark(context);
    final a = _netForce / _mission.mass;
    return Row(children: [
      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFE27A),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFB98A14), width: 1.6),
          ),
          child: Row(children: [
            Text(l10n(context, 'Net Force:', 'Net Force:'),
                style: const TextStyle(
                    color: Color(0xFF7A5A06),
                    fontSize: 11,
                    fontWeight: FontWeight.w900)),
            const Spacer(),
            Text('${_nfNum(_netForce.toDouble())} N',
                style: TextStyle(
                    color: dark
                        ? const Color(0xFF141A28)
                        : const Color(0xFF7A5A06),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900)),
          ]),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFCFD4),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFD9333F), width: 1.6),
          ),
          child: Row(children: [
            Text(l10n(context, 'Acceleration:', 'Akselerasyon:'),
                style: const TextStyle(
                    color: Color(0xFF8F1520),
                    fontSize: 11,
                    fontWeight: FontWeight.w900)),
            const Spacer(),
            Text(_netForce == 0 ? '0 m/s²' : '${_nfNum(a)} m/s²',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: dark
                        ? const Color(0xFF141A28)
                        : const Color(0xFF8F1520),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900)),
          ]),
        ),
      ),
    ]);
  }

  Widget _missionBanner() {
    final dark = isDark(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          C.yellow,
          C.yellow.withValues(alpha: .82),
        ]),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE9A912), width: 1.5),
      ),
      child: Row(children: [
        const Text('🎯', style: TextStyle(fontSize: 26)),
        const SizedBox(width: 10),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n(context, 'MISSION:', 'MISYON:'),
                style: TextStyle(
                    color: dark ? Colors.black : C.red,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900)),
            Text(
                l10n(
                    context,
                    'Choose the correct forces so the cart\'s acceleration matches the target.',
                    'Pumili ng tamang mga pwersa upang tumugma ang acceleration ng cart sa target.'),
                style: const TextStyle(
                    color: C.navy,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    height: 1.25)),
          ]),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
              color: C.navy, borderRadius: BorderRadius.circular(9)),
          child: Text('$_score${l10n(context, ' pts', ' pto')}',
              style: const TextStyle(
                  color: C.yellow,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900)),
        ),
      ]),
    );
  }

  // ---------------- complete ----------------

  Widget _completeBody() {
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
                  Text(_won ? '🏆' : '🏁',
                      style: const TextStyle(fontSize: 48)),
                  const SizedBox(height: 8),
                  Text(
                      _won
                          ? l10n(context, 'NET FORCE CHAMPION!',
                              'KAMPYON NG NET FORCE!')
                          : l10n(context, 'Almost there!', 'Halos mo na iyan!'),
                      style: TextStyle(
                          color: _won ? C.yellow : C.red,
                          fontSize: 21,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text(
                      '${l10n(context, 'Solved', 'Nalutas')}: $_correctCount / ${_nfMissions.length}  ·  ${l10n(context, 'Score', 'Iskor')}: $_score',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: subText(context), fontSize: 14, height: 1.4)),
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
                              l10n(context, 'PLAY AGAIN', 'MAGLARO MULI'),
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w900)))),
                ]))));
  }
}

// ---------------- goal artwork ----------------

/// A checkered racing flag planted on the road (pole + 3x3 checker).
class _GoalFlagPainter extends CustomPainter {
  final bool dark;
  _GoalFlagPainter({this.dark = false});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final poleX = w * .16;
    final pole = Paint()
      ..color = dark ? Colors.white70 : const Color(0xFF3C4C6F);
    final poleRect = Rect.fromLTWH(poleX - 1.3, h * .05, 2.6, h * .93);
    canvas.drawRRect(
        RRect.fromRectAndRadius(poleRect, const Radius.circular(1.3)), pole);

    final flagTop = h * .04;
    final flagW = w * .80;
    final flagH = h * .48;
    const cols = 4;
    const rows = 3;
    final cellW = flagW / cols;
    final cellH = flagH / rows;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final isWhite = (r + c).isEven;
        final paint = Paint()
          ..color = isWhite ? Colors.white : const Color(0xFF1B2433);
        canvas.drawRect(
            Rect.fromLTWH(
                poleX + c * cellW, flagTop + r * cellH, cellW + .5, cellH + .5),
            paint);
      }
    }
    canvas.drawRect(
        Rect.fromLTWH(poleX, flagTop, flagW, flagH),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .9
          ..color = const Color(0xFF1B2433).withValues(alpha: .45));

    // round base plate
    canvas.drawOval(
        Rect.fromCenter(center: Offset(poleX, h * .985), width: 9, height: 3.4),
        Paint()..color = dark ? Colors.white24 : const Color(0xFF2E3850));
  }

  @override
  bool shouldRepaint(covariant _GoalFlagPainter old) => old.dark != dark;
}

/// Small vector shopping cart used as the moving object in the challenge.
class _ShoppingCartPainter extends CustomPainter {
  const _ShoppingCartPainter();

  static const _blue = Color(0xFF1E88E5);
  static const _lightBlue = Color(0xFFB9E1FF);
  static const _green = Color(0xFF6BCB3D);
  static const _yellow = Color(0xFFF5C518);
  static const _orange = Color(0xFFFF7043);
  static const _purple = Color(0xFF4A148C);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.clipRect(Offset.zero & size);

    // Soft shadow on the road.
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * .58, h * .94), width: w * .72, height: h * .10),
      Paint()..color = Colors.black.withValues(alpha: .18),
    );

    // Shopping bags peeking out of the basket.
    _bag(canvas, Rect.fromLTWH(w * .14, h * .15, w * .30, h * .38), _green);
    _bag(canvas, Rect.fromLTWH(w * .43, h * .08, w * .29, h * .45), _yellow);
    _bag(canvas, Rect.fromLTWH(w * .70, h * .17, w * .25, h * .36), _orange);

    final blueStroke = Paint()
      ..color = _blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .055
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Handle and grip on the left.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .015, h * .30, w * .14, h * .055),
        Radius.circular(h * .03),
      ),
      Paint()..color = _blue,
    );
    final handle = Path()
      ..moveTo(w * .10, h * .325)
      ..cubicTo(w * .10, h * .42, w * .12, h * .47, w * .20, h * .47);
    canvas.drawPath(handle, blueStroke);

    // Basket body and rim.
    final basket = Path()
      ..moveTo(w * .18, h * .44)
      ..lineTo(w * .95, h * .42)
      ..lineTo(w * .85, h * .76)
      ..lineTo(w * .30, h * .78)
      ..close();
    canvas.drawPath(basket, Paint()..color = _lightBlue);
    canvas.drawPath(basket, blueStroke);
    canvas.drawLine(
      Offset(w * .18, h * .44),
      Offset(w * .95, h * .42),
      Paint()
        ..color = _blue
        ..strokeWidth = w * .055
        ..strokeCap = StrokeCap.round,
    );

    // Basket slats.
    final slatPaint = Paint()
      ..color = _blue
      ..strokeWidth = w * .035
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final topX = w * (.34 + i * .15);
      canvas.drawLine(
        Offset(topX, h * .53),
        Offset(topX - w * .035, h * .71),
        slatPaint,
      );
    }

    // Base bar and the frame leading to the wheels.
    canvas.drawLine(
      Offset(w * .30, h * .77),
      Offset(w * .85, h * .75),
      Paint()
        ..color = _blue
        ..strokeWidth = w * .06
        ..strokeCap = StrokeCap.round,
    );
    final frame = Paint()
      ..color = _blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .045
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * .31, h * .76), Offset(w * .35, h * .84), frame);
    canvas.drawLine(Offset(w * .85, h * .75), Offset(w * .79, h * .84), frame);

    // Wheels.
    for (final x in [w * .34, w * .78]) {
      final center = Offset(x, h * .85);
      canvas.drawCircle(center, w * .105, Paint()..color = _blue);
      canvas.drawCircle(center, w * .070, Paint()..color = _lightBlue);
      canvas.drawCircle(center, w * .026, Paint()..color = Colors.white);
    }
  }

  void _bag(Canvas canvas, Rect body, Color color) {
    final shape =
        RRect.fromRectAndRadius(body, Radius.circular(body.width * .08));
    canvas.drawRRect(shape, Paint()..color = color);

    final handlePaint = Paint()
      ..color = _purple
      ..style = PaintingStyle.stroke
      ..strokeWidth = body.width * .09
      ..strokeCap = StrokeCap.round;
    final lift = body.top * .90;
    final handle = Path()
      ..moveTo(body.left + body.width * .20, body.top + body.height * .02)
      ..cubicTo(
        body.left + body.width * .05,
        body.top - lift,
        body.left + body.width * .95,
        body.top - lift,
        body.left + body.width * .80,
        body.top + body.height * .02,
      );
    canvas.drawPath(handle, handlePaint);

    final dot = Paint()..color = Colors.white;
    final radius = body.width * .035;
    canvas.drawCircle(
      Offset(body.left + body.width * .20, body.top + body.height * .02),
      radius,
      dot,
    );
    canvas.drawCircle(
      Offset(body.left + body.width * .80, body.top + body.height * .02),
      radius,
      dot,
    );
  }

  @override
  bool shouldRepaint(covariant _ShoppingCartPainter oldDelegate) => false;
}
