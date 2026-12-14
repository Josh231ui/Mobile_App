import 'dart:async';

import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/session_page_navigation.dart';

/// SESSION 6 - CHALLENGE: Graph Builder.
/// Drag the correct line piece onto the velocity–time grid to match each
/// mission's description (3 levels, 30 s each).
class SessionSixGraphBuilderScreen extends StatefulWidget {
  final bool finalQuiz;
  const SessionSixGraphBuilderScreen({super.key, this.finalQuiz = false});

  @override
  State<SessionSixGraphBuilderScreen> createState() =>
      _SessionSixGraphBuilderScreenState();
}

class _GLevel {
  final String title, titleTl;
  final String goal, goalTl;
  final String piece; // 'up' | 'flat' | 'down'
  final Color color;

  const _GLevel({
    required this.title,
    required this.titleTl,
    required this.goal,
    required this.goalTl,
    required this.piece,
    required this.color,
  });
}

const _graphLevels = <_GLevel>[
  _GLevel(
    title: 'Positive Acceleration',
    titleTl: 'Positibong Akselerasyon',
    goal:
        'Create a graph showing a car accelerating from 0 m/s to 20 m/s in 5 seconds.',
    goalTl:
        'Gumawa ng graph na nagpapakita ng bumihilis na kotse mula 0 m/s tungong 20 m/s sa loob ng 5 segundo.',
    piece: 'up',
    color: Color(0xFF1E7BD6),
  ),
  _GLevel(
    title: 'Zero Acceleration',
    titleTl: 'Walang Akselerasyon',
    goal:
        'Create a graph showing a car moving at a steady 15 m/s for 5 seconds.',
    goalTl:
        'Gumawa ng graph na nagpapakita ng pare-parehong 15 m/s sa loob ng 5 segundo.',
    piece: 'flat',
    color: Color(0xFFE9B424),
  ),
  _GLevel(
    title: 'Negative Acceleration',
    titleTl: 'Negatibong Akselerasyon',
    goal:
        'Create a graph showing a car slowing down from 30 m/s to 0 m/s in 5 seconds.',
    goalTl:
        'Gumawa ng graph na nagpapakita ng humihilis na kotse mula 30 m/s tungong 0 m/s sa loob ng 5 segundo.',
    piece: 'down',
    color: Color(0xFF2E9E4F),
  ),
];

class _SessionSixGraphBuilderScreenState
    extends State<SessionSixGraphBuilderScreen> {
  Timer? _timer;
  Timer? _advanceTimer;
  bool _playing = false;
  bool _finished = false;
  bool _won = false;
  int _level = 0;
  int _score = 0;
  int _correctCount = 0;
  int _secondsLeft = 30;
  String? _placed; // piece currently placed on the grid
  String? _feedback;
  bool? _feedbackOk;

  _GLevel get _cur => _graphLevels[_level];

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
      _level = 0;
      _score = 0;
      _correctCount = 0;
      _secondsLeft = 30;
      _placed = null;
      _feedback = null;
      _feedbackOk = null;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _finished || _feedbackOk == true) return;
      if (_secondsLeft <= 1) {
        setState(() => _secondsLeft = 0);
        _finish(false);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _finish(bool won) {
    if (_finished) return;
    _timer?.cancel();
    _advanceTimer?.cancel();
    AppScope.of(context).recordChallenge(_correctCount,
        total: _graphLevels.length, sessionId: 6);
    setState(() {
      _playing = false;
      _finished = true;
      _won = won;
    });
  }

  void _showHowToPlay() {
    showHowToPlayDialog(
      context,
      title: l10n(context, 'Graph Builder · How to Play',
          'Tagabuo ng Graph · Paano Laruin'),
      steps: [
        l10n(context, 'Read the mission and the target velocity-time graph.',
            'Basahin ang misyon at ang target na velocity-time graph.'),
        l10n(context, 'Drag the correct line piece onto the grid.',
            'I-drag ang tamang piraso ng linya sa grid.'),
        l10n(
            context,
            'Press CHECK ANSWER. A correct graph gives +10 points and moves you to the next mission.',
            'Pindutin ang TIGNAN ANG SAGOT. Ang tamang graph ay +10 puntos at nagpapaabante sa susunod na misyon.'),
        l10n(
            context,
            'You have 30 seconds per mission. Finish all 3 missions to win.',
            'May 30 segundo bawat misyon. Tapusin ang lahat ng 3 misyon upang manalo.'),
      ],
      example: l10n(
          context,
          'Positive acceleration: line slopes up. Negative acceleration: line slopes down. Zero acceleration: horizontal line.',
          'Positibong akselerasyon: pataas ang linya. Negatibong akselerasyon: pababa ang linya. Zero acceleration: pahalang na linya.'),
    );
  }

  void _reset() {
    AppScope.of(context).click();
    setState(() {
      _placed = null;
      _feedback = null;
      _feedbackOk = null;
    });
  }

  void _place(String kind) {
    if (_feedback != null || _feedbackOk == true) return;
    AppScope.of(context).click();
    setState(() {
      _placed = kind;
      _feedback = null;
      _feedbackOk = null;
    });
  }

  void _check() {
    if (_placed == null || _feedback != null || _feedbackOk == true) return;
    AppScope.of(context).click();
    final ok = _placed == _cur.piece;
    setState(() {
      _feedbackOk = ok;
      _feedback = ok
          ? l10n(context, 'Correct! That is the right graph.',
              'Tama! Iyan ang tamang graph.')
          : l10n(
              context,
              'Not quite — drag a different line, then check again.',
              'Hindi pa tama — mag-drag ng ibang linya at subukan muli.');
    });
    if (!ok) return;
    setState(() => _score += 10);
    _correctCount++;
    _advanceTimer = Timer(const Duration(milliseconds: 1000), () {
      if (!mounted || _finished) return;
      if (_level == _graphLevels.length - 1) {
        _finish(true);
      } else {
        setState(() {
          _level++;
          _secondsLeft = 30;
          _placed = null;
          _feedback = null;
          _feedbackOk = null;
        });
      }
    });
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
              Text(l10n(context, 'Session 6 Challenge', 'Hamon sa Sesyon 6'))),
      bottomNavigationBar: const SessionPageNavigationBar(
        sessionId: 6,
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
                    fontSize: 20,
                    fontWeight: FontWeight.w900)),
            TextSpan(
                text: l10n(context, 'GRAPH BUILDER', 'GRAPH BUILDER'),
                style: const TextStyle(
                    color: Color(0xFFFFD343),
                    fontSize: 20,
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
              title: l10n(context, 'CHALLENGE: GRAPH BUILDER',
                  'HAMON: TAGABUO NG GRAPH'),
              description: l10n(
                  context,
                  '3 missions, 30 seconds each. Drag the right line piece onto the grid, then press CHECK ANSWER!',
                  '3 misyon, 30 segundo bawat isa. I-drag ang tamang piraso ng linya sa grid, pagkatapos pindutin ang CHECK ANSWER!'),
              startLabel: l10n(context, 'START BUILDING!', 'MAGSIMULA!'),
              onStart: _startGame,
              onHowToPlay: _showHowToPlay,
              stats: [
                l10n(context, '3 MISSIONS', '3 NA MISYON'),
                l10n(context, '30 SEC EACH', '30 SEGUNDO'),
                l10n(context, '+10 PTS', '+10 PUNTOS'),
              ],
            ),
          ),
        ),
      );
    });
  }

  // ---------------- playing ----------------

  Widget _playBody(bool tagalog) {
    // Fixed (non-scrolling) layout so the drag gesture is never stolen by
    // the page scroll — pieces drag instantly.
    return LayoutBuilder(builder: (context, constraints) {
      final targetGraphHeight =
          (constraints.maxHeight * .53).clamp(300.0, 370.0).toDouble();
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          _banner(),
          const SizedBox(height: 12),
          _rowTop(tagalog),
          const SizedBox(height: 12),
          Expanded(
            child: LayoutBuilder(builder: (context, box) {
              final graphHeight = targetGraphHeight > box.maxHeight
                  ? box.maxHeight
                  : targetGraphHeight;
              return Center(
                child: SizedBox(
                  height: graphHeight,
                  child: Stack(children: [
                    Row(children: [
                      _piecesPanel(tagalog),
                      const SizedBox(width: 10),
                      Expanded(child: _graphCard()),
                    ]),
                    if (_feedback != null)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 6,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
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
              );
            }),
          ),
          const SizedBox(height: 12),
          _rowButtons(tagalog),
        ]),
      );
    });
  }

  Widget _rowTop(bool tagalog) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: C.red.withValues(alpha: .65), width: 1.5),
          ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                    l10n(context, 'MISSION ${_level + 1} / 3',
                        'MISYON ${_level + 1} / 3'),
                    style: const TextStyle(
                        color: C.red,
                        fontSize: 13,
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 3),
                Text(tagalog ? _cur.goalTl : _cur.goal,
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: C.navy,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        height: 1.28)),
              ]),
        ),
      ),
      const SizedBox(width: 10),
      Column(mainAxisSize: MainAxisSize.min, children: [
        _pill('🏆', l10n(context, 'Score', 'Iskor'), '$_score',
            const Color(0xFFE9B424)),
        const SizedBox(height: 8),
        _pill('⏱', l10n(context, 'Time', 'Oras'), '$_secondsLeft s', C.red),
      ]),
    ]);
  }

  Widget _pill(String icon, String label, String value, Color color) {
    final txt = isDark(context) ? Colors.white : C.navy;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: isDark(context)
            ? Colors.white.withValues(alpha: .12)
            : Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: color, width: 2),
        boxShadow: isDark(context)
            ? null
            : [
                BoxShadow(
                    color: Colors.black.withValues(alpha: .14),
                    blurRadius: 7,
                    offset: const Offset(0, 2)),
              ],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(icon, style: const TextStyle(fontSize: 17)),
        const SizedBox(width: 6),
        Text('$label: $value',
            style: TextStyle(
                color: txt, fontSize: 14.5, fontWeight: FontWeight.w900)),
      ]),
    );
  }

  Widget _piecesPanel(bool tagalog) {
    return SizedBox(
      width: 118,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l10n(context, 'Graph Pieces', 'Mga Piraso'),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SizedBox(
                  height: 90,
                  child: _piece(
                      'up', l10n(context, 'Upward Line', 'Linyang Pataas'))),
              SizedBox(
                  height: 90,
                  child: _piece('flat',
                      l10n(context, 'Horizontal Line', 'Linyang Pahalang'))),
              SizedBox(
                  height: 90,
                  child: _piece('down',
                      l10n(context, 'Downward Line', 'Linyang Pababa'))),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _piece(String kind, String label) {
    final placed = _placed == kind;
    return Draggable<String>(
      data: kind,
      feedback: Material(
        color: Colors.transparent,
        // The floating drag copy gets unbounded constraints, so give it a
        // fixed height or the piece card's Expanded will crash layout.
        child: SizedBox(
            width: 108,
            height: 84,
            child: _pieceCard(kind, _pieceColor(kind), label, dragging: true)),
      ),
      childWhenDragging: Opacity(
          opacity: .35, child: _pieceCard(kind, _pieceColor(kind), label)),
      child: _pieceCard(kind, _pieceColor(kind), label, placed: placed),
    );
  }

  Color _pieceColor(String kind) {
    switch (kind) {
      case 'up':
        return const Color(0xFFE24A3B);
      case 'flat':
        return const Color(0xFF1E7BD6);
      default:
        return const Color(0xFF2E9E4F);
    }
  }

  Widget _pieceCard(String kind, Color color, String label,
      {bool dragging = false, bool placed = false}) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: placed ? color : Colors.white, width: 3),
        boxShadow: const [
          BoxShadow(
              color: Color(0x22000000), blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Expanded(
            child: SizedBox.expand(
                child: CustomPaint(
                    painter: _PieceLinePainter(kind: kind, color: color)))),
        Text(label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: C.navy, fontSize: 10.5, fontWeight: FontWeight.w900)),
      ]),
    );
  }

  Widget _graphCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white, width: 2),
      ),
      padding: const EdgeInsets.all(7),
      child: Column(children: [
        Text(l10n(context, 'Velocity-Time Graph', 'Velocity-Time na Graph'),
            style: const TextStyle(
                color: C.navy, fontSize: 13.5, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Expanded(
          child: DragTarget<String>(
            builder: (context, candidates, _) {
              final hover = candidates.isNotEmpty;
              return Container(
                decoration: BoxDecoration(
                  color: hover ? const Color(0xFFE8F2FF) : Colors.white,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: CustomPaint(
                    size: Size.infinite,
                    painter: _GraphPainter(line: _placed, hover: hover)),
              );
            },
            onWillAcceptWithDetails: (d) =>
                _feedback == null && _feedbackOk != true,
            onAcceptWithDetails: (d) => _place(d.data),
          ),
        ),
      ]),
    );
  }

  Widget _rowButtons(bool tagalog) {
    return Row(children: [
      Expanded(
          child: FilledButton(
              onPressed: _reset,
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1E7BD6),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13))),
              child: Text(l10n(context, '↻ RESET', '↻ RESET'),
                  style: const TextStyle(
                      fontSize: 14.5, fontWeight: FontWeight.w900)))),
      const SizedBox(width: 8),
      Expanded(
          flex: 2,
          child: FilledButton(
              onPressed: _check,
              style: FilledButton.styleFrom(
                  backgroundColor: C.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13))),
              child: Text(l10n(context, '✓ CHECK ANSWER', '✓ TIGNAN ANG SAGOT'),
                  style: const TextStyle(
                      fontSize: 14.5, fontWeight: FontWeight.w900)))),
    ]);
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
                          ? l10n(context, 'GRAPH MASTER!', 'MASTER NG GRAPH!')
                          : l10n(context, 'Time is up!', 'Tapos na ang oras!'),
                      style: TextStyle(
                          color: _won ? C.yellow : C.red,
                          fontSize: 21,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text(
                      '${l10n(context, 'Missions completed', 'Mga misyong natapos')}: $_correctCount / ${_graphLevels.length}  ·  ${l10n(context, 'Score', 'Iskor')}: $_score',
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

// ============================ painters ============================

class _PieceLinePainter extends CustomPainter {
  final String kind;
  final Color color;
  const _PieceLinePainter({required this.kind, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final w = size.width;
    late final Offset a;
    late final Offset b;
    switch (kind) {
      case 'up':
        a = Offset(w * .15, h * .82);
        b = Offset(w * .85, h * .18);
        break;
      case 'flat':
        a = Offset(w * .15, h * .5);
        b = Offset(w * .85, h * .5);
        break;
      default:
        a = Offset(w * .15, h * .18);
        b = Offset(w * .85, h * .82);
    }
    canvas.drawLine(
        a,
        b,
        Paint()
          ..color = color
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round);
    canvas.drawCircle(a, 4, Paint()..color = color);
    canvas.drawCircle(b, 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PieceLinePainter old) =>
      old.kind != kind || old.color != color;
}

class _GraphPainter extends CustomPainter {
  final String? line;
  final bool hover;
  const _GraphPainter({required this.line, required this.hover});

  static const double maxHeight = 40;
  static const int maxT = 5;

  @override
  void paint(Canvas canvas, Size size) {
    const padL = 52.0, padB = 24.0, padT = 8.0, padR = 10.0;
    final plot =
        Rect.fromLTRB(padL, padT, size.width - padR, size.height - padB);
    final grid = Paint()
      ..color = const Color(0xFFDDE7F2)
      ..strokeWidth = 1;
    final lbl = TextPainter(textDirection: TextDirection.ltr);

    double vToY(double v) =>
        plot.bottom - (v / maxHeight) * (plot.bottom - plot.top);

    // horizontal gridlines + y labels
    for (var i = 0; i <= 4; i++) {
      final y = plot.bottom - (plot.bottom - plot.top) * i / 4;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      lbl.text = TextSpan(
          text: '${i * 10}',
          style: const TextStyle(
              color: C.navy, fontSize: 10.5, fontWeight: FontWeight.w800));
      lbl.layout();
      lbl.paint(canvas, Offset(2, y - lbl.height / 2));
    }
    // vertical gridlines + x labels
    for (var t = 0; t <= maxT; t++) {
      final x = plot.left + plot.width * t / maxT;
      if (t > 0) {
        canvas.drawLine(Offset(x, plot.top), Offset(x, plot.bottom), grid);
      }
      lbl.text = TextSpan(
          text: '$t',
          style: const TextStyle(
              color: C.navy, fontSize: 10.5, fontWeight: FontWeight.w800));
      lbl.layout();
      lbl.paint(canvas, Offset(x - lbl.width / 2, plot.bottom + 4));
    }
    // axes
    canvas.drawLine(
        Offset(plot.left, plot.top),
        Offset(plot.left, plot.bottom),
        Paint()
          ..color = const Color(0xFF122638)
          ..strokeWidth = 2);
    canvas.drawLine(
        Offset(plot.left, plot.bottom),
        Offset(plot.right, plot.bottom),
        Paint()
          ..color = const Color(0xFF122638)
          ..strokeWidth = 2);
    // axis titles
    lbl.text = const TextSpan(
        text: 'Time (s)',
        style: TextStyle(
            color: C.navy, fontSize: 11, fontWeight: FontWeight.w900));
    lbl.layout();
    lbl.paint(canvas, Offset(plot.right - lbl.width, plot.bottom + 13));
    final vt = TextPainter(
        text: const TextSpan(
            text: 'Velocity (m/s)',
            style: TextStyle(
                color: C.navy, fontSize: 11, fontWeight: FontWeight.w900)),
        textDirection: TextDirection.ltr)
      ..layout();
    canvas.save();
    canvas.translate(26, plot.top + vt.width + 2);
    canvas.rotate(-3.14159 / 2);
    vt.paint(canvas, Offset.zero);
    canvas.restore();

    if (line == null) return;

    final color = switch (line) {
      'up' => const Color(0xFFE24A3B),
      'flat' => const Color(0xFF1E7BD6),
      _ => const Color(0xFF2E9E4F),
    };
    final (v0, v1) = switch (line) {
      'up' => (0.0, 20.0),
      'flat' => (15.0, 15.0),
      _ => (30.0, 0.0),
    };
    final pa = Offset(plot.left, vToY(v0));
    final pb = Offset(plot.right, vToY(v1));
    canvas.drawLine(
        pa,
        pb,
        Paint()
          ..color = color
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round);
    canvas.drawCircle(pa, 4, Paint()..color = color);
    canvas.drawCircle(pb, 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _GraphPainter old) =>
      old.line != line || old.hover != hover;
}
