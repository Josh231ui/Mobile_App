import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/content.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/scene_art.dart';
import '../widgets/session_page_navigation.dart';
import 'individual_challenge_screen.dart';
import 'session_challenge_screen.dart';

class _Problem {
  final String who;
  final double vi;
  final double vf;
  final double t;
  final double a;
  final double? force;
  final double? mass;
  const _Problem(this.who, this.vi, this.vf, this.t, this.a,
      {this.force, this.mass});
}

/// Sizes a practice card to its content and centres it in the free space.
/// Previously the card was stretched to the full height, which left a large
/// blank area under short questions.
class _PracticeStage extends StatelessWidget {
  const _PracticeStage({required this.children});

  final List<Widget> children;

  static const _padding = EdgeInsets.fromLTRB(10, 0, 10, 10);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final minHeight =
              math.max(0.0, constraints.maxHeight - _padding.vertical);
          return SingleChildScrollView(
            padding: _padding,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          );
        },
      );
}

class PracticeScreen extends StatefulWidget {
  final int? sessionId;
  const PracticeScreen({super.key, this.sessionId});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final _rnd = math.Random();
  final _ctrl = TextEditingController();
  late _Problem _p;
  bool? _ok;
  bool _counted = false;
  int _round = 0;

  @override
  void initState() {
    super.initState();
    _p = _gen();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  _Problem _gen() {
    switch (widget.sessionId) {
      case 1:
        return const [
          _Problem('bao-bao', 5, 15, 5, 2),
          _Problem('bao-bao', 0, 20, 4, 5),
          _Problem('bao-bao', 10, 20, 4, 2.5),
          _Problem('bao-bao', 8, 28, 6, 3.333),
        ][_round++ % 4];
      case 2:
        return const [
          _Problem('bicycle', 5, 10, 2, 2.5),
          _Problem('bicycle', 15, 5, 5, -2),
          _Problem('bicycle', 10, 10, 4, 0),
          _Problem('bus', 20, 30, 5, 2),
        ][_round++ % 4];
      case 3:
        return const [
          _Problem('cart', 0, 0, 1, 5, force: 50, mass: 10),
          _Problem('cart', 0, 0, 1, 3, force: 18, mass: 6),
          _Problem('cart', 0, 0, 1, 4, force: 32, mass: 8),
          _Problem('cart', 0, 0, 1, 2, force: 20, mass: 10),
        ][_round++ % 4];
      case 4:
        return const [
          _Problem('car', 5, 25, 4, 5),
          _Problem('car', 0, 18, 3, 6),
          _Problem('motorcycle', 10, 30, 5, 4),
          _Problem('bus', 12, 36, 6, 4),
        ][_round++ % 4];
      case 5:
        return const [
          _Problem('bus', 28, 12, 4, -4),
          _Problem('skateboarder', -4, -16, 4, -3),
          _Problem('car', 20, 10, 5, -2),
          _Problem('car', -15, -5, 5, 2),
        ][_round++ % 4];
      case 6:
        return const [
          _Problem('graph', 4, 16, 4, 3),
          _Problem('graph', 2, 2, 4, 0),
          _Problem('graph', 24, 8, 4, -4),
          _Problem('graph', 0, 20, 5, 4),
        ][_round++ % 4];
      case 7:
        return const [
          _Problem('motorcycle', 12, 24, 6, 2),
          _Problem('bus', 15, 6, 3, -3),
          _Problem('bicycle', 8, 8, 5, 0),
          _Problem('car', 10, 30, 4, 5),
        ][_round++ % 4];
      case 8:
        return const [
          _Problem('car', 5, 20, 5, 3),
          _Problem('motorcycle', 30, 10, 5, -4),
          _Problem('bicycle', 10, 10, 3, 0),
          _Problem('airplane', 0, 70, 10, 7),
          _Problem('bus', 25, 5, 4, -5),
        ][_round++ % 5];
    }
    const options = [2.0, 3.0, 4.0, 5.0, -2.0, -3.0, -4.0];
    const who = ['car', 'bicycle', 'train', 'bus', 'runner', 'motorcycle'];
    final a = options[_rnd.nextInt(options.length)];
    final t = (2 + _rnd.nextInt(5)).toDouble();
    final vi = a > 0 ? _rnd.nextInt(11).toDouble() : (-a * t + _rnd.nextInt(6));
    return _Problem(who[_rnd.nextInt(who.length)], vi, vi + a * t, t, a);
  }

  void _check() {
    final raw = _ctrl.text.replaceAll('−', '-');
    final match = RegExp(r'-?\d+(\.\d+)?').stringMatch(raw);
    final v = double.tryParse(match ?? '');
    if (v == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(l10n(context, 'Type your answer as a number first.',
                'Ilagay muna ang sagot bilang numero.'))),
      );
      return;
    }
    final s = AppScope.of(context);
    s.click();
    final ok = (v - _p.a).abs() < 0.01;
    // First attempt on this problem counts; retries do not inflate the model.
    if (_ok == null) {
      s.recordAttempt(
        // The mixed practice is formula practice, which belongs to lesson 4.
        lessonId: widget.sessionId ?? 4,
        correct: ok,
        source: 'practice',
      );
    }
    setState(() => _ok = ok);
    if (ok && !_counted) {
      _counted = true;
      s.solvedOne();
    }
  }

  void _next() {
    final practiceLimit = widget.sessionId == 8 ? 5 : 4;
    if (widget.sessionId != null && _round >= practiceLimit) {
      go(context, SessionChallengeScreen(sessionId: widget.sessionId!));
      return;
    }
    setState(() {
      _p = _gen();
      _ok = null;
      _counted = false;
      _ctrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.sessionId == 1) {
      return const _SessionOnePracticeScreen();
    }
    if (widget.sessionId == 7) {
      return const _SessionSevenPracticeScreen();
    }
    if (widget.sessionId == 2) {
      return const _SessionTwoPracticeScreen();
    }
    if (widget.sessionId == 3) {
      return const _SessionThreePracticeScreen();
    }
    if (widget.sessionId == 4) {
      return const _SessionFourPracticeScreen();
    }
    if (widget.sessionId == 5) {
      return const _SessionFivePracticeScreen();
    }
    if (widget.sessionId == 6) {
      return const _SessionSixPracticeScreen();
    }
    final s = AppScope.of(context);
    final p = _p;

    return Scaffold(
      appBar: AppBar(
          actions: const [SessionHomeButton()],
          title: Text(l10n(
              context,
              widget.sessionId == null
                  ? 'Calculation Practice'
                  : 'Session ${widget.sessionId} Practice',
              widget.sessionId == null
                  ? 'Pagsasanay sa Pagkalkula'
                  : 'Pagsasanay sa Sesyon ${widget.sessionId}'))),
      bottomNavigationBar: widget.sessionId == null
          ? null
          : SessionPageNavigationBar(
              sessionId: widget.sessionId!,
              currentPage: SessionPage.practice,
            ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
              l10n(context, 'Problems solved: ${s.problemsSolved}',
                  'Mga nalutas na problema: ${s.problemsSolved}'),
              style: TextStyle(
                  color: subText(context), fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: AppCard(
              key: ValueKey('${p.vi}-${p.vf}-${p.t}'),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.force != null
                          ? l10n(
                              context,
                              'A ${fmt(p.mass!)} kg cart experiences a net force of ${fmt(p.force!)} N. What is its acceleration?',
                              'May netong puwersang ${fmt(p.force!)} N sa karitong may bigat na ${fmt(p.mass!)} kg. Ano ang akselerasyon nito?')
                          : l10n(
                              context,
                              p.who == 'graph'
                                  ? 'A velocity-time graph rises from ${fmt(p.vi)} m/s at 2 s to ${fmt(p.vf)} m/s at 6 s. What is its slope (acceleration)?'
                                  : 'A ${p.who} changes its velocity from ${fmt(p.vi)} m/s to ${fmt(p.vf)} m/s in ${fmt(p.t)} seconds. What is its acceleration?',
                              'Nagbago ang bilis ng ${_whoTl(p.who)} mula ${fmt(p.vi)} m/s hanggang ${fmt(p.vf)} m/s sa loob ng ${fmt(p.t)} segundo. Ano ang akselerasyon nito?'),
                      style: const TextStyle(fontSize: 16, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: C.blue.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        p.force != null
                            ? 'Fnet = ${fmt(p.force!)} N\nMass = ${fmt(p.mass!)} kg'
                            : '${l10n(context, 'Initial velocity', 'Panimulang bilis')}   =  ${fmt(p.vi)} m/s\n'
                                '${l10n(context, 'Final velocity', 'Huling bilis')}     =  ${fmt(p.vf)} m/s\n'
                                '${l10n(context, 'Time', 'Oras')}                  =  ${fmt(p.t)} s',
                        style: const TextStyle(height: 1.6),
                      ),
                    ),
                  ]),
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n(context, 'Your Answer:', 'Iyong Sagot:'),
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                enabled: _ok != true,
                keyboardType: const TextInputType.numberWithOptions(
                    signed: true, decimal: true),
                decoration: InputDecoration(
                  hintText: l10n(context, 'e.g. 2', 'hal. 2'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text('m/s²',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 12),
          BigButton(l10n(context, 'CHECK ANSWER', 'SURIIN ANG SAGOT'),
              onTap: _ok == true ? null : _check),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _ok == null
                ? const SizedBox(width: double.infinity)
                : Container(
                    key: ValueKey(_ok),
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (_ok! ? C.green : C.red).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(_ok! ? Icons.check_circle : Icons.cancel,
                              color: _ok! ? C.green : C.red),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _ok!
                                  ? l10n(
                                      context,
                                      p.force != null
                                          ? 'Correct!\na = Fnet / m = ${fmt(p.force!)} / ${fmt(p.mass!)} = ${fmt(p.a)} m/s²'
                                          : 'Correct!\na = (${fmt(p.vf)} − ${fmt(p.vi)}) / ${fmt(p.t)} = ${fmt(p.a)} m/s²',
                                      p.force != null
                                          ? 'Tama!\na = Fnet / m = ${fmt(p.force!)} / ${fmt(p.mass!)} = ${fmt(p.a)} m/s²'
                                          : 'Tama!\na = (${fmt(p.vf)} − ${fmt(p.vi)}) / ${fmt(p.t)} = ${fmt(p.a)} m/s²')
                                  : l10n(
                                      context,
                                      'Not quite. Check the order of vf and vi, and the sign, then try again.',
                                      'Hindi pa tama. Suriin ang pagkakasunod ng vf at vi at ang tanda, saka subukan muli.'),
                              style: const TextStyle(height: 1.4),
                            ),
                          ),
                        ]),
                  ),
          ),
          if (_ok == true) ...[
            const SizedBox(height: 12),
            BigButton(
                widget.sessionId != null &&
                        _round >= (widget.sessionId == 8 ? 5 : 4)
                    ? l10n(context, 'NEXT: CHALLENGE', 'SUSUNOD: HAMON')
                    : l10n(context, 'NEXT PROBLEM', 'SUSUNOD NA PROBLEMA'),
                color: C.orange,
                onTap: _next),
          ],
          const SizedBox(height: 16),
          AppCard(
            color: C.yellow.withValues(alpha: 0.2),
            child: Row(children: [
              const Icon(Icons.lightbulb, color: C.yellow),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(l10n(
                      context,
                      p.force != null
                          ? 'Hint: use Newton’s Second Law, a = Fnet / m'
                          : 'Hint: use the formula  a = (vf − vi) / t',
                      p.force != null
                          ? 'Pahiwatig: gamitin ang Ikalawang Batas ni Newton, a = Fnet / m'
                          : 'Pahiwatig: gamitin ang pormulang a = (vf − vi) / t'))),
            ]),
          ),
        ],
      ),
    );
  }
}

class _AccelerationProblem {
  final String vehicle;
  final double initial;
  final double finalVelocity;
  final double time;
  final String level;
  const _AccelerationProblem(
      this.vehicle, this.initial, this.finalVelocity, this.time, this.level);

  double get acceleration => (finalVelocity - initial) / time;
  String get prompt =>
      '$vehicle accelerates from ${fmt(initial)} m/s to ${fmt(finalVelocity)} m/s in ${fmt(time)} seconds. What is its acceleration?';
  String promptFor(bool tagalog) => tagalog
      ? '$vehicle bumibilis mula ${fmt(initial)} m/s hanggang ${fmt(finalVelocity)} m/s sa loob ng ${fmt(time)} segundo. Ano ang akselerasyon nito?'
      : prompt;
}

const _sessionOneProblems = <_AccelerationProblem>[
  _AccelerationProblem('A car', 10, 20, 4, 'Easy'),
  _AccelerationProblem('A cyclist', 18, 6, 3, 'Medium'),
  _AccelerationProblem('A motorcycle', 8, 28, 5, 'Challenging'),
  _AccelerationProblem('A train', 12, 36, 9, 'Challenging'),
];

class _SessionOnePracticeScreen extends StatefulWidget {
  const _SessionOnePracticeScreen();

  @override
  State<_SessionOnePracticeScreen> createState() =>
      _SessionOnePracticeScreenState();
}

class _SessionOnePracticeScreenState extends State<_SessionOnePracticeScreen> {
  final _vi = TextEditingController(text: '5');
  final _vf = TextEditingController(text: '15');
  final _time = TextEditingController(text: '5');
  final _answer = TextEditingController();
  final Set<int> _solved = {};
  int _selected = -1; // Warm-up bao-bao example.
  bool? _correct;
  double? _computed;

  @override
  void dispose() {
    _vi.dispose();
    _vf.dispose();
    _time.dispose();
    _answer.dispose();
    super.dispose();
  }

  void _chooseProblem(int index) {
    final problem = _sessionOneProblems[index];
    setState(() {
      _selected = index;
      _correct = null;
      _computed = null;
      _vi.text = fmt(problem.initial);
      _vf.text = fmt(problem.finalVelocity);
      _time.text = fmt(problem.time);
      _answer.clear();
    });
  }

  void _submit() {
    final vi = double.tryParse(_vi.text.trim().replaceAll('−', '-'));
    final vf = double.tryParse(_vf.text.trim().replaceAll('−', '-'));
    final time = double.tryParse(_time.text.trim());
    final answer = double.tryParse(_answer.text.trim().replaceAll('−', '-'));
    if (vi == null ||
        vf == null ||
        time == null ||
        time <= 0 ||
        answer == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(l10n(
              context,
              'Enter valid values and an acceleration answer.',
              'Maglagay ng wastong mga value at sagot sa akselerasyon.'))));
      return;
    }
    final correct = (answer - (vf - vi) / time).abs() < .01;
    AppScope.of(context).click();
    // First attempt on this problem counts; retries do not inflate the model.
    if (_correct == null) {
      AppScope.of(context).recordAttempt(
        lessonId: 1,
        correct: correct,
        source: 'practice',
      );
    }
    setState(() {
      _correct = correct;
      _computed = (vf - vi) / time;
      if (correct && _selected >= 0 && _solved.add(_selected)) {
        AppScope.of(context).solvedOne();
      }
    });
  }

  void _next() {
    if (_selected == -1) {
      _chooseProblem(0);
      return;
    }
    if (_solved.length == _sessionOneProblems.length) {
      go(context, const SessionChallengeScreen(sessionId: 1));
      return;
    }
    var next = -1;
    for (var i = 0; i < _sessionOneProblems.length; i++) {
      if (!_solved.contains(i)) {
        next = i;
        break;
      }
    }
    if (next >= 0) _chooseProblem(next);
  }

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    final allDone = _solved.length == _sessionOneProblems.length;
    final warmupDone = _selected == -1 && _correct == true;
    final currentDone = _selected >= 0 && _correct == true;
    final canContinue = allDone || warmupDone || currentDone;
    final title = _selected == -1
        ? 'A bao-bao changes its velocity from 5 m/s to 15 m/s in 5 seconds. Calculate its acceleration.'
        : _sessionOneProblems[_selected].promptFor(tagalog);
    return Scaffold(
      appBar: AppBar(
          actions: const [SessionHomeButton()],
          title: Text(
              l10n(context, 'Session 1 Practice', 'Pagsasanay sa Sesyon 1'))),
      bottomNavigationBar: const SessionPageNavigationBar(
        sessionId: 1,
        currentPage: SessionPage.practice,
      ),
      body: Container(
        decoration: const BoxDecoration(
          // Light "sky" background like the Activity sheet; it fades into the
          // app-wide sky blue so the page and the nav bar meet seamlessly.
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD9F1FF), kAppBackground],
          ),
        ),
        child: Column(children: [
          const SizedBox(height: 10),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < _sessionOneProblems.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: i == _selected ? 26 : 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: isDark(context)
                            ? (i == _selected
                                ? Colors.white
                                : _solved.contains(i)
                                    ? Colors.white.withValues(alpha: .6)
                                    : Colors.white.withValues(alpha: .3))
                            : (i == _selected
                                ? C.blue
                                : _solved.contains(i)
                                    ? C.blue.withValues(alpha: .55)
                                    : C.blue.withValues(alpha: .4)),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: allDone
                ? ListView(padding: const EdgeInsets.all(10), children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(children: [
                        Text(
                            l10n(
                                context,
                                'Practice complete: ${_solved.length} / ${_sessionOneProblems.length}',
                                'Tapos na: ${_solved.length} / ${_sessionOneProblems.length}'),
                            style: const TextStyle(
                                color: C.navy,
                                fontSize: 18,
                                fontWeight: FontWeight.w900)),
                        const SizedBox(height: 8),
                        BigButton(
                          l10n(context, 'NEXT: CHALLENGE', 'SUSUNOD: HAMON'),
                          color: C.orange,
                          onTap: () => go(context,
                              const SessionChallengeScreen(sessionId: 1)),
                        ),
                      ]),
                    ),
                  ])
                : ListView(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                    children: [
                      _card(context, tagalog, title),
                      if (canContinue) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: _next,
                            icon: const Icon(Icons.arrow_forward_rounded,
                                color: Colors.white),
                            label: Text(
                              _selected == -1
                                  ? l10n(context, 'NEXT: 1', 'SUSUNOD: 1')
                                  : l10n(context, 'NEXT: ${_selected + 2}',
                                      'SUSUNOD: ${_selected + 2}'),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: C.green,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ]),
      ),
    );
  }

  static const _vehicleEmoji = ['🚗', '🚴', '🏍️', '🚆'];

  Widget _card(BuildContext context, bool tagalog, String title) {
    final dark = isDark(context);
    final warmup = _selected == -1;
    final badgeColor = warmup
        ? C.purple
        : const [C.green, C.blue, C.orange, C.orange][_selected];
    return Container(
      decoration: BoxDecoration(
        color: dark ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: dark ? Colors.white24 : const Color(0xFFB6EBFF), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(warmup ? '★' : '${_selected + 1}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 8),
            Text(
                l10n(context, warmup ? 'WARM-UP' : 'PROBLEM',
                    warmup ? 'PAG-INIT' : 'PROBLEMA'),
                style: const TextStyle(
                    color: C.blue, fontWeight: FontWeight.w900, fontSize: 13)),
          ]),
          const SizedBox(height: 10),
          Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF9AD4F5)),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFCDEEFF), Color(0xFFEDFAFF)],
              ),
            ),
            child: Stack(children: [
              // sun
              const Positioned(
                top: 10,
                right: 16,
                child: Icon(Icons.wb_sunny_rounded,
                    color: Color(0xFFFFD43D), size: 26),
              ),
              // clouds
              Positioned(
                top: 16,
                left: 18,
                child: Container(
                  width: 42,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .95),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              // grass strip
              Positioned(
                left: 0,
                right: 0,
                bottom: 20,
                height: 16,
                child: Container(color: const Color(0xFF8FD96B)),
              ),
              // road
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 22,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF5B6270),
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(13)),
                  ),
                ),
              ),
              // dashed center line
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Row(
                  children: [
                    for (var k = 0; k < 9; k++)
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          height: 2.5,
                          color: Colors.white.withValues(alpha: .8),
                        ),
                      ),
                  ],
                ),
              ),
              Positioned.fill(
                child: Align(
                  alignment: const Alignment(0, 0.45),
                  child: Text(warmup ? '🛺' : _vehicleEmoji[_selected],
                      style: const TextStyle(fontSize: 54)),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          Text(title,
              style: TextStyle(
                  fontSize: 15.5,
                  height: 1.3,
                  fontWeight: FontWeight.w800,
                  color: dark ? Colors.white : C.navy)),
          const SizedBox(height: 12),
          Text(l10n(context, 'ENTER THE VALUES', 'ILAGAY ANG MGA VALUE'),
              style: TextStyle(
                  color: dark ? Colors.white70 : C.blue,
                  fontWeight: FontWeight.w900,
                  fontSize: 12.5)),
          const SizedBox(height: 8),
          LayoutBuilder(builder: (context, constraints) {
            final width = (constraints.maxWidth - 16) / 3;
            return Row(children: [
              _numberField(context, width, 'vi (m/s)', _vi),
              const SizedBox(width: 8),
              _numberField(context, width, 'vf (m/s)', _vf),
              const SizedBox(width: 8),
              _numberField(context, width, 't (s)', _time),
            ]);
          }),
          const SizedBox(height: 8),
          _numberField(
              context,
              double.infinity,
              l10n(context, 'Your acceleration answer (m/s²)',
                  'Sagot sa akselerasyon (m/s²)'),
              _answer),
          const SizedBox(height: 10),
          AppCard(
            padding: const EdgeInsets.all(10),
            color: isDark(context)
                ? C.purple.withValues(alpha: .1)
                : const Color(0xFFE3F4FF),
            child: Row(children: [
              Icon(Icons.functions_rounded,
                  color: isDark(context) ? C.purple : C.blue),
              const SizedBox(width: 8),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(l10n(context, 'FORMULA', 'PORMULA'),
                        style: TextStyle(
                            color: isDark(context) ? null : C.blue,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                    const Text('a = (vf − vi) / t',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(
                        l10n(
                            context,
                            'a: acceleration   vf: final velocity   vi: initial velocity   t: time',
                            'a: akselerasyon   vf: panghuling bilis   vi: panimulang bilis   t: oras'),
                        style:
                            TextStyle(fontSize: 10.5, color: subText(context))),
                  ])),
            ]),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: BigButton(l10n(context, 'SUBMIT ANSWER', 'IPASA ANG SAGOT'),
                icon: Icons.send_rounded, color: C.blue, onTap: _submit),
          ),
          if (_correct != null) ...[
            const SizedBox(height: 12),
            AppCard(
              color: (_correct! ? C.green : C.red).withValues(alpha: .12),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(_correct! ? Icons.check_circle : Icons.cancel,
                    color: _correct! ? C.green : C.red),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(_correct!
                        ? l10n(
                            context,
                            'Correct! Acceleration = (${_vf.text} − ${_vi.text}) / ${_time.text} = ${fmt(_computed!)} m/s².',
                            'Tama! Akselerasyon = (${_vf.text} − ${_vi.text}) / ${_time.text} = ${fmt(_computed!)} m/s².')
                        : l10n(
                            context,
                            'Not quite. Use a = (vf − vi) / t, then try again.',
                            'Hindi pa tama. Gamitin ang a = (vf − vi) / t at subukang muli.'))),
              ]),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _numberField(BuildContext context, double width, String label,
          TextEditingController controller) =>
      SizedBox(
        width: width,
        child: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(
              signed: true, decimal: true),
          decoration: InputDecoration(
            labelText: label,
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      );
}

class _SessionSevenPracticeScreen extends StatefulWidget {
  const _SessionSevenPracticeScreen();

  @override
  State<_SessionSevenPracticeScreen> createState() =>
      _SessionSevenPracticeScreenState();
}

class _SessionSevenPracticeScreenState
    extends State<_SessionSevenPracticeScreen> {
  final Map<int, int> _answers = {};
  int _current = 0;

  static const _situations =
      <({String vehicle, String prompt, int answer, String reason})>[
    (
      vehicle: '🚗',
      prompt:
          'A car starts from rest and becomes faster. How does its velocity change?',
      answer: 0,
      reason:
          'The car is speeding up, so its velocity increases and it has positive acceleration.',
    ),
    (
      vehicle: '🚌',
      prompt: 'A bus slows down before a stop. How does its velocity change?',
      answer: 1,
      reason:
          'The bus is slowing down, so its speed decreases. Its acceleration is opposite its motion.',
    ),
    (
      vehicle: '🚴',
      prompt:
          'A bicycle turns while moving at the same speed. How does its velocity change?',
      answer: 2,
      reason:
          'The bicycle changes direction. Direction is part of velocity, so its velocity changes.',
    ),
    (
      vehicle: '✈️',
      prompt:
          'An airplane speeds up during takeoff. How does its velocity change?',
      answer: 0,
      reason:
          'The airplane is speeding up, so its velocity increases and it has positive acceleration.',
    ),
  ];

  static const _choices = [
    'Increasing speed (Positive acceleration)',
    'Decreasing speed (Negative acceleration)',
    'Changing direction',
  ];

  void _answer(int question, int choice) {
    if (_answers.containsKey(question)) return;
    AppScope.of(context).recordAttempt(
        lessonId: 7,
        correct: choice == _situations[question].answer,
        source: 'practice');
    setState(() => _answers[question] = choice);
    if (choice == _situations[question].answer) {
      AppScope.of(context).solvedOne();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    final complete = _answers.length == _situations.length;
    final score = _answers.entries
        .where((entry) => _situations[entry.key].answer == entry.value)
        .length;

    return Scaffold(
      appBar: AppBar(
        actions: const [SessionHomeButton()],
        title: Text(
            l10n(context, 'Session 7 · Practice', 'Sesyon 7 · Pagsasanay')),
      ),
      bottomNavigationBar: const SessionPageNavigationBar(
        sessionId: 7,
        currentPage: SessionPage.practice,
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF063F9B),
        ),
        child: Column(children: [
          const SizedBox(height: 10),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < _situations.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: i == _current ? 26 : 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: i == _current
                            ? Colors.white
                            : _answers.containsKey(i)
                                ? Colors.white.withValues(alpha: .6)
                                : Colors.white.withValues(alpha: .3),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: complete
                ? ListView(
                    padding: const EdgeInsets.all(10),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(children: [
                          Text(
                            l10n(context, 'Practice complete: $score / 4',
                                'Tapos na: $score / 4'),
                            style: const TextStyle(
                                color: C.navy,
                                fontSize: 18,
                                fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 8),
                          BigButton(
                            l10n(context, 'NEXT: CHALLENGE', 'SUSUNOD: HAMON'),
                            color: C.orange,
                            onTap: () => go(context,
                                const SessionChallengeScreen(sessionId: 7)),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 9),
                      _exampleCard(context),
                    ],
                  )
                : _PracticeStage(children: [
                    _practiceQuestion(context, _current, tagalog),
                    if (_answers.containsKey(_current) &&
                        _current < _situations.length - 1) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: _next,
                          icon: const Icon(Icons.arrow_forward_rounded,
                              color: Colors.white),
                          label: Text(
                            l10n(context, 'NEXT: ${_current + 2}',
                                'SUSUNOD: ${_current + 2}'),
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: C.green,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ]),
          ),
        ]),
      ),
    );
  }

  Widget _exampleCard(BuildContext context) {
    final dark = isDark(context);
    return Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: dark ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: dark ? Colors.white24 : const Color(0xFFB6EBFF), width: 2),
        ),
        child: Row(children: [
          Container(
            width: 78,
            height: 70,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F5FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text('🏍️', style: TextStyle(fontSize: 43)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n(context, 'EXAMPLE', 'HALIMBAWA'),
                  style: const TextStyle(
                      color: C.green,
                      fontSize: 13,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text(
                l10n(
                    context,
                    'A motorcycle increases its speed from 10 m/s to 25 m/s.',
                    'Bumilis ang motorsiklo mula 10 m/s hanggang 25 m/s.'),
                style: TextStyle(
                    color: dark ? Colors.white : C.navy,
                    fontSize: 11,
                    fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                l10n(context, 'Increasing speed · Positive acceleration',
                    'Tumataas na bilis · Positibong akselerasyon'),
                style: const TextStyle(
                    color: Color(0xFF14844F),
                    fontSize: 10,
                    fontWeight: FontWeight.w900),
              ),
            ]),
          ),
        ]));
  }

  void _next() => setState(() => _current++);

  Widget _practiceQuestion(BuildContext context, int index, bool tagalog) {
    final item = _situations[index];
    final selected = _answers[index];
    final answeredCorrectly = selected == item.answer;
    final dark = isDark(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: dark ? Colors.white24 : const Color(0xFF9DE8F6), width: 2),
      ),
      child: Column(children: [
        Row(children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration:
                const BoxDecoration(color: C.blue, shape: BoxShape.circle),
            child: Text('${index + 1}',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 17)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 120,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF7FD),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(item.vehicle, style: const TextStyle(fontSize: 64)),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        Text(
          tagalog ? _scenarioTl(index) : item.prompt,
          style: TextStyle(
              color: dark ? Colors.white : C.navy,
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              height: 1.25),
        ),
        const SizedBox(height: 12),
        for (var option = 0; option < _choices.length; option++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed:
                    selected == null ? () => _answer(index, option) : null,
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  backgroundColor: selected == null
                      ? (dark ? Colors.transparent : const Color(0xFFF4FAFF))
                      : option == item.answer
                          ? const Color(0xFFDDF5E5)
                          : selected == option
                              ? const Color(0xFFFFE0E2)
                              : (dark
                                  ? Colors.transparent
                                  : const Color(0xFFF4FAFF)),
                  side: BorderSide(
                    color: selected != null && option == item.answer
                        ? C.green
                        : selected != null && selected == option
                            ? C.red
                            : (dark ? Colors.white24 : const Color(0xFFD2DEEA)),
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  '${String.fromCharCode(65 + option)}. ${tagalog ? _choiceTl(option) : _choices[option]}',
                  style: TextStyle(
                      color: selected != null && option == item.answer
                          ? const Color(0xFF176B43)
                          : selected != null && selected == option
                              ? const Color(0xFFB3261E)
                              : (dark ? Colors.white : C.navy),
                      fontSize: 13,
                      fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        if (selected != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: answeredCorrectly
                  ? (dark ? const Color(0xFF122619) : const Color(0xFFE8F7ED))
                  : (dark ? const Color(0xFF2B2010) : const Color(0xFFFFF3DF)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              tagalog
                  ? answeredCorrectly
                      ? 'Tama! ${_reasonTl(index)}'
                      : 'Subukan itong paliwanag: ${_reasonTl(index)}'
                  : answeredCorrectly
                      ? 'Correct! ${item.reason}'
                      : 'Explanation: ${item.reason}',
              style: TextStyle(
                  color: answeredCorrectly
                      ? (dark
                          ? const Color(0xFF7FDCA0)
                          : const Color(0xFF176B43))
                      : (dark
                          ? const Color(0xFFFFC46B)
                          : const Color(0xFF8B5C13)),
                  fontSize: 13,
                  fontWeight: FontWeight.w700),
            ),
          ),
      ]),
    );
  }

  String _scenarioTl(int index) => const [
        'Huminto ang kotse at bumilis. Paano nagbabago ang velocity nito?',
        'Bumagal ang bus bago huminto. Paano nagbabago ang velocity nito?',
        'Lumiko ang bisikleta kahit pareho ang bilis. Paano nagbabago ang velocity nito?',
        'Bumibilis ang eroplano habang lumilipad paalis. Paano nagbabago ang velocity nito?',
      ][index];

  String _choiceTl(int index) => const [
        'Tumataas ang bilis (Positibong akselerasyon)',
        'Bumababa ang bilis (Negatibong akselerasyon)',
        'Nagbabago ang direksyon',
      ][index];

  String _reasonTl(int index) => const [
        'Bumibilis ang kotse kaya tumataas ang velocity nito.',
        'Bumabagal ang bus kaya bumababa ang bilis nito.',
        'Nagbabago ang direksyon ng bisikleta kaya nagbabago ang velocity.',
        'Bumibilis ang eroplano kaya tumataas ang velocity nito.',
      ][index];
}

class _ConceptPracticeScreen extends StatefulWidget {
  final int sessionId;
  const _ConceptPracticeScreen({required this.sessionId});

  @override
  State<_ConceptPracticeScreen> createState() => _ConceptPracticeScreenState();
}

class _ConceptPracticeScreenState extends State<_ConceptPracticeScreen> {
  int index = 0;
  int? selected;
  int score = 0;
  bool finished = false;

  List<Quiz> get questions => sessionQuizzes[widget.sessionId]!;

  void _select(int option) {
    if (selected != null || finished) return;
    final correct = option == questions[index].answer;
    AppScope.of(context)
        .recordAttempt(lessonId: widget.sessionId, correct: correct, source: 'practice');
    setState(() {
      selected = option;
      if (correct) {
        score++;
        AppScope.of(context).solvedOne();
      }
    });
  }

  void _next() {
    if (index == questions.length - 1) {
      setState(() => finished = true);
    } else {
      setState(() {
        index++;
        selected = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = questions[index];
    final tagalog = AppScope.of(context).tagalog;
    return Scaffold(
      appBar: AppBar(
          actions: const [SessionHomeButton()],
          title: Text(l10n(context, 'Session ${widget.sessionId} Practice',
              'Pagsasanay sa Sesyon ${widget.sessionId}'))),
      bottomNavigationBar: SessionPageNavigationBar(
        sessionId: widget.sessionId,
        currentPage: SessionPage.practice,
      ),
      body: finished
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.emoji_events_rounded,
                      color: C.yellow, size: 58),
                  const SizedBox(height: 12),
                  Text(
                      l10n(
                          context,
                          'Practice complete: $score / ${questions.length}',
                          'Tapos na ang pagsasanay: $score / ${questions.length}'),
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 14),
                  BigButton(l10n(context, 'TRY AGAIN', 'SUBUKAN MULI'),
                      onTap: () => setState(() {
                            index = 0;
                            selected = null;
                            score = 0;
                            finished = false;
                          })),
                  const SizedBox(height: 10),
                  BigButton(l10n(context, 'NEXT: CHALLENGE', 'SUSUNOD: HAMON'),
                      color: C.orange,
                      onTap: () => go(context,
                          SessionChallengeScreen(sessionId: widget.sessionId))),
                ]),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AnimatedBar(
                    value:
                        (index + (selected == null ? 0 : 1)) / questions.length,
                    color: C.teal),
                const SizedBox(height: 8),
                Text(
                    l10n(
                        context,
                        'Practice ${index + 1} of ${questions.length}',
                        'Pagsasanay ${index + 1} sa ${questions.length}'),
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
                      onPressed: () => _select(i),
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
                              '${String.fromCharCode(65 + i)}. ${q.optionsFor(tagalog)[i]}')),
                    ),
                  ),
                if (selected != null) ...[
                  AppCard(
                      color: (selected == q.answer ? C.green : C.orange)
                          .withValues(alpha: .14),
                      child: Text(q.whyFor(tagalog))),
                  const SizedBox(height: 12),
                  BigButton(
                      l10n(
                          context,
                          index == questions.length - 1
                              ? 'FINISH PRACTICE'
                              : 'NEXT PROBLEM',
                          index == questions.length - 1
                              ? 'TAPUSIN'
                              : 'SUSUNOD'),
                      onTap: _next),
                ],
              ],
            ),
    );
  }
}

String _whoTl(String who) => const {
      'car': 'kotse',
      'bao-bao': 'bao-bao',
      'bicycle': 'bisikleta',
      'train': 'tren',
      'bus': 'bus',
      'runner': 'mananakbo',
      'motorcycle': 'motorsiklo',
      'skateboarder': 'nag-i-skateboard',
      'graph': 'grap',
      'airplane': 'eroplano',
    }[who]!;

class _S2Example {
  final String emoji;
  final IconData? arrow;
  final String statement;
  final String statementTl;
  final int answer;
  final String reason;
  final String reasonTl;
  const _S2Example(this.emoji, this.arrow, this.statement, this.statementTl,
      this.answer, this.reason, this.reasonTl);
}

class _SessionTwoPracticeScreen extends StatefulWidget {
  const _SessionTwoPracticeScreen();

  @override
  State<_SessionTwoPracticeScreen> createState() =>
      _SessionTwoPracticeScreenState();
}

class _SessionTwoPracticeScreenState extends State<_SessionTwoPracticeScreen> {
  final Map<int, int> _answers = {};

  static const _choices = ['SPEED', 'VELOCITY', 'ACCELERATION'];
  static const _choiceColors = [C.blue, C.purple, C.green];

  static const _examples = <_S2Example>[
    _S2Example(
        '🚴',
        null,
        'A bicycle travels at 15 m/s.',
        'May bisikletang gumagalaw sa 15 m/s.',
        0,
        'Only how fast the bicycle moves is given. No direction is included.',
        'Tanging kung gaano kabilis ang bisikleta ang binigay. Walang direksiyong kasama.'),
    _S2Example(
        '🚴',
        Icons.arrow_upward_rounded,
        'A bicycle travels at 15 m/s north.',
        'May bisikletang gumagalaw sa 15 m/s pahilaga.',
        1,
        'The statement gives both speed and direction.',
        'Binibigay ng pangungusap ang bilis at direksiyon.'),
    _S2Example(
        '🚌',
        null,
        'The Bachelor Tours bus increases its speed from 10 m/s to 20 m/s.',
        'Pinapabilis ang bus ng Bachelor Tours mula 10 m/s hanggang 20 m/s.',
        2,
        'Its velocity changed because its speed increased.',
        'Nagbago ang velocity nito dahil tumaas ang speed nito.'),
    _S2Example(
        '🚌',
        Icons.turn_right_rounded,
        'The Bachelor Tours bus travels at 20 m/s east and turns north.',
        'Gumagalaw ang bus ng Bachelor Tours sa 20 m/s pasilangan at lumiliko pahilaga.',
        2,
        'Its direction changed, so its velocity changed.',
        'Nagbago ang direksiyon nito, kaya nagbago ang velocity nito.'),
  ];

  int _current = 0;

  void _answer(int index, int choice) {
    if (_answers.containsKey(index)) return;
    final correct = choice == _examples[index].answer;
    AppScope.of(context)
        .recordAttempt(lessonId: 2, correct: correct, source: 'practice');
    setState(() => _answers[index] = choice);
    if (correct) {
      AppScope.of(context).solvedOne();
    }
  }

  void _next() {
    if (_current < _examples.length - 1) {
      setState(() => _current++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    final answered = _answers.containsKey(_current);
    final complete = _answers.length == _examples.length;
    final score = _answers.entries
        .where((entry) => _examples[entry.key].answer == entry.value)
        .length;

    return Scaffold(
      appBar: AppBar(
        actions: const [SessionHomeButton()],
        title: Text(
            l10n(context, 'Session 2 · Practice', 'Sesyon 2 · Pagsasanay')),
      ),
      bottomNavigationBar: const SessionPageNavigationBar(
        sessionId: 2,
        currentPage: SessionPage.practice,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD9F1FF), kAppBackground],
          ),
        ),
        child: Column(children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              children: [
                _brandBar(context, tagalog),
                const SizedBox(height: 10),
                _titleBar(context),
                const SizedBox(height: 8),
                Text(
                  l10n(
                      context,
                      'Read each situation. Choose whether it describes SPEED, VELOCITY, or ACCELERATION. Then check the reason why.',
                      'Basahin ang bawat sitwasyon. Piliin kung ito ay SPEED, VELOCITY, o ACCELERATION. Pagkatapos, tingnan ang dahilan.'),
                  style: TextStyle(
                      color: ink(context),
                      fontSize: 11,
                      height: 1.35,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                _stepDots(),
                const SizedBox(height: 10),
                _exampleCard(context, _current, tagalog),
                const SizedBox(height: 10),
                if (answered && _current < _examples.length - 1)
                  _nextButton(context, _current + 2)
                else if (complete) ...[
                  _scoreStrip(context, score),
                  const SizedBox(height: 10),
                  BigButton(
                    l10n(context, 'NEXT: CHALLENGE', 'SUSUNOD: HAMON'),
                    color: C.orange,
                    onTap: () =>
                        go(context, const SessionChallengeScreen(sessionId: 2)),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Column(children: [
              _rememberBanner(context),
              const SizedBox(height: 10),
              _placesFooter(context),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _stepDots() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < _examples.length; i++)
            GestureDetector(
              onTap: () {
                if (i == _current) return;
                if (i <= _current || _answers.containsKey(i)) {
                  setState(() => _current = i);
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: i == _current ? 26 : 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: i == _current
                        ? C.blue
                        : _answers.containsKey(i)
                            ? C.blue.withValues(alpha: .55)
                            : C.blue.withValues(alpha: .28),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
        ],
      );

  Widget _nextButton(BuildContext context, int nextNumber) => SizedBox(
        width: double.infinity,
        height: 46,
        child: ElevatedButton.icon(
          onPressed: _next,
          icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
          label: Text(
            l10n(context, 'NEXT: $nextNumber', 'SUSUNOD: $nextNumber'),
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: C.green,
            foregroundColor: Colors.white,
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      );

  // ------------------------------------------------------------- header bars
  Widget _brandBar(BuildContext context, bool tagalog) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: C.blue,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: C.blue.withValues(alpha: .3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle),
            child: const Icon(Icons.speed_rounded, color: C.navy, size: 24),
          ),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('AccelLab',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .2)),
              Text(
                tagalog
                    ? 'Matuto. Gumalaw. Bumilis.'
                    : 'Learn. Move. Accelerate.',
                style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 9.5,
                    fontStyle: FontStyle.italic),
              ),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(999)),
            child: Text(l10n(context, 'Session 2', 'Sesyon 2'),
                style: const TextStyle(
                    color: C.blue,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900)),
          ),
        ]),
      );

  Widget _titleBar(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: const Color(0xFFDCEFFF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFB9DEF7), width: 1.2),
        ),
        child: Row(children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(9)),
            child: const Icon(Icons.search_rounded, color: C.blue, size: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n(context, 'PRACTICE: Speed, Velocity, or Acceleration?',
                  'PAGSASANAY: Speed, Velocity, o Acceleration?'),
              style: const TextStyle(
                  color: C.navy,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  height: 1.15),
            ),
          ),
        ]),
      );

  // ------------------------------------------------------------- example card
  Widget _exampleCard(BuildContext context, int index, bool tagalog) {
    final e = _examples[index];
    final answered = _answers.containsKey(index);
    final chosen = _answers[index];
    final correct = e.answer;
    final vehicle = index < 2 ? VehicleType.bicycle : VehicleType.bus;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFC9E2F7), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 7,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: C.blue, borderRadius: BorderRadius.circular(7)),
            child: Text('${index + 1}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 8),
          Text(l10n(context, 'Example ${index + 1}', 'Halimbawa ${index + 1}'),
              style: TextStyle(
                  color: ink(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w900)),
          const Spacer(),
          Text('${index + 1} / ${_examples.length}',
              style: TextStyle(
                  color: subText(context),
                  fontSize: 11,
                  fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 92,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5FF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFCFE7FA)),
            ),
            child: Stack(alignment: Alignment.center, children: [
              VehicleWidget(type: vehicle, width: 60),
              if (e.arrow != null)
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: C.blue, width: 1.4),
                    ),
                    child: Icon(e.arrow, color: C.blue, size: 14),
                  ),
                ),
            ]),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n(context, e.statement, e.statementTl),
              style: TextStyle(
                  color: ink(context),
                  fontSize: 14,
                  height: 1.3,
                  fontWeight: FontWeight.w700),
            ),
          ),
        ]),
        const SizedBox(height: 11),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            for (var c = 0; c < _choices.length; c++)
              _choiceChip(index, c, answered, chosen, correct),
          ],
        ),
        if (answered) ...[
          const SizedBox(height: 13),
          Wrap(
            spacing: 8,
            runSpacing: 5,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.check_circle_rounded,
                    color: Color(0xFF1E9E5A), size: 20),
                const SizedBox(width: 7),
                Text(l10n(context, 'Correct Answer:', 'Tamang Sagot:'),
                    style: const TextStyle(
                        color: C.blue,
                        fontSize: 14,
                        fontWeight: FontWeight.w900)),
              ]),
              _answerPill(correct),
            ],
          ),
          const SizedBox(height: 10),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n(context, 'Why?', 'Bakit?'),
                style: const TextStyle(
                    color: C.purple,
                    fontSize: 14,
                    fontWeight: FontWeight.w900)),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                l10n(context, e.reason, e.reasonTl),
                style: TextStyle(
                    color: ink(context),
                    fontSize: 14,
                    height: 1.36,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ]),
        ] else ...[
          const SizedBox(height: 10),
          Text(l10n(context, 'Tap a word to answer.', 'Pumili ng salita.'),
              style: TextStyle(
                  color: subText(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
        ],
      ]),
    );
  }

  Widget _choiceChip(
      int index, int choice, bool answered, int? chosen, int correct) {
    final color = _choiceColors[choice];
    final isCorrect = choice == correct;
    final isChosen = chosen == choice;
    final dimmed = answered && !isCorrect;

    return GestureDetector(
      onTap: answered ? null : () => _answer(index, choice),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
        decoration: BoxDecoration(
          color: dimmed ? const Color(0xFFF1F6FB) : color,
          borderRadius: BorderRadius.circular(10),
          border: answered && isCorrect
              ? Border.all(color: const Color(0xFF0F6B3B), width: 1.6)
              : answered && isChosen
                  ? Border.all(color: C.red, width: 1.6)
                  : dimmed
                      ? Border.all(
                          color: color.withValues(alpha: .4), width: 1.2)
                      : null,
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (answered && isCorrect) ...[
            const Icon(Icons.check_rounded, color: Colors.white, size: 17),
            const SizedBox(width: 4),
          ],
          Text(_choices[choice],
              style: TextStyle(
                  color: dimmed ? color.withValues(alpha: .75) : Colors.white,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .3)),
        ]),
      ),
    );
  }

  Widget _answerPill(int choice) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
        decoration: BoxDecoration(
            color: _choiceColors[choice],
            borderRadius: BorderRadius.circular(9)),
        child: Text(_choices[choice],
            style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                letterSpacing: .3)),
      );

  // ------------------------------------------------------------- bottom bits
  Widget _scoreStrip(BuildContext context, int score) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: cardColor(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFC9E2F7), width: 1.4),
        ),
        child: Row(children: [
          const Icon(Icons.emoji_events_rounded, color: C.yellow, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n(context, 'Practice complete: $score / ${_examples.length}',
                  'Tapos na ang pagsasanay: $score / ${_examples.length}'),
              style: TextStyle(
                  color: ink(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w900),
            ),
          ),
        ]),
      );

  Widget _rememberBanner(BuildContext context) => Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: const Color(0xFFE3F3FF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFB9DEF7), width: 1.2),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                color: Color(0xFFFFD83D), shape: BoxShape.circle),
            child: const Icon(Icons.lightbulb_rounded,
                color: Color(0xFF7A5A00), size: 17),
          ),
          const SizedBox(width: 9),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n(context, 'Remember!', 'Tandaan!'),
                  style: const TextStyle(
                      color: C.navy,
                      fontSize: 12,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(
                l10n(
                    context,
                    'Speed tells how fast. Velocity tells how fast and where. Acceleration when the velocity changes.',
                    'Ang speed ay nagsasabi kung gaano kabilis. Ang velocity ay gaano kabilis at saan. Acceleration kapag nagbago ang velocity.'),
                style: const TextStyle(
                    fontSize: 9.8,
                    height: 1.32,
                    color: C.navy,
                    fontWeight: FontWeight.w600),
              ),
            ]),
          ),
        ]),
      );

  Widget _placesFooter(BuildContext context) => Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .75),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFFB9DEF7)),
          ),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.location_on, color: C.red, size: 13),
            SizedBox(width: 4),
            Text(
              'TAGBINA, SURIGAO DEL SUR',
              style: TextStyle(
                  color: C.navy,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.1),
            ),
          ]),
        ),
      );
}

class _S3Problem {
  final String statement;
  final String statementTl;
  final List<String> options;
  final List<String> optionsTl;
  final int answer;
  final String reason;
  final String reasonTl;
  const _S3Problem(this.statement, this.statementTl, this.options,
      this.optionsTl, this.answer, this.reason, this.reasonTl);
}

// NOTE: per physics, #1 = 2 m/s² to the right (20−10 N, 5 kg) and #3 = 40 N
// (15+25 N) — corrected from the poster's answer key.
const _s3Problems = <_S3Problem>[
  _S3Problem(
      'A box is pushed with 20 N to the right and 10 N to the left. Its mass is 5 kg. What is its acceleration?',
      'Tinulak ang kahon ng 20 N pakanan at 10 N pakaliwa. Ang masa nito ay 5 kg. Ano ang akselerasyon nito?',
      [
        '2 m/s² to the right',
        '3 m/s² to the right',
        '6 m/s² to the left',
        '10 m/s² to the right',
      ],
      [
        '2 m/s² pakanan',
        '3 m/s² pakanan',
        '6 m/s² pakaliwa',
        '10 m/s² pakanan',
      ],
      0,
      'Fnet = 20 − 10 = 10 N, so a = Fnet / m = 10 / 5 = 2 m/s² to the right.',
      'Fnet = 20 − 10 = 10 N, kaya a = Fnet / m = 10 / 5 = 2 m/s² pakanan.'),
  _S3Problem(
      'A car experiences a net force of 30 N. Its mass is 10 kg. What is its acceleration?',
      'Nakakaranas ang kotse ng netong puwersang 30 N. Ang masa nito ay 10 kg. Ano ang akselerasyon nito?',
      ['2 m/s²', '3 m/s²', '10 m/s²', '300 m/s²'],
      ['2 m/s²', '3 m/s²', '10 m/s²', '300 m/s²'],
      1,
      'a = Fnet / m = 30 / 10 = 3 m/s².',
      'a = Fnet / m = 30 / 10 = 3 m/s².'),
  _S3Problem(
      'Two students push a box to the right with forces of 15 N and 25 N. What is the total force if both push in the same direction?',
      'Nagtulak ang dalawang estudyante ng kahon pakanan gamit ang 15 N at 25 N. Ano ang kabuuang puwersa kung sa parehong direksyon sila nagtulak?',
      ['10 N', '25 N', '40 N', '50 N'],
      ['10 N', '25 N', '40 N', '50 N'],
      2,
      'Forces in the same direction add: 15 N + 25 N = 40 N.',
      'Pinagdaragdag ang mga puwersa sa parehong direksyon: 15 N + 25 N = 40 N.'),
  _S3Problem(
      'A 10 kg cart experiences a net force of 20 N to the left. What is its acceleration?',
      'Ang karitong 10 kg ay nakakaranas ng netong puwersang 20 N pakaliwa. Ano ang akselerasyon nito?',
      [
        '2 m/s² to the left',
        '2 m/s² to the right',
        '10 m/s² to the left',
        '200 m/s² to the right',
      ],
      [
        '2 m/s² pakaliwa',
        '2 m/s² pakanan',
        '10 m/s² pakaliwa',
        '200 m/s² pakanan',
      ],
      0,
      'a = Fnet / m = 20 / 10 = 2 m/s², same direction as the net force (left).',
      'a = Fnet / m = 20 / 10 = 2 m/s², pareho ng direksyon ng netong puwersa (pakaliwa).'),
  _S3Problem(
      'Two cars experience the same net force of 60 N. Car A has a mass of 10 kg while Car B has a mass of 20 kg. Which car has greater acceleration?',
      'Pareho ang netong puwersang 60 N ng dalawang kotse. Ang Car A ay may masang 10 kg habang ang Car B ay 20 kg. Aling kotse ang mas malaki ang akselerasyon?',
      [
        'Car A',
        'Car B',
        'Both have the same acceleration',
        'Neither car accelerates',
      ],
      [
        'Car A',
        'Car B',
        'Pareho ito ng akselerasyon',
        'Walang umaakselerasyon sa kanila',
      ],
      0,
      'a = Fnet / m. Same force but smaller mass gives bigger acceleration: Car A = 6 m/s², Car B = 3 m/s².',
      'a = Fnet / m. Parehong puwersa pero mas maliit na masa ay mas malaking akselerasyon: Car A = 6 m/s², Car B = 3 m/s².'),
];

class _SessionThreePracticeScreen extends StatefulWidget {
  const _SessionThreePracticeScreen();

  @override
  State<_SessionThreePracticeScreen> createState() =>
      _SessionThreePracticeScreenState();
}

class _SessionThreePracticeScreenState
    extends State<_SessionThreePracticeScreen> {
  final Map<int, int> _answers = {};
  int _current = 0;

  static const _problemColors = [C.red, C.orange, C.green, C.blue, C.navy];
  static const _letterColors = [C.red, C.orange, C.green, Color(0xFF8BC34A)];

  void _answer(int problem, int option) {
    if (_answers.containsKey(problem)) return;
    final correct = option == _s3Problems[problem].answer;
    AppScope.of(context)
        .recordAttempt(lessonId: 3, correct: correct, source: 'practice');
    setState(() => _answers[problem] = option);
    if (correct) {
      AppScope.of(context).solvedOne();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    final complete = _answers.length == _s3Problems.length;
    final score = _answers.entries
        .where((entry) => _s3Problems[entry.key].answer == entry.value)
        .length;

    return Scaffold(
      appBar: AppBar(
        actions: const [SessionHomeButton()],
        title: Text(
            l10n(context, 'Session 3 · Practice', 'Sesyon 3 · Pagsasanay')),
      ),
      bottomNavigationBar: const SessionPageNavigationBar(
        sessionId: 3,
        currentPage: SessionPage.practice,
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF063F9B),
        ),
        child: Column(children: [
          const SizedBox(height: 10),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < _s3Problems.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: i == _current ? 26 : 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: i == _current
                            ? Colors.white
                            : _answers.containsKey(i)
                                ? Colors.white.withValues(alpha: .6)
                                : Colors.white.withValues(alpha: .3),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: complete
                ? ListView(
                    padding: const EdgeInsets.all(10),
                    children: [
                      _scoreBanner(context, score),
                      const SizedBox(height: 9),
                      BigButton(
                        l10n(context, 'NEXT: CHALLENGE', 'SUSUNOD: HAMON'),
                        color: C.orange,
                        onTap: () => go(context,
                            const SessionChallengeScreen(sessionId: 3)),
                      ),
                      const SizedBox(height: 9),
                      _rememberBanner(context),
                      const SizedBox(height: 9),
                      _placesFooter(context),
                    ],
                  )
                : _PracticeStage(children: [
                    _problemCard(context, _current, tagalog),
                    if (_answers.containsKey(_current) &&
                        _current < _s3Problems.length - 1) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: _next,
                          icon: const Icon(Icons.arrow_forward_rounded,
                              color: Colors.white),
                          label: Text(
                            l10n(context, 'NEXT: ${_current + 2}',
                                'SUSUNOD: ${_current + 2}'),
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: C.green,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ]),
          ),
        ]),
      ),
    );
  }

  void _next() => setState(() => _current++);

  Widget _problemCard(BuildContext context, int index, bool tagalog) {
    final p = _s3Problems[index];
    final answered = _answers.containsKey(index);
    final chosen = _answers[index];
    final correct = p.answer;
    final dark = isDark(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: dark ? Colors.white24 : const Color(0xFFB6EBFF), width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(7, 6, 9, 6),
          decoration: BoxDecoration(
            color: dark
                ? Colors.white.withValues(alpha: .06)
                : _problemColors[index].withValues(alpha: .08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color:
                    _problemColors[index].withValues(alpha: dark ? .28 : .16)),
          ),
          child: Row(children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _problemColors[index],
                    Color.lerp(_problemColors[index], Colors.black, .16)!,
                  ],
                ),
                borderRadius: BorderRadius.circular(9),
                boxShadow: [
                  BoxShadow(
                      color: _problemColors[index].withValues(alpha: .35),
                      blurRadius: 5,
                      offset: const Offset(0, 2)),
                ],
              ),
              child: Text('${index + 1}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 9),
            Text(l10n(context, 'PROBLEM', 'PROBLEMA'),
                style: TextStyle(
                    color: dark ? Colors.white : C.navy,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .9)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: C.blue.withValues(alpha: dark ? .22 : .10),
                  borderRadius: BorderRadius.circular(999)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.speed_rounded, size: 12, color: C.blue),
                const SizedBox(width: 3),
                Text(l10n(context, 'NET FORCE', 'NETONG PUWERSA'),
                    style: const TextStyle(
                        color: C.blue,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .4)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        _illustration(context, index, dark),
        const SizedBox(height: 12),
        Text(
          l10n(context, p.statement, p.statementTl),
          style: TextStyle(
              fontSize: 15.5,
              height: 1.3,
              fontWeight: FontWeight.w800,
              color: dark ? Colors.white : C.navy),
        ),
        const SizedBox(height: 12),
        for (var c = 0; c < 4; c++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _chip(context, index, c, dark),
          ),
        if (answered) ...[
          const SizedBox(height: 2),
          Row(children: [
            Icon(
                chosen == correct
                    ? Icons.check_circle_rounded
                    : Icons.info_rounded,
                color: chosen == correct
                    ? const Color(0xFF14844F)
                    : const Color(0xFFD32F2F),
                size: 18),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                l10n(
                    context,
                    chosen == correct
                        ? 'Correct Answer!'
                        : 'Not quite — check the green answer',
                    chosen == correct
                        ? 'Tamang Sagot!'
                        : 'Hindi tama — tingnan ang berdeng sagot'),
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: dark ? Colors.white : C.navy),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: dark
                  ? const Color(0xFF171D33)
                  : C.purple.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.help_rounded,
                  color: dark ? const Color(0xFF9C7CFF) : C.purple, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n(context, 'WHY?', 'BAKIT?'),
                          style: TextStyle(
                              color: dark ? const Color(0xFF9C7CFF) : C.purple,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              letterSpacing: .5)),
                      const SizedBox(height: 3),
                      Text(
                        l10n(context, p.reason, p.reasonTl),
                        style: TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: dark ? Colors.white70 : C.navy,
                            fontWeight: FontWeight.w600),
                      ),
                    ]),
              ),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _chip(BuildContext context, int problem, int option, bool dark) {
    final p = _s3Problems[problem];
    final answered = _answers.containsKey(problem);
    final chosen = _answers[problem];
    final isCorrect = option == p.answer;
    final letterColor = _letterColors[option];
    return GestureDetector(
      onTap: answered ? null : () => _answer(problem, option),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: !answered
              ? Colors.transparent
              : isCorrect
                  ? const Color(0xFFDDF5E5)
                  : chosen == option
                      ? const Color(0xFFFFE0E2)
                      : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: !answered
                ? (dark ? Colors.white24 : const Color(0xFFB9C6DE))
                : isCorrect
                    ? C.green
                    : chosen == option
                        ? C.red
                        : (dark ? Colors.white12 : const Color(0xFFE3E9F2)),
            width: 1.6,
          ),
        ),
        child: Row(children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration:
                BoxDecoration(color: letterColor, shape: BoxShape.circle),
            child: Text(String.fromCharCode(65 + option),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n(context, p.options[option], p.optionsTl[option]),
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  color: !answered
                      ? (dark ? Colors.white : C.navy)
                      : isCorrect
                          ? const Color(0xFF176B43)
                          : chosen == option
                              ? const Color(0xFFB3261E)
                              : (dark
                                  ? Colors.white38
                                  : C.navy.withValues(alpha: .45))),
              maxLines: 3,
              overflow: TextOverflow.visible,
            ),
          ),
        ]),
      ),
    );
  }

  Widget _illustration(BuildContext context, int index, bool dark) {
    final List<Widget> kids;
    switch (index) {
      case 0:
        kids = [
          _forceTag('10 N', C.blue, Icons.arrow_back_rounded),
          const SizedBox(width: 5),
          _crateBox(),
          const SizedBox(width: 5),
          _forceTag('20 N', C.red, Icons.arrow_forward_rounded),
          const SizedBox(width: 7),
          _massTag('m = 5 kg'),
        ];
        break;
      case 1:
        kids = [
          _forceTag('30 N', C.red, Icons.arrow_forward_rounded),
          const SizedBox(width: 5),
          const Text('🚗', style: TextStyle(fontSize: 30)),
          const SizedBox(width: 7),
          _massTag('m = 10 kg'),
        ];
        break;
      case 2:
        kids = [
          _pushingStudent(),
          const SizedBox(width: 3),
          _forceTag('15 N', C.red, Icons.arrow_forward_rounded),
          const SizedBox(width: 4),
          _crateBox(),
          const SizedBox(width: 4),
          _forceTag('25 N', C.red, Icons.arrow_forward_rounded),
          const SizedBox(width: 3),
          Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(-1, 1, 1),
            child: _pushingStudent(),
          ),
        ];
        break;
      case 3:
        kids = [
          _forceTag('20 N', C.blue, Icons.arrow_back_rounded),
          const SizedBox(width: 5),
          const Text('🛒', style: TextStyle(fontSize: 30)),
          const SizedBox(width: 7),
          _massTag('m = 10 kg'),
        ];
        break;
      default:
        kids = [
          _carCompare('Car A', '🚗', 'm = 10 kg'),
          const SizedBox(width: 10),
          _carCompare('Car B', '🚙', 'm = 20 kg'),
          const SizedBox(width: 10),
          _forceTag('Fnet = 60 N', C.blue, Icons.arrow_forward_rounded),
        ];
    }
    return Container(
      width: double.infinity,
      height: 74,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF2FBFF), Color(0xFFD5EEFF)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: dark ? Colors.white24 : const Color(0xFFB8E2FA), width: 1.2),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF5FA8D8).withValues(alpha: .16),
              blurRadius: 8,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Stack(children: [
        Positioned.fill(
            child: CustomPaint(painter: _ForceTrayPainter(dark: dark))),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: kids),
          ),
        ),
      ]),
    );
  }

  Widget _forceTag(String label, Color color, IconData icon) => Container(
        padding: const EdgeInsets.fromLTRB(7, 5, 9, 5),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, Color.lerp(color, Colors.black, .16)!],
          ),
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
                color: color.withValues(alpha: .38),
                blurRadius: 5,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 3),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w900)),
        ]),
      );

  Widget _crateBox() => Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFD2914F), Color(0xFF9A5A2B)],
          ),
          border: Border.all(color: const Color(0xFF6E3B18), width: 1.4),
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: .2),
                blurRadius: 4,
                offset: const Offset(0, 2)),
          ],
        ),
        child: const CustomPaint(painter: _CrateFacePainter()),
      );

  // Student pushing right, from the user-provided sprite image.
  Widget _pushingStudent() => SizedBox(
        width: 44,
        height: 38,
        child: Image.asset('assets/images/pushing_student.png',
            fit: BoxFit.cover, alignment: Alignment.center),
      );

  Widget _massTag(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFC3D7EC), width: 1.2),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: .07),
                blurRadius: 4,
                offset: const Offset(0, 1)),
          ],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.scale_rounded, size: 12, color: Color(0xFF5B7291)),
          const SizedBox(width: 3),
          Text(text,
              style: const TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w900, color: C.navy)),
        ]),
      );

  Widget _carCompare(String name, String emoji, String mass) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name,
              style: const TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w900, color: C.navy)),
          Text(emoji, style: const TextStyle(fontSize: 26, height: 1.1)),
          Text(mass,
              style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF5B7291))),
        ],
      );

  Widget _scoreBanner(BuildContext context, int score) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: isDark(context) ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(children: [
          Text(
            l10n(context, 'Practice complete: $score / 5',
                'Tapos na ang pagsasanay: $score / 5'),
            style: TextStyle(
                color: isDark(context) ? Colors.white : C.navy,
                fontSize: 15,
                fontWeight: FontWeight.w900),
          ),
        ]),
      );

  Widget _rememberBanner(BuildContext context) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark(context) ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration:
                const BoxDecoration(color: C.navy, shape: BoxShape.circle),
            child: const Icon(Icons.lightbulb_rounded,
                color: Color(0xFFFFD83D), size: 17),
          ),
          const SizedBox(width: 9),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n(context, 'Remember!', 'Tandaan!'),
                  style: TextStyle(
                      color: isDark(context) ? Colors.white : C.navy,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(
                l10n(
                    context,
                    'a = Fnet / m. Acceleration depends on the net force and the mass.',
                    'a = Fnet / m. Nakadepende ang akselerasyon sa netong puwersa at sa masa.'),
                style: TextStyle(
                    fontSize: 9.8,
                    height: 1.3,
                    color: isDark(context) ? Colors.white70 : C.navy,
                    fontWeight: FontWeight.w600),
              ),
            ]),
          ),
        ]),
      );

  Widget _placesFooter(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .16),
          borderRadius: BorderRadius.circular(999),
        ),
        child:
            const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.location_on, color: Colors.white, size: 13),
          SizedBox(width: 5),
          Text(
            'TAGBINA, SURIGAO DEL SUR',
            style: TextStyle(
                color: Colors.white,
                fontSize: 9.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1),
          ),
        ]),
      );
}

class _S4Problem {
  final String emoji;
  final String statement;
  final String statementTl;
  final double vi;
  final double vf;
  final double t;
  final double a;
  const _S4Problem(this.emoji, this.statement, this.statementTl, this.vi,
      this.vf, this.t, this.a);
}

const _s4Problems = <_S4Problem>[
  _S4Problem(
      '🚗',
      'A car changes from 5 m/s to 15 m/s in 5 seconds.',
      'Ang kotse ay nagbago mula 5 m/s hanggang 15 m/s sa loob ng 5 segundo.',
      5,
      15,
      5,
      2),
  _S4Problem(
      '🚴',
      'A bicycle changes from 4 m/s to 16 m/s in 6 seconds.',
      'Ang bisikleta ay nagbago mula 4 m/s hanggang 16 m/s sa loob ng 6 segundo.',
      4,
      16,
      6,
      2),
  _S4Problem(
      '🚌',
      'A bus changes from 10 m/s to 30 m/s in 10 seconds.',
      'Ang bus ay nagbago mula 10 m/s hanggang 30 m/s sa loob ng 10 segundo.',
      10,
      30,
      10,
      2),
  _S4Problem(
      '🚚',
      'A truck changes from 20 m/s to 5 m/s in 5 seconds.',
      'Ang truck ay nagbago mula 20 m/s hanggang 5 m/s sa loob ng 5 segundo.',
      20,
      5,
      5,
      -3),
];

class _SessionFourPracticeScreen extends StatefulWidget {
  const _SessionFourPracticeScreen();

  @override
  State<_SessionFourPracticeScreen> createState() =>
      _SessionFourPracticeScreenState();
}

class _SessionFourPracticeScreenState
    extends State<_SessionFourPracticeScreen> {
  final Map<int, bool> _solved = {};
  final Map<int, bool> _wrong = {};
  final Set<int> _logged = {};
  int _current = 0;
  late final List<TextEditingController> _ctrls;

  @override
  void initState() {
    super.initState();
    _ctrls = [
      for (var i = 0; i < _s4Problems.length; i++) TextEditingController()
    ];
  }

  @override
  void dispose() {
    for (final c in _ctrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _check(int index) {
    final p = _s4Problems[index];
    final raw = _ctrls[index].text.replaceAll('−', '-');
    final v = double.tryParse(raw);
    final scope = AppScope.of(context);
    scope.click();
    if (v == null) return;
    final correct = (v - p.a).abs() < 0.01;
    if (_logged.add(index)) {
      scope.recordAttempt(lessonId: 4, correct: correct, source: 'practice');
    }
    if (correct) {
      if (_solved[index] != true) scope.solvedOne();
      setState(() {
        _solved[index] = true;
        _wrong.remove(index);
      });
    } else {
      setState(() => _wrong[index] = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final complete = _solved.length == _s4Problems.length;
    final score = _solved.length;

    return Scaffold(
      appBar: AppBar(
        actions: const [SessionHomeButton()],
        title: Text(
            l10n(context, 'Session 4 · Practice', 'Sesyon 4 · Pagsasanay')),
      ),
      bottomNavigationBar: const SessionPageNavigationBar(
        sessionId: 4,
        currentPage: SessionPage.practice,
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF063F9B),
        ),
        child: Column(children: [
          const SizedBox(height: 10),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < _s4Problems.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: i == _current ? 26 : 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: i == _current
                            ? Colors.white
                            : _solved[i] == true
                                ? Colors.white.withValues(alpha: .6)
                                : Colors.white.withValues(alpha: .3),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: complete
                ? ListView(
                    padding: const EdgeInsets.all(10),
                    children: [
                      _scoreBanner(context, score),
                      const SizedBox(height: 9),
                      BigButton(
                        l10n(context, 'NEXT: CHALLENGE', 'SUSUNOD: HAMON'),
                        color: C.orange,
                        onTap: () => go(context,
                            const SessionChallengeScreen(sessionId: 4)),
                      ),
                      const SizedBox(height: 9),
                      _rememberBanner(context),
                      const SizedBox(height: 9),
                      _placesFooter(context),
                    ],
                  )
                : _PracticeStage(children: [
                    _problemCard(context, _current),
                    if (_solved[_current] == true &&
                        _current < _s4Problems.length - 1) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: _next,
                          icon: const Icon(Icons.arrow_forward_rounded,
                              color: Colors.white),
                          label: Text(
                            l10n(context, 'NEXT: ${_current + 2}',
                                'SUSUNOD: ${_current + 2}'),
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: C.green,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ]),
          ),
        ]),
      ),
    );
  }

  void _next() => setState(() => _current++);

  Widget _problemCard(BuildContext context, int index) {
    final p = _s4Problems[index];
    final solved = _solved[index] == true;
    final wrong = _wrong[index] == true;
    final dark = isDark(context);
    final badgeColor = const [C.red, C.orange, C.green, C.blue][index];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: dark ? Colors.white24 : const Color(0xFFB6EBFF), width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('${index + 1}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n(context, p.statement, p.statementTl),
              style: TextStyle(
                  fontSize: 15,
                  height: 1.3,
                  fontWeight: FontWeight.w800,
                  color: dark ? Colors.white : C.navy),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              width: 92,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFE6F5FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(p.emoji, style: const TextStyle(fontSize: 52)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: C.blue.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n(context, 'Given:', 'Bigay:'),
                          style: const TextStyle(
                              color: C.blue,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: .5)),
                      const SizedBox(height: 4),
                      Text('vᵢ = ${fmt(p.vi)} m/s',
                          style: TextStyle(
                              color: isDark(context) ? Colors.white : C.navy,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              height: 1.35)),
                      Text('v_f = ${fmt(p.vf)} m/s',
                          style: TextStyle(
                              color: isDark(context) ? Colors.white : C.navy,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              height: 1.35)),
                      Text('t = ${fmt(p.t)} s',
                          style: TextStyle(
                              color: isDark(context) ? Colors.white : C.navy,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              height: 1.35)),
                    ]),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
              color: C.blue, borderRadius: BorderRadius.circular(999)),
          child: Text(l10n(context, 'Solution:', 'Solusyon:'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900)),
        ),
        const SizedBox(height: 8),
        Text('a = (vf − vi) ÷ t',
            style: TextStyle(
                color: isDark(context) ? Colors.white : C.navy,
                fontSize: 17,
                fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        if (!solved) ...[
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                  color: const Color(0xFFFFC7D9),
                  borderRadius: BorderRadius.circular(999)),
              child: Text(l10n(context, 'Acceleration', 'Akselerasyon'),
                  style: const TextStyle(
                      color: C.navy,
                      fontSize: 12,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: 46,
                child: TextField(
                  controller: _ctrls[index],
                  readOnly: wrong,
                  keyboardType: const TextInputType.numberWithOptions(
                      signed: true, decimal: true),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w900, color: C.navy),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: '?',
                    hintStyle: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: C.navy.withValues(alpha: .5)),
                    suffixText: ' m/s²',
                    suffixStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: C.navy),
                    fillColor: Colors.white,
                    filled: true,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                            color: wrong ? C.red : const Color(0xFFB6EBFF),
                            width: 1.6)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            const BorderSide(color: C.blue, width: 1.6)),
                  ),
                  onChanged: (_) {
                    if (wrong) setState(() => _wrong.remove(index));
                  },
                  onSubmitted: (_) => _check(index),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 46,
              width: 58,
              child: ElevatedButton(
                onPressed: () => _check(index),
                style: ElevatedButton.styleFrom(
                  backgroundColor: C.blue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Icon(Icons.check_rounded, size: 26),
              ),
            ),
          ]),
          if (wrong) ...[
            const SizedBox(height: 6),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.info_rounded,
                  color: Color(0xFFB41F07), size: 17),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                    l10n(
                        context,
                        'Not quite. Take vf − vi first, then divide by t. Watch the sign!',
                        'Hindi pa tama. Kunin muna ang vf − vi, tapos hatiin sa t. Pansinin ang tanda!'),
                    style: const TextStyle(
                        color: Color(0xFFB41F07),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        height: 1.25)),
              ),
            ]),
          ],
        ] else ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFDDF5E5),
              borderRadius: BorderRadius.circular(12),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('a = ( ${fmt(p.vf)} − ${fmt(p.vi)} ) ÷ ${fmt(p.t)}',
                  style: const TextStyle(
                      color: C.navy,
                      fontSize: 14,
                      fontWeight: FontWeight.w800)),
              Text('a = ${fmt(p.vf - p.vi)} ÷ ${fmt(p.t)}',
                  style: const TextStyle(
                      color: C.navy,
                      fontSize: 14,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(
                  l10n(context, 'Acceleration = ${fmt(p.a)} m/s²',
                      'Akselerasyon = ${fmt(p.a)} m/s²'),
                  style: const TextStyle(
                      color: Color(0xFF176B43),
                      fontSize: 15,
                      fontWeight: FontWeight.w900)),
            ]),
          ),
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.check_circle_rounded,
                color: Color(0xFF14844F), size: 18),
            const SizedBox(width: 6),
            Text(l10n(context, 'Correct Answer!', 'Tamang Sagot!'),
                style: const TextStyle(
                    color: Color(0xFF14844F),
                    fontSize: 13,
                    fontWeight: FontWeight.w900)),
          ]),
        ],
      ]),
    );
  }

  Widget _scoreBanner(BuildContext context, int score) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: isDark(context) ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Text(
            l10n(context, 'Practice complete: $score / 4',
                'Tapos na ang pagsasanay: $score / 4'),
            style: TextStyle(
                color: isDark(context) ? Colors.white : C.navy,
                fontSize: 15,
                fontWeight: FontWeight.w900),
          ),
        ),
      );

  Widget _rememberBanner(BuildContext context) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark(context) ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration:
                const BoxDecoration(color: C.navy, shape: BoxShape.circle),
            child: const Icon(Icons.lightbulb_rounded,
                color: Color(0xFFFFD83D), size: 17),
          ),
          const SizedBox(width: 9),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n(context, 'Remember!', 'Tandaan!'),
                  style: TextStyle(
                      color: isDark(context) ? Colors.white : C.navy,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text('a = (vf − vi) ÷ t',
                  style: TextStyle(
                      color: isDark(context) ? Colors.white : C.navy,
                      fontSize: 15,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(
                l10n(
                    context,
                    'Acceleration is the change in velocity divided by time.',
                    'Ang akselerasyon ay ang pagbabago ng velocity na hinati sa oras.'),
                style: TextStyle(
                    fontSize: 9.8,
                    height: 1.3,
                    color: isDark(context) ? Colors.white70 : C.navy,
                    fontWeight: FontWeight.w600),
              ),
            ]),
          ),
        ]),
      );

  Widget _placesFooter(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .16),
          borderRadius: BorderRadius.circular(999),
        ),
        child:
            const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.location_on, color: Colors.white, size: 13),
          SizedBox(width: 5),
          Text(
            'TAGBINA, SURIGAO DEL SUR',
            style: TextStyle(
                color: Colors.white,
                fontSize: 9.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1),
          ),
        ]),
      );
}

class _S5Problem {
  final String vi;
  final String vf;
  final String arrowColor;
  final String carEmoji;
  final bool positive; // true = speeding up (positive acceleration)
  const _S5Problem(
      this.vi, this.vf, this.arrowColor, this.carEmoji, this.positive);
}

const _s5Problems = <_S5Problem>[
  _S5Problem('5', '10', 'green', '🚗', true),
  _S5Problem('30', '20', 'red', '🚙', false),
  _S5Problem('10', '25', 'green', '🚗', true),
  _S5Problem('40', '15', 'red', '🚙', false),
];

class _BlockyArrowPainter extends CustomPainter {
  final Color color;
  const _BlockyArrowPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    // Straight shaft with slightly rounded ends.
    final shaftTop = size.height * 0.32;
    final shaftBottom = size.height * 0.68;
    final shaftEnd = size.width * 0.54;
    canvas.drawRRect(
      RRect.fromLTRBR(
          0, shaftTop, shaftEnd, shaftBottom, const Radius.circular(3)),
      paint,
    );
    // Big triangular head, taller than the shaft.
    final path = Path()
      ..moveTo(shaftEnd - size.width * 0.05, size.height * 0.04)
      ..lineTo(size.width * 0.99, size.height * 0.5)
      ..lineTo(shaftEnd - size.width * 0.05, size.height * 0.96)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BlockyArrowPainter old) => old.color != color;
}

class _SideCarPainter extends CustomPainter {
  final Color color;
  const _SideCarPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    // Lower body.
    canvas.drawRRect(
      RRect.fromLTRBR(
          0, h * 0.50, w * 0.99, h * 0.82, Radius.circular(h * 0.14)),
      Paint()..color = color,
    );
    // Cabin (shifted slightly right so the car faces right).
    canvas.drawRRect(
      RRect.fromLTRBR(
          w * 0.18, h * 0.16, w * 0.86, h * 0.60, Radius.circular(h * 0.12)),
      Paint()..color = color,
    );
    // Windows (light glass).
    final glass = Paint()..color = const Color(0xFFDCEFFB);
    canvas.drawRRect(
      RRect.fromLTRBR(
          w * 0.28, h * 0.24, w * 0.50, h * 0.52, Radius.circular(h * 0.05)),
      glass,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
          w * 0.56, h * 0.24, w * 0.78, h * 0.52, Radius.circular(h * 0.05)),
      glass,
    );
    // Headlight at the front.
    canvas.drawCircle(Offset(w * 0.93, h * 0.64), h * 0.07,
        Paint()..color = const Color(0xFFFFF3B0));
    // Wheels with grey hubs.
    final tyre = Paint()..color = const Color(0xFF263238);
    canvas.drawCircle(Offset(w * 0.26, h * 0.84), h * 0.155, tyre);
    canvas.drawCircle(Offset(w * 0.78, h * 0.84), h * 0.155, tyre);
    final hub = Paint()..color = const Color(0xFFB9C4CC);
    canvas.drawCircle(Offset(w * 0.26, h * 0.84), h * 0.07, hub);
    canvas.drawCircle(Offset(w * 0.78, h * 0.84), h * 0.07, hub);
  }

  @override
  bool shouldRepaint(_SideCarPainter old) => old.color != color;
}

class _SessionFivePracticeScreen extends StatefulWidget {
  const _SessionFivePracticeScreen();

  @override
  State<_SessionFivePracticeScreen> createState() =>
      _SessionFivePracticeScreenState();
}

class _SessionFivePracticeScreenState
    extends State<_SessionFivePracticeScreen> {
  final Map<int, bool> _answers = {}; // problem index -> chosen positive?
  final _problemColors = const [C.red, C.orange, C.green, C.blue];
  int _current = 0;

  void _answer(int problem, bool chosenPositive) {
    if (_answers.containsKey(problem)) return;
    final correct = _s5Problems[problem].positive;
    AppScope.of(context).recordAttempt(
        lessonId: 5, correct: chosenPositive == correct, source: 'practice');
    setState(() => _answers[problem] = chosenPositive);
    if (chosenPositive == correct) {
      AppScope.of(context).solvedOne();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    final complete = _answers.length == _s5Problems.length;
    final score = _answers.entries
        .where((entry) => _s5Problems[entry.key].positive == entry.value)
        .length;
    final dark = isDark(context);

    return Scaffold(
      appBar: AppBar(
        actions: const [SessionHomeButton()],
        title: Text(
            l10n(context, 'Session 5 · Practice', 'Sesyon 5 · Pagsasanay')),
      ),
      bottomNavigationBar: const SessionPageNavigationBar(
        sessionId: 5,
        currentPage: SessionPage.practice,
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF063F9B),
        ),
        child: Column(children: [
          const SizedBox(height: 10),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < _s5Problems.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: i == _current ? 26 : 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: i == _current
                            ? Colors.white
                            : _answers.containsKey(i)
                                ? Colors.white.withValues(alpha: .6)
                                : Colors.white.withValues(alpha: .3),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: complete
                ? ListView(
                    padding: const EdgeInsets.all(10),
                    children: [
                      _scoreBanner(context, score),
                      const SizedBox(height: 9),
                      BigButton(
                        l10n(context, 'NEXT: CHALLENGE', 'SUSUNOD: HAMON'),
                        color: C.orange,
                        onTap: () => go(context,
                            const SessionChallengeScreen(sessionId: 5)),
                      ),
                      const SizedBox(height: 9),
                      _rememberBanner(context),
                      const SizedBox(height: 9),
                      _placesFooter(context),
                    ],
                  )
                : _PracticeStage(children: [
                    _problemCard(context, _current, tagalog, dark),
                    if (_answers.containsKey(_current) &&
                        _current < _s5Problems.length - 1) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: _next,
                          icon: const Icon(Icons.arrow_forward_rounded,
                              color: Colors.white),
                          label: Text(
                            l10n(context, 'NEXT: ${_current + 2}',
                                'SUSUNOD: ${_current + 2}'),
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: C.green,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ]),
          ),
        ]),
      ),
    );
  }

  void _next() => setState(() => _current++);

  Widget _problemCard(
      BuildContext context, int index, bool tagalog, bool dark) {
    final p = _s5Problems[index];
    final answered = _answers.containsKey(index);
    final chosen = _answers[index];
    final correct = p.positive;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: dark ? Colors.white24 : const Color(0xFFB6EBFF), width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _problemColors[index],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('${index + 1}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${p.vi} m/s → ${p.vf} m/s',
              style: TextStyle(
                  fontSize: 18,
                  height: 1.3,
                  fontWeight: FontWeight.w900,
                  color: dark ? Colors.white : C.navy),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        // Cars driving on a road scene, with an arrow between them.
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 120,
            width: double.infinity,
            child: Stack(children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFBFE8FF), Color(0xFFEAF8FF)],
                    ),
                  ),
                ),
              ),
              // City skyline sitting on the road.
              Positioned(
                  left: 0,
                  right: 0,
                  bottom: 28,
                  height: 60,
                  child: CustomPaint(painter: CitySkylinePainter())),
              // Road with dashes.
              Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(height: 28, color: const Color(0xFF3F4657))),
              Positioned(
                  left: 0,
                  right: 0,
                  bottom: 12,
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                          7,
                          (_) => Container(
                              width: 22,
                              height: 3.5,
                              decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .9),
                                  borderRadius: BorderRadius.circular(2)))))),
              // The two cars and the arrow between them.
              Positioned(
                left: 0,
                right: 0,
                bottom: 4,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    CustomPaint(
                      size: const Size(66, 45),
                      painter: _SideCarPainter(p.arrowColor == 'green'
                          ? const Color(0xFFD9342B)
                          : const Color(0xFF1E6BD6)),
                    ),
                    const SizedBox(width: 12),
                    CustomPaint(
                      size: const Size(78, 51),
                      painter: _BlockyArrowPainter(
                        p.arrowColor == 'green'
                            ? const Color(0xFF3E8E50)
                            : const Color(0xFFF8332F),
                      ),
                    ),
                    const SizedBox(width: 12),
                    CustomPaint(
                      size: const Size(66, 45),
                      painter: _SideCarPainter(p.arrowColor == 'green'
                          ? const Color(0xFFD9342B)
                          : const Color(0xFF1E6BD6)),
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        // Two toggle buttons: Positive / Negative
        Row(children: [
          _toggleButton(context, index, true, dark),
          const SizedBox(width: 10),
          _toggleButton(context, index, false, dark),
        ]),
        if (answered) ...[
          const SizedBox(height: 10),
          Row(children: [
            Icon(
                chosen == correct
                    ? Icons.check_circle_rounded
                    : Icons.info_rounded,
                color: chosen == correct
                    ? const Color(0xFF14844F)
                    : const Color(0xFFD32F2F),
                size: 18),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                l10n(
                    context,
                    chosen == correct
                        ? 'Correct Answer!'
                        : 'Not quite — check the green answer',
                    chosen == correct
                        ? 'Tamang Sagot!'
                        : 'Hindi tama — tingnan ang berdeng sagot'),
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: dark ? Colors.white : C.navy),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFDDF5E5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              l10n(
                  context,
                  p.positive
                      ? 'Speeding up means positive acceleration.'
                      : 'Slowing down means negative acceleration.',
                  p.positive
                      ? 'Pagbilis ang ibig sabihin ng positibong akselerasyon.'
                      : 'Pagbagal ang ibig sabihin ng negatibong akselerasyon.'),
              style: const TextStyle(
                  fontSize: 13,
                  height: 1.3,
                  color: Color(0xFF176B43),
                  fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ]),
    );
  }

  Widget _toggleButton(
      BuildContext context, int index, bool positive, bool dark) {
    final p = _s5Problems[index];
    final answered = _answers.containsKey(index);
    final chosen = _answers[index];
    final correct = p.positive;
    final isCorrect = positive == correct;

    // Determine colors
    Color bgColor;
    Color borderColor;
    Color textColor;

    if (!answered) {
      bgColor = const Color(0xFFE6F5FF).withValues(alpha: .5);
      borderColor = positive ? const Color(0xFF14844F) : C.red;
      textColor =
          dark ? Colors.white : (positive ? const Color(0xFF14844F) : C.red);
    } else if (isCorrect) {
      bgColor = const Color(0xFFDDF5E5);
      borderColor = C.green;
      textColor = const Color(0xFF176B43);
    } else if (chosen == positive) {
      // User chose this one but it's wrong
      bgColor = const Color(0xFFFFE0E2);
      borderColor = C.red;
      textColor = const Color(0xFFB3261E);
    } else {
      bgColor = Colors.transparent;
      borderColor = Colors.transparent;
      textColor = dark ? Colors.white70 : C.navy;
    }

    return Expanded(
      child: GestureDetector(
        onTap: answered ? null : () => _answer(index, positive),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 2),
          ),
          child: Row(children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: answered && isCorrect
                    ? C.green
                    : (positive ? const Color(0xFF14844F) : C.red),
                shape: BoxShape.circle,
              ),
              child: Text(
                positive ? '+' : '−',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                l10n(
                    context,
                    positive
                        ? 'Positive acceleration'
                        : 'Negative acceleration',
                    positive
                        ? 'Positibong akselerasyon'
                        : 'Negatibong akselerasyon'),
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    color: textColor),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _scoreBanner(BuildContext context, int score) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: isDark(context) ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Text(
            l10n(context, 'Practice complete: $score / 4',
                'Tapos na ang pagsasanay: $score / 4'),
            style: TextStyle(
                color: isDark(context) ? Colors.white : C.navy,
                fontSize: 15,
                fontWeight: FontWeight.w900),
          ),
        ),
      );

  Widget _rememberBanner(BuildContext context) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark(context) ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration:
                const BoxDecoration(color: C.navy, shape: BoxShape.circle),
            child: const Icon(Icons.lightbulb_rounded,
                color: Color(0xFFFFD83D), size: 17),
          ),
          const SizedBox(width: 9),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n(context, 'Remember!', 'Tandaan!'),
                  style: TextStyle(
                      color: isDark(context) ? Colors.white : C.navy,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text('a = (vf − vi) ÷ t',
                  style: TextStyle(
                      color: isDark(context) ? Colors.white : C.navy,
                      fontSize: 15,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(
                l10n(
                    context,
                    'If vf > vi, acceleration is positive (speeding up). If vf < vi, acceleration is negative (slowing down).',
                    'Kung mas malaki ang vf kaysa sa vi, positibo ang akselerasyon (pagbilis). Kung mas maliit ang vf kaysa sa vi, negatibo ang akselerasyon (pagbagal).'),
                style: TextStyle(
                    fontSize: 9.8,
                    height: 1.3,
                    color: isDark(context) ? Colors.white70 : C.navy,
                    fontWeight: FontWeight.w600),
              ),
            ]),
          ),
        ]),
      );
  Widget _placesFooter(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .16),
          borderRadius: BorderRadius.circular(999),
        ),
        child:
            const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.location_on, color: Colors.white, size: 13),
          SizedBox(width: 5),
          Text(
            'TAGBINA, SURIGAO DEL SUR',
            style: TextStyle(
                color: Colors.white,
                fontSize: 9.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1),
          ),
        ]),
      );
}

// ---------------- Session 6 · Practice (Read the Graph) ----------------

class _S6Option {
  final String en;
  final String tl;
  const _S6Option(this.en, this.tl);
}

class _S6Problem {
  final String questionEn;
  final String questionTl;
  final List<_S6Option> options;
  final int correct;
  final double vStart;
  final double vEnd;
  final Color lineColor;
  final Color accent;
  const _S6Problem({
    required this.questionEn,
    required this.questionTl,
    required this.options,
    required this.correct,
    required this.vStart,
    required this.vEnd,
    required this.lineColor,
    required this.accent,
  });
}

const _s6AccelerationOptions = [
  _S6Option('Positive acceleration', 'Akselerasyong positibo'),
  _S6Option('Negative acceleration', 'Akselerasyong negatibo'),
  _S6Option('Zero acceleration', 'Akselerasyong zero'),
];

const _s6VelOptions4 = [
  _S6Option('0 m/s', '0 m/s'),
  _S6Option('10 m/s', '10 m/s'),
  _S6Option('20 m/s', '20 m/s'),
  _S6Option('30 m/s', '30 m/s'),
];

const _s6VelOptions5 = [
  _S6Option('0 m/s', '0 m/s'),
  _S6Option('5 m/s', '5 m/s'),
  _S6Option('15 m/s', '15 m/s'),
  _S6Option('20 m/s', '20 m/s'),
];

const _s6Problems = <_S6Problem>[
  _S6Problem(
    questionEn: 'What type of acceleration is shown in the graph?',
    questionTl: 'Anong uri ng akselerasyon ang ipinapakita sa graph?',
    options: _s6AccelerationOptions,
    correct: 0,
    vStart: 5,
    vEnd: 30,
    lineColor: Color(0xFFE03A2F),
    accent: Color(0xFF4C6FE8),
  ),
  _S6Problem(
    questionEn: 'What type of acceleration is shown in the graph?',
    questionTl: 'Anong uri ng akselerasyon ang ipinapakita sa graph?',
    options: _s6AccelerationOptions,
    correct: 2,
    vStart: 20,
    vEnd: 20,
    lineColor: Color(0xFF27AE60),
    accent: C.green,
  ),
  _S6Problem(
    questionEn: 'What type of acceleration is shown in the graph?',
    questionTl: 'Anong uri ng akselerasyon ang ipinapakita sa graph?',
    options: _s6AccelerationOptions,
    correct: 1,
    vStart: 30,
    vEnd: 10,
    lineColor: Color(0xFF2F6FD8),
    accent: C.orange,
  ),
  _S6Problem(
    questionEn: 'What is the initial velocity at t = 0 s?',
    questionTl: 'Ano ang panimulang bilis sa t = 0 s?',
    options: _s6VelOptions4,
    correct: 1,
    vStart: 10,
    vEnd: 30,
    lineColor: Color(0xFF9B51E0),
    accent: C.yellow,
  ),
  _S6Problem(
    questionEn: 'What is the final velocity at t = 5 s?',
    questionTl: 'Ano ang panghuling bilis sa t = 5 s?',
    options: _s6VelOptions5,
    correct: 2,
    vStart: 30,
    vEnd: 15,
    lineColor: Color(0xFFF2994A),
    accent: Color(0xFFF06AA7),
  ),
  _S6Problem(
    questionEn:
        "A car's velocity changes from 5 m/s to 15 m/s in 5 seconds. What type of acceleration is this?",
    questionTl:
        'Nagbago ang bilis ng sasakyan mula 5 m/s hanggang 15 m/s sa 5 segundo. Anong uri ng akselerasyon ito?',
    options: _s6AccelerationOptions,
    correct: 0,
    vStart: 5,
    vEnd: 15,
    lineColor: Color(0xFFE03A2F),
    accent: Color(0xFFF06AA7),
  ),
];

TextPainter _s6Label(String text,
    {double fontSize = 6.5,
    FontWeight weight = FontWeight.w600,
    Color color = const Color(0xFF23325E)}) {
  final tp = TextPainter(
    text: TextSpan(
        text: text,
        style: TextStyle(
            color: color, fontSize: fontSize, fontWeight: weight, height: 1.0)),
    textDirection: TextDirection.ltr,
  )..layout();
  return tp;
}

class _S6GraphPainter extends CustomPainter {
  final double vStart;
  final double vEnd;
  final Color lineColor;
  const _S6GraphPainter(
      {required this.vStart, required this.vEnd, required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    // Whole mini-chart sits on a white panel so it reads in both themes.
    canvas.drawRRect(
        RRect.fromLTRBR(
            0, 0, size.width, size.height, const Radius.circular(6)),
        Paint()..color = Colors.white);
    const left = 24.0;
    final right = size.width - 5;
    const top = 17.0;
    final bottom = size.height - 22.0;
    double xf(double t) => left + (t / 5) * (right - left);
    double yf(double v) => bottom - (v / 32) * (bottom - top);

    final grid = Paint()
      ..color = const Color(0xFFD7E0F0)
      ..strokeWidth = 0.8;
    for (final t in const [1.0, 2.0, 3.0, 4.0]) {
      canvas.drawLine(Offset(xf(t), top), Offset(xf(t), bottom), grid);
    }
    for (final v in const [10.0, 20.0, 30.0]) {
      canvas.drawLine(Offset(left, yf(v)), Offset(right, yf(v)), grid);
    }

    const axisColor = Color(0xFF23325E);
    final axisPaint = Paint()
      ..color = axisColor
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(left, top), Offset(left, bottom), axisPaint);
    canvas.drawLine(Offset(left, bottom), Offset(right, bottom), axisPaint);
    canvas.drawPath(
      Path()
        ..moveTo(left - 3, top + 4)
        ..lineTo(left, top - 2.5)
        ..lineTo(left + 3, top + 4)
        ..close(),
      Paint()..color = axisColor,
    );
    canvas.drawPath(
      Path()
        ..moveTo(right - 4, bottom - 3)
        ..lineTo(right + 2.5, bottom)
        ..lineTo(right - 4, bottom + 3)
        ..close(),
      Paint()..color = axisColor,
    );

    canvas.drawLine(
        Offset(xf(0), yf(vStart)),
        Offset(xf(5), yf(vEnd)),
        Paint()
          ..color = lineColor
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round);

    for (final v in const [10.0, 20.0, 30.0]) {
      final tp = _s6Label(v.toStringAsFixed(0));
      tp.paint(canvas, Offset(left - tp.width - 3, yf(v) - tp.height / 2));
    }
    for (final t in const [1.0, 2.0, 3.0, 4.0, 5.0]) {
      final tp = _s6Label(t.toStringAsFixed(0));
      tp.paint(canvas, Offset(xf(t) - tp.width / 2, bottom + 3.5));
    }
    final vUnit = _s6Label('Velocity (m/s)', weight: FontWeight.w700);
    vUnit.paint(canvas, const Offset(2, 1));
    final tUnit = _s6Label('Time (s)', weight: FontWeight.w700);
    tUnit.paint(canvas, Offset(right - tUnit.width, bottom + 12));
  }

  @override
  bool shouldRepaint(_S6GraphPainter old) =>
      old.vStart != vStart || old.vEnd != vEnd || old.lineColor != lineColor;
}

class _SessionSixPracticeScreen extends StatefulWidget {
  const _SessionSixPracticeScreen();

  @override
  State<_SessionSixPracticeScreen> createState() =>
      _SessionSixPracticeScreenState();
}

class _SessionSixPracticeScreenState extends State<_SessionSixPracticeScreen> {
  final Map<int, int> _picked = {};
  final Set<int> _counted = {};
  final List<int?> _blanks = [null, null, null];
  bool _blanksChecked = false;
  bool _blanksCounted = false;
  int _current = 0;

  static const _blankWordsEn = ['positive', 'zero', 'negative'];
  static const _blankWordsTl = ['positibo', 'zero', 'negatibo'];
  static const _blankCorrect = [0, 1, 2];
  static const _blankPromptsEn = [
    'Velocity increases',
    'Velocity stays constant',
    'Velocity decreases',
  ];
  static const _blankPromptsTl = [
    'Tumataas ang bilis',
    'Walang pagbabago sa bilis',
    'Bumababa ang bilis',
  ];

  void _pick(int index, int option) {
    if (_picked[index] == option) return;
    final firstPick = _picked[index] == null;
    final correct = option == _s6Problems[index].correct;
    if (firstPick) {
      AppScope.of(context)
          .recordAttempt(lessonId: 6, correct: correct, source: 'practice');
    }
    final wasCorrectPick = _picked[index] == _s6Problems[index].correct;
    setState(() => _picked[index] = option);
    if (correct && !wasCorrectPick && _counted.add(index)) {
      AppScope.of(context).solvedOne();
    }
  }

  void _cycleBlank(int i) {
    setState(() {
      _blanks[i] = _blanks[i] == null ? 0 : (_blanks[i]! + 1) % 3;
      _blanksChecked = false;
    });
  }

  void _checkBlanks() {
    AppScope.of(context).click();
    if (_blanks.any((b) => b == null)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(l10n(context, 'Fill in all blanks first.',
              'Punan muna ang lahat ng patlang.'))));
      return;
    }
    setState(() {
      _blanksChecked = true;
      if (_blankCorrect
              .asMap()
              .entries
              .every((e) => _blanks[e.key] == e.value) &&
          !_blanksCounted) {
        _blanksCounted = true;
        AppScope.of(context).solvedOne();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tagalog = AppScope.of(context).tagalog;
    final dark = isDark(context);
    final complete = _picked.length == _s6Problems.length && _blanksCounted;
    final score = _picked.entries
        .where((entry) => _s6Problems[entry.key].correct == entry.value)
        .length;

    return Scaffold(
      appBar: AppBar(
          actions: const [SessionHomeButton()],
          title: Text(
              l10n(context, 'Session 6 · Practice', 'Sesyon 6 · Pagsasanay'))),
      bottomNavigationBar: const SessionPageNavigationBar(
        sessionId: 6,
        currentPage: SessionPage.practice,
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF063F9B),
        ),
        child: Column(children: [
          const SizedBox(height: 10),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < _s6Problems.length + 1; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: i == _current ? 26 : 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: i == _current
                            ? Colors.white
                            : i < _s6Problems.length
                                ? (_picked.containsKey(i)
                                    ? Colors.white.withValues(alpha: .6)
                                    : Colors.white.withValues(alpha: .3))
                                : (_blanksCounted
                                    ? Colors.white.withValues(alpha: .6)
                                    : Colors.white.withValues(alpha: .3)),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: complete
                ? ListView(padding: const EdgeInsets.all(10), children: [
                    _scoreBanner(context, score),
                    const SizedBox(height: 9),
                    BigButton(
                      l10n(context, 'NEXT: CHALLENGE', 'SUSUNOD: HAMON'),
                      color: C.orange,
                      onTap: () => go(
                          context,
                          const IndividualChallengeScreen(
                              sessionId: 6, stageTitle: 'Challenge')),
                    ),
                  ])
                : _PracticeStage(children: [
                    _current < _s6Problems.length
                        ? _problemCard(context, _current, tagalog, dark)
                        : _fillInTheBlanks(context, tagalog, dark),
                    if (_picked.containsKey(_current) &&
                        _current < _s6Problems.length) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: _next,
                          icon: const Icon(Icons.arrow_forward_rounded,
                              color: Colors.white),
                          label: Text(
                            _current == _s6Problems.length - 1
                                ? l10n(
                                    context, 'NEXT: BLANKS', 'SUSUNOD: PATLANG')
                                : l10n(context, 'NEXT: ${_current + 2}',
                                    'SUSUNOD: ${_current + 2}'),
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: C.green,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ]),
          ),
        ]),
      ),
    );
  }

  void _next() => setState(() => _current++);

  Widget _problemCard(
      BuildContext context, int index, bool tagalog, bool dark) {
    final p = _s6Problems[index];
    final picked = _picked[index];
    final answered = picked != null;
    final correct = answered && picked == p.correct;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: dark ? Colors.white24 : const Color(0xFFB6EBFF), width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.accent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('${index + 1}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 10),
          Text(l10n(context, 'PROBLEM', 'PROBLEMA'),
              style: const TextStyle(
                  color: C.blue,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .5)),
        ]),
        const SizedBox(height: 12),
        Container(
          height: 200,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFF3F8FF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: CustomPaint(
            size: const Size(240, 170),
            painter: _S6GraphPainter(
                vStart: p.vStart, vEnd: p.vEnd, lineColor: p.lineColor),
          ),
        ),
        const SizedBox(height: 12),
        Text(tagalog ? p.questionTl : p.questionEn,
            style: TextStyle(
                color: dark ? Colors.white : C.navy,
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                height: 1.25)),
        const SizedBox(height: 12),
        for (var o = 0; o < p.options.length; o++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _optionChip(context, index, o, tagalog, dark),
          ),
        if (answered) ...[
          const SizedBox(height: 2),
          Row(children: [
            Icon(correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: correct ? C.green : C.red, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                correct
                    ? l10n(context, 'Correct! Great graph reading.',
                        'Tama! Magaling na pagbasa ng graph.')
                    : l10n(
                        context,
                        'Not quite — look closely at the line on the graph.',
                        'Hindi pa tama — tingnang mabuti ang linya sa graph.'),
                style: TextStyle(
                    color: correct
                        ? (dark ? const Color(0xFF7FDCA0) : C.green)
                        : (dark ? const Color(0xFFFF8A80) : C.red),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    height: 1.25),
              ),
            ),
          ]),
        ],
      ]),
    );
  }

  Widget _optionChip(
      BuildContext context, int index, int option, bool tagalog, bool dark) {
    final p = _s6Problems[index];
    final picked = _picked[index];
    final chosen = picked == option;
    final isCorrectOne = option == p.correct;
    final revealed = picked != null;

    Color bg = Colors.transparent;
    Color border = dark ? Colors.white24 : const Color(0xFFB9C6DE);
    Color textColor = dark ? Colors.white : C.navy;
    Color letterBg = p.accent;
    Color letterText = Colors.white;
    if (chosen && isCorrectOne) {
      bg = const Color(0xFF2F9E5B);
      border = const Color(0xFF2F9E5B);
      textColor = Colors.white;
      letterBg = Colors.white;
      letterText = const Color(0xFF2F9E5B);
    } else if (chosen && !isCorrectOne) {
      bg = const Color(0xFFE5483F);
      border = const Color(0xFFE5483F);
      textColor = Colors.white;
      letterBg = Colors.white;
      letterText = const Color(0xFFE5483F);
    } else if (revealed && isCorrectOne) {
      bg = dark ? C.green.withValues(alpha: .22) : const Color(0xFFE4F5EC);
      border = C.green;
      letterBg = C.green;
    } else if (revealed) {
      border = dark ? Colors.white12 : const Color(0xFFE3E9F2);
      textColor = dark ? Colors.white38 : C.navy.withValues(alpha: .45);
    }

    return GestureDetector(
      onTap: chosen && isCorrectOne ? null : () => _pick(index, option),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: 1.6),
        ),
        child: Row(children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: letterBg, shape: BoxShape.circle),
            child: Text(String.fromCharCode(65 + option),
                style: TextStyle(
                    color: letterText,
                    fontSize: 13,
                    fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(tagalog ? p.options[option].tl : p.options[option].en,
                style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
    );
  }

  Widget _scoreBanner(BuildContext context, int score) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF2F9E5B),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          score == _s6Problems.length
              ? l10n(
                  context, 'Perfect! 6/6 correct!', 'Perpekto! 6/6 ang tama!')
              : l10n(context, 'You answered 6/6 — $score correct.',
                  'Sumagot kang 6/6 — $score ang tama.'),
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w900),
        ),
      );

  Widget _fillInTheBlanks(BuildContext context, bool tagalog, bool dark) {
    final allBlanksOk = _blanksChecked &&
        _blankCorrect.asMap().entries.every((e) => _blanks[e.key] == e.value);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: dark ? Colors.white24 : const Color(0xFFF06AA7), width: 2),
      ),
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFF06AA7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text('💡', style: TextStyle(fontSize: 15)),
            ),
            const SizedBox(width: 10),
            Text(l10n(context, 'FILL IN THE BLANKS', 'PUNUIN ANG PATLANG'),
                style: const TextStyle(
                    color: C.blue,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .5)),
          ]),
          const SizedBox(height: 12),
          for (var i = 0; i < 3; i++) ...[
            Row(children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: C.green,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('${i + 1}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(
                        color: dark ? Colors.white : C.navy,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800),
                    children: [
                      TextSpan(
                          text:
                              '${tagalog ? _blankPromptsTl[i] : _blankPromptsEn[i]}  '),
                      TextSpan(
                          text: tagalog ? '[ patlang ]' : '[ blank ]',
                          style: const TextStyle(
                              color: C.teal, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            _blankChip(context, i, tagalog, dark),
            const SizedBox(height: 12),
          ],
          BigButton(
            l10n(context, 'CHECK ANSWERS', 'SURIIN ANG SAGOT'),
            icon: Icons.check_rounded,
            color: C.orange,
            onTap: _checkBlanks,
          ),
          if (_blanksChecked) ...[
            const SizedBox(height: 10),
            Row(children: [
              Icon(
                  allBlanksOk
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  color: allBlanksOk ? C.green : C.red,
                  size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  allBlanksOk
                      ? l10n(
                          context,
                          'All correct! You know your acceleration graphs!',
                          'Tama lahat! Alam mo na ang mga graph ng akselerasyon!')
                      : l10n(
                          context,
                          'Some blanks are wrong — tap them to change, then check again.',
                          'May mali na patlang — pindutin ito upang palitan, saka suriing muli.'),
                  style: TextStyle(
                      color: allBlanksOk
                          ? (dark ? const Color(0xFF7FDCA0) : C.green)
                          : (dark ? const Color(0xFFFF8A80) : C.red),
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      height: 1.25),
                ),
              ),
            ]),
          ],
        ]),
      ),
    );
  }

  Widget _blankChip(BuildContext context, int i, bool tagalog, bool dark) {
    final value = _blanks[i];
    final word = value == null
        ? '[ tap me ]'
        : (tagalog ? _blankWordsTl[value] : _blankWordsEn[value]);
    final checked = _blanksChecked;
    final isRight = value != null && value == _blankCorrect[i];

    Color bg;
    const border = Color(0xFFF06AA7);
    Color textColor;
    if (checked && value != null) {
      bg = isRight ? const Color(0xFF2F9E5B) : const Color(0xFFE5483F);
      textColor = Colors.white;
    } else {
      bg = dark ? Colors.white.withValues(alpha: .08) : Colors.white;
      textColor = value == null
          ? (dark ? Colors.white54 : const Color(0xFF9B2E63))
          : (dark ? Colors.white : C.navy);
    }

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: checked && isRight ? null : () => _cycleBlank(i),
      child: Container(
        width: double.infinity,
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: 1.6),
        ),
        child: Text(word,
            style: TextStyle(
                color: textColor, fontSize: 14, fontWeight: FontWeight.w800)),
      ),
    );
  }
}

/// Blueprint-style backdrop for the Session 3 force-diagram tray.
class _ForceTrayPainter extends CustomPainter {
  const _ForceTrayPainter({required this.dark});
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: dark ? .07 : .55)
      ..strokeWidth = 1;
    const step = 16.0;
    for (var x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final floorY = size.height - 9;
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(size.width / 2, floorY + 2),
          width: size.width * .5,
          height: 7),
      Paint()..color = const Color(0xFF2F6F9E).withValues(alpha: .10),
    );
    canvas.drawLine(
      Offset(8, floorY),
      Offset(size.width - 8, floorY),
      Paint()
        ..color = const Color(0xFF5FA8D8).withValues(alpha: dark ? .30 : .38)
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant _ForceTrayPainter oldDelegate) =>
      oldDelegate.dark != dark;
}

/// Wooden crate face with cross bracing for the Session 3 diagram.
class _CrateFacePainter extends CustomPainter {
  const _CrateFacePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final brace = Paint()
      ..color = const Color(0xFFFFD79B).withValues(alpha: .85)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final r = Rect.fromLTWH(4, 4, size.width - 8, size.height - 8);
    canvas.drawLine(r.topLeft, r.bottomRight, brace);
    canvas.drawLine(r.topRight, r.bottomLeft, brace);
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(3)),
      Paint()
        ..color = const Color(0xFF7A4520).withValues(alpha: .6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
