import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/online_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'result_screen.dart';

/// Plays a session's teacher-made challenges one at a time, poster style,
/// and records the score online (kind: teacher_challenge) plus locally so
/// the session still unlocks the normal way.
class TeacherChallengePlayScreen extends StatefulWidget {
  final int sessionId;
  final String stageTitle;
  const TeacherChallengePlayScreen(
      {super.key, required this.sessionId, this.stageTitle = 'Quiz'});

  @override
  State<TeacherChallengePlayScreen> createState() =>
      _TeacherChallengePlayScreenState();
}

class _TeacherChallengePlayScreenState
    extends State<TeacherChallengePlayScreen> {
  List<TeacherChallenge>? _challenges;
  int _current = 0;
  int? _selection;
  bool _revealed = false;
  int _score = 0;
  // Team play: mode that has been set up (null = not yet for the current one),
  // plus the partner / group names typed by the student.
  String? _teamSetUpMode;
  final _ally1 = TextEditingController();
  final _ally2 = TextEditingController();

  String get _mode {
    final raw = _q.mode.toLowerCase();
    if (raw == 'duo') return 'duo';
    if (raw == 'group') return 'group';
    return 'solo';
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _ally1.dispose();
    _ally2.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final s = OnlineService.I.student;
    List<TeacherChallenge> list = const [];
    if (s != null && s.classCode.isNotEmpty) {
      list = await OnlineService.I
          .challengesForCode(s.classCode, widget.sessionId);
    }
    if (!mounted) return;
    setState(() => _challenges = list);
  }

  TeacherChallenge get _q => _challenges![_current];

  Future<void> _pick(int index) async {
    if (_revealed) return;
    AppScope.of(context).click();
    setState(() {
      _selection = index;
      _revealed = true;
    });
    if (index == _q.answer) {
      _score++;
    }
    await OnlineService.I.reportScore(
      sessionId: widget.sessionId,
      kind: 'teacher_challenge',
      label: _q.title,
      score: index == _q.answer ? 1 : 0,
      maxScore: 1,
    );
  }

  void _next() {
    if (_current < _challenges!.length - 1) {
      setState(() {
        _current++;
        _selection = null;
        _revealed = false;
      });
    } else {
      final state = AppScope.of(context);
      state.recordChallenge(_score, total: _challenges!.length);
      state.completeLesson(widget.sessionId);
      goReplace(
          context,
          ResultScreen(
            score: _score,
            total: _challenges!.length,
            wrong: [widget.sessionId],
            sessionId: widget.sessionId,
            stageTitle: widget.stageTitle,
            firstQuestion: _challenges!.first.prompt,
          ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          actions: const [SessionHomeButton()],
          title: Text(l10n(context, 'Teacher Challenge', 'Hamon ng Guro'))),
      body: _challenges == null
          ? const Center(child: CircularProgressIndicator())
          : _challenges!.isEmpty
              ? _emptyBody()
              : _mode != 'solo' && _teamSetUpMode != _mode
                  ? _teamSetupBody()
                  : _q.isLink
                      ? _linkBody()
                      : _playBody(),
    );
  }

  // ---------------- link challenge (opens another site) ----------------

  Future<void> _openLink() async {
    AppScope.of(context).click();
    final url = Uri.tryParse(_q.prompt.trim());
    if (url != null && (url.scheme == 'http' || url.scheme == 'https')) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  /// Called when the student is finished with the linked website: counts the
  /// challenge as done (so the session still unlocks) and moves on.
  Future<void> _doneLink() async {
    AppScope.of(context).click();
    await OnlineService.I.reportScore(
      sessionId: widget.sessionId,
      kind: 'teacher_challenge',
      label: _q.title,
      score: 1,
      maxScore: 1,
    );
    if (!mounted) return;
    if (_current < _challenges!.length - 1) {
      setState(() {
        _current++;
        _selection = null;
        _revealed = false;
      });
      return;
    }
    final state = AppScope.of(context);
    state.recordChallenge(1, total: 1);
    state.completeLesson(widget.sessionId);
    goReplace(
        context,
        ResultScreen(
          score: 1,
          total: 1,
          wrong: const [],
          sessionId: widget.sessionId,
          stageTitle: widget.stageTitle,
          firstQuestion: _q.title,
        ));
  }

  Widget _linkBody() {
    final q = _q;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: C.blue,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(children: [
            const Icon(Icons.link_rounded, color: Colors.white, size: 30),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        l10n(context, 'WEBSITE FROM YOUR TEACHER',
                            'WEBSITE MULA SA INYONG GURO'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w900)),
                    Text(q.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 17)),
                  ]),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        AppCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                l10n(
                    context,
                    'This challenge is a website your teacher picked. Tap the button below to open it in your browser, explore it, then come back and mark it as finished.',
                    'Ang hamong ito ay website na pinili ng inyong guro. Pindutin ang pindutan sa ibaba para buksan ito sa browser, tuklasin ito, pagkatapos bumalik at markahan itong tapos na.'),
                style: TextStyle(
                    color: subText(context), fontSize: 13, height: 1.4)),
            const SizedBox(height: 10),
            Text(q.prompt.trim(),
                style: const TextStyle(
                    color: C.blue,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5)),
            const SizedBox(height: 14),
            BigButton(l10n(context, 'OPEN WEBSITE', 'BUKSAN ANG WEBSITE'),
                color: C.blue,
                icon: Icons.open_in_new_rounded,
                onTap: _openLink),
            const SizedBox(height: 8),
            BigButton(
                l10n(context, 'DONE — MARK AS FINISHED',
                    'TAPUSIN — MARKAHANG KOMPLETO'),
                color: C.green,
                icon: Icons.check_rounded,
                onTap: _doneLink),
          ]),
        ),
      ],
    );
  }

  // ---------------- team setup (duo / group) ----------------

  String _modeLabel(String m) => switch (m) {
        'duo' => l10n(context, 'DUO MODE', 'MODA DUO'),
        'group' => l10n(context, 'GROUP MODE', 'MODA PANGKAT'),
        _ => l10n(context, 'SOLO MODE', 'MODA SOLO'),
      };

  Widget _teamSetupBody() {
    final duo = _mode == 'duo';
    return Center(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            color: C.orange.withValues(alpha: .12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(duo ? Icons.people_alt_rounded : Icons.groups_rounded,
                      color: C.orange, size: 30),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(_modeLabel(_mode),
                        style: const TextStyle(
                            color: C.orange,
                            fontWeight: FontWeight.w900,
                            fontSize: 17)),
                  ),
                ]),
                const SizedBox(height: 8),
                Text(
                    duo
                        ? l10n(
                            context,
                            'You and a partner will answer this challenge together. Type the name of your partner.',
                            "Ikaw at ang kapareha mo ang sasagot sa hamong ito nang magkasama. Isulat ang pangalan ng kapareha mo.")
                        : l10n(
                            context,
                            'Your whole group will answer this challenge together. Type your group name and members.',
                            'Ang buong pangkat ninyo ang sasagot sa hamong ito nang magkasama. Isulat ang pangalan ng pangkat at mga miyembro.'),
                    style: TextStyle(
                        color: subText(context), fontSize: 13, height: 1.4)),
                const SizedBox(height: 12),
                TextField(
                  controller: _ally1,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    isDense: true,
                    labelText: duo
                        ? l10n(
                            context, "Partner's name", 'Pangalan ng kapareha')
                        : l10n(context, 'Group name', 'Pangalan ng pangkat'),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                if (!duo) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: _ally2,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      isDense: true,
                      labelText: l10n(context, 'Members (e.g. Ana, Ben, Carlo)',
                          'Miyembro (hal. Ana, Ben, Carlo)'),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                BigButton(
                  l10n(context, 'START TOGETHER!', 'MAGSAMA NANG MAGSAGOT!'),
                  color: C.orange,
                  icon: Icons.play_arrow_rounded,
                  onTap: () => setState(() => _teamSetUpMode = _mode),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyBody() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.quiz_outlined, color: subText(context), size: 44),
            const SizedBox(height: 10),
            Text(
                l10n(
                    context,
                    'Your teacher has not posted a challenge for this session yet.',
                    'Wala pang hamon ang inyong guro para sa sesyong ito.'),
                textAlign: TextAlign.center,
                style: TextStyle(color: subText(context))),
          ]),
        ),
      );

  Widget _playBody() {
    final q = _q;
    final correct = _revealed && _selection == q.answer;
    final isLast = _current == _challenges!.length - 1;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: C.orange,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(children: [
            const Icon(Icons.co_present_rounded, color: Colors.white, size: 30),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        l10n(context, 'CHALLENGE FROM YOUR TEACHER',
                            'HAMON MULA SA INYONG GURO'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 14)),
                    const SizedBox(height: 3),
                    Text(q.title,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 12)),
                  ]),
            ),
          ]),
        ),
        const SizedBox(height: 8),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          color: C.orange.withValues(alpha: .12),
          child: Row(children: [
            const Icon(Icons.quiz_rounded, color: C.orange),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                  l10n(
                      context,
                      'QUESTION ${_current + 1} OF ${_challenges!.length}',
                      'TANONG ${_current + 1} SA ${_challenges!.length}'),
                  style: const TextStyle(
                      color: C.orange, fontWeight: FontWeight.w900)),
            ),
            Text('$_score / ${_challenges!.length}',
                style: const TextStyle(
                    color: C.green, fontWeight: FontWeight.w900)),
          ]),
        ),
        const SizedBox(height: 8),
        if (_mode != 'solo')
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: C.blue.withValues(alpha: .12),
            child: Row(children: [
              Icon(
                  _mode == 'duo'
                      ? Icons.people_alt_rounded
                      : Icons.groups_rounded,
                  size: 20,
                  color: C.blue),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                    _mode == 'duo'
                        ? l10n(context, 'DUO · with ${_ally1.text}',
                            'DUO · kasama si ${_ally1.text}')
                        : l10n(context, 'GROUP · ${_ally1.text}',
                            'PANGKAT · ${_ally1.text}'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: C.blue, fontWeight: FontWeight.w900)),
              ),
            ]),
          ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: (_current + (_revealed ? 1 : 0)) / _challenges!.length,
            minHeight: 6,
            backgroundColor: isDark(context)
                ? Colors.white24
                : Colors.black.withValues(alpha: .12),
            valueColor: const AlwaysStoppedAnimation<Color>(C.orange),
          ),
        ),
        const SizedBox(height: 10),
        AppCard(
          child: Text(q.prompt,
              style: const TextStyle(fontSize: 15, height: 1.45)),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < q.choices.length; i++) _choice(i, q),
        if (_revealed) ...[
          const SizedBox(height: 10),
          AppCard(
            color: correct
                ? C.green.withValues(alpha: .14)
                : C.red.withValues(alpha: .14),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  correct
                      ? l10n(context, 'Correct!', 'Tama!')
                      : l10n(
                          context,
                          'The right answer is ${_q.choices[_q.answer]}.',
                          'Ang tamang sagot ay ${_q.choices[_q.answer]}.'),
                  style: TextStyle(
                      color: correct ? C.green : C.red,
                      fontWeight: FontWeight.w900)),
              if (q.explanation.replaceAll(' ', '').isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(q.explanation,
                    style: TextStyle(color: subText(context), fontSize: 12)),
              ],
            ]),
          ),
        ],
        const SizedBox(height: 14),
        if (_revealed)
          BigButton(
            isLast
                ? l10n(context, 'SEE MY RESULT', 'TIGNAN ANG ISKOR')
                : l10n(context, 'NEXT QUESTION', 'SUSUNOD NA TANONG'),
            color: C.blue,
            icon: isLast
                ? Icons.emoji_events_rounded
                : Icons.arrow_forward_rounded,
            onTap: _next,
          ),
        if (!_revealed && _current > 0)
          TextButton(
              onPressed: () => setState(() {
                    _current--;
                    _selection = null;
                    _revealed = false;
                  }),
              child: Text(l10n(context, 'Back', 'Bumalik'))),
      ],
    );
  }

  Widget _choice(int i, TeacherChallenge q) {
    Color? fill;
    BorderSide edge = BorderSide(color: C.blue.withValues(alpha: .4));
    if (_revealed) {
      if (i == q.answer) {
        fill = C.green.withValues(alpha: .15);
        edge = const BorderSide(color: C.green, width: 2);
      } else if (i == _selection) {
        fill = C.red.withValues(alpha: .15);
        edge = const BorderSide(color: C.red, width: 2);
      }
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _revealed ? null : () => _pick(i),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: fill ?? cardColor(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: edge.color, width: edge.width, style: edge.style),
          ),
          child: Row(children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: q.answer == i ? C.green : C.blue,
              ),
              child: Text('${i + 1}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 10),
            Expanded(
                child: Text(q.choices[i],
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700))),
            if (_revealed && i == q.answer)
              const Icon(Icons.check_circle_rounded, color: C.green),
            if (_revealed && i == _selection && i != q.answer)
              const Icon(Icons.cancel_rounded, color: C.red),
          ]),
        ),
      ),
    );
  }
}
