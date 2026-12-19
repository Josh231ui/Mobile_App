import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/online_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

// ===========================================================================
// WELCOME GATE — choose Teacher or Student (shown once, after Supabase setup)
// ===========================================================================

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            const Icon(Icons.school_rounded, color: C.blue, size: 64),
            const SizedBox(height: 12),
            Text('AccelLab!',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: ink(context),
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic)),
            const SizedBox(height: 6),
            Text(
                l10n(context, 'Learn. Move. Accelerate!',
                    'Matuto. Gumalaw. Umosbok!'),
                textAlign: TextAlign.center,
                style: TextStyle(color: subText(context), fontSize: 13)),
            const SizedBox(height: 36),
            Text(
                l10n(context, 'Who is using this device?',
                    'Sino ang gumagamit ng device na ito?'),
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: ink(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 20),
            BigButton(
              l10n(context, "I'M A STUDENT", 'AKO AY ESTUDYANTE'),
              icon: Icons.person_rounded,
              color: C.blue,
              onTap: () => go(context, const StudentJoinScreen()),
            ),
            const SizedBox(height: 12),
            BigButton(
              l10n(context, "I'M A TEACHER", 'AKO AY GURO'),
              icon: Icons.co_present_rounded,
              color: C.orange,
              onTap: () async {
                final signedIn = await OnlineService.I.teacherSessionOk();
                if (!context.mounted) return;
                go(
                    context,
                    signedIn
                        ? const TeacherDashboardScreen()
                        : const TeacherSignInScreen());
              },
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () async {
                AppScope.of(context).setOfflineMode(true);
                await OnlineService.I.markWelcomeSeen();
                if (context.mounted) {
                  goReplace(context, const Shell());
                }
              },
              child: Text(
                  l10n(context, 'Continue offline (no class)',
                      'Magpatuloy nang offline (walang klase)'),
                  style: const TextStyle(color: C.blue)),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// STUDENT JOIN — class code + name
// ===========================================================================

class StudentJoinScreen extends StatefulWidget {
  const StudentJoinScreen({super.key});

  @override
  State<StudentJoinScreen> createState() => _StudentJoinScreenState();
}

class _StudentJoinScreenState extends State<StudentJoinScreen> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Pre-fill with the remembered login so returning students just tap LOG IN.
    final s = OnlineService.I.student;
    if (s != null) {
      _code.text = s.classCode;
      _name.text = s.name;
    }
  }

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final s = await OnlineService.I.joinClass(_code.text, _name.text);
    if (!mounted) return;
    if (s == null) {
      setState(() {
        _busy = false;
        _error = OnlineService.I.offlineMode
            ? l10n(
                context,
                'Offline mode is on. Switch to Online mode in Settings to join a class.',
                'Naka-off ang Offline mode. Lumipat sa Online mode sa Settings upang sumali sa klase.')
            : OnlineService.I.lastError == null
                ? l10n(
                    context,
                    'Class code not found. Check the code with your teacher.',
                    'Hindi nahanap ang code ng klase. Kumpirmahin sa guro.')
                : l10n(context, 'Could not connect. Try again.',
                    'Hindi nag-connect. Subukan muli.');
      });
      return;
    }
    await OnlineService.I.setStudent(s);
    if (!mounted) return;
    AppScope.of(context).setOfflineMode(false);
    goReplace(context, const Shell());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(
              l10n(context, 'Student login', 'Mag-log in bilang estudyante'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
              l10n(
                  context,
                  'Enter the class code your teacher gave you, then your username.',
                  'Ilagay ang code ng klase mula sa inyong guro, pagkatapos ang inyong username.'),
              style: TextStyle(color: subText(context), fontSize: 13)),
          const SizedBox(height: 20),
          Text(l10n(context, 'CLASS CODE', 'CODE NG KLASE'),
              style: TextStyle(
                  color: ink(context),
                  fontWeight: FontWeight.w900,
                  fontSize: 12)),
          const SizedBox(height: 6),
          AppCard(
            child: TextField(
              controller: _code,
              autofocus: true,
              maxLength: 5,
              textCapitalization: TextCapitalization.characters,
              onChanged: (_) => setState(() {}),
              style: TextStyle(
                  color: ink(context),
                  fontWeight: FontWeight.w900,
                  fontSize: 22),
              decoration: InputDecoration(
                  counterText: '',
                  border: InputBorder.none,
                  hintText: 'AB123',
                  hintStyle: TextStyle(color: subText(context))),
            ),
          ),
          const SizedBox(height: 14),
          Text(l10n(context, 'USERNAME', 'USERNAME'),
              style: TextStyle(
                  color: ink(context),
                  fontWeight: FontWeight.w900,
                  fontSize: 12)),
          const SizedBox(height: 6),
          AppCard(
            child: TextField(
              controller: _name,
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: ink(context), fontSize: 16),
              decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: l10n(context, 'Juan Dela Cruz', 'Juan Dela Cruz'),
                  hintStyle: TextStyle(color: subText(context))),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!,
                style:
                    const TextStyle(color: C.red, fontWeight: FontWeight.w700)),
          ],
          const SizedBox(height: 24),
          BigButton(
            l10n(context, 'LOG IN', 'MAG-LOG IN'),
            icon: Icons.login_rounded,
            color: C.green,
            onTap: (_busy ||
                    _code.text.trim().isEmpty ||
                    _name.text.trim().isEmpty)
                ? null
                : _join,
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// TEACHER SIGN IN / SIGN UP
// ===========================================================================

class TeacherSignInScreen extends StatefulWidget {
  const TeacherSignInScreen({super.key});

  @override
  State<TeacherSignInScreen> createState() => _TeacherSignInScreenState();
}

class _TeacherSignInScreenState extends State<TeacherSignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _busy = false;
  bool _newAccount = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final s = OnlineService.I;
    // Supabase accounts are email-based under the hood; a teacher's username
    // becomes <username>@accellab.app. Typed emails are passed through.
    final rawUser =
        _email.text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '');
    final email = rawUser.contains('@') ? rawUser : '$rawUser@accellab.app';
    final pass = _password.text;
    final ok = _newAccount
        ? await s.signUpTeacher(email, pass, _name.text.trim())
        : await s.signInTeacher(email, pass);
    if (!mounted) return;
    if (!ok) {
      final detail = OnlineService.I.authError;
      setState(() {
        _busy = false;
        _error = l10n(
                context,
                _newAccount
                    ? 'Could not create the account. The email may already be used, or email confirmation is required in Supabase.'
                    : 'Email or password is wrong.',
                _newAccount
                    ? 'Hindi nagawa ang account. Baka gamit na ang email, o kailangan ng email confirmation sa Supabase.'
                    : 'Mali ang email o password.') +
            (detail == null ? '' : '\n$detail');
      });
      return;
    }
    goReplace(context, const TeacherDashboardScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(l10n(context, 'Teacher', 'Guro'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                  value: false,
                  label: Text(l10n(context, 'Sign in', 'Mag-sign in'))),
              ButtonSegment(
                  value: true,
                  label: Text(
                      l10n(context, 'Create account', 'Gumawa ng account'))),
            ],
            selected: {_newAccount},
            onSelectionChanged: (v) => setState(() => _newAccount = v.first),
          ),
          const SizedBox(height: 16),
          if (_newAccount) ...[
            Text(l10n(context, 'YOUR NAME', 'INYONG PANGALAN'),
                style: TextStyle(
                    color: ink(context),
                    fontWeight: FontWeight.w900,
                    fontSize: 12)),
            const SizedBox(height: 6),
            AppCard(
              child: TextField(
                controller: _name,
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: ink(context)),
                decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: l10n(context, 'Teacher name', 'Pangalan ng guro'),
                    hintStyle: TextStyle(color: subText(context))),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(l10n(context, 'USERNAME', 'USERNAME'),
              style: TextStyle(
                  color: ink(context),
                  fontWeight: FontWeight.w900,
                  fontSize: 12)),
          const SizedBox(height: 6),
          AppCard(
            child: TextField(
              controller: _email,
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: ink(context)),
              decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: l10n(context, 'e.g. sirJoshua', 'hal. sirJoshua'),
                  hintStyle: TextStyle(color: subText(context))),
            ),
          ),
          const SizedBox(height: 12),
          Text(l10n(context, 'PASSWORD', 'PASSWORD'),
              style: TextStyle(
                  color: ink(context),
                  fontWeight: FontWeight.w900,
                  fontSize: 12)),
          const SizedBox(height: 6),
          AppCard(
            child: TextField(
              controller: _password,
              obscureText: true,
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: ink(context)),
              decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: '••••••••',
                  hintStyle: TextStyle(color: subText(context))),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!,
                style: const TextStyle(
                    color: C.red, fontWeight: FontWeight.w700, fontSize: 12)),
          ],
          const SizedBox(height: 24),
          BigButton(
            _newAccount
                ? l10n(context, 'CREATE ACCOUNT', 'GAWAAN NG ACCOUNT')
                : l10n(context, 'SIGN IN', 'MAG-SIGN IN'),
            icon: Icons.co_present_rounded,
            color: C.orange,
            onTap:
                (_busy || _email.text.trim().isEmpty || _password.text.isEmpty)
                    ? null
                    : _submit,
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// TEACHER DASHBOARD — classes, student scores, challenges
// ===========================================================================

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  List<Map<String, dynamic>>? _classes;
  Map<String, dynamic>? _selectedClass;
  List<Map<String, dynamic>>? _students;
  List<TeacherChallenge>? _challenges;
  int _tab = 0; // 0 = scores, 1 = challenges

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  Future<void> _loadClasses() async {
    final classes = await OnlineService.I.myClasses();
    if (!mounted) return;
    setState(() {
      _classes = classes;
      if (_selectedClass == null && classes.isNotEmpty) {
        _select(classes.first);
      } else if (classes.isEmpty) {
        _selectedClass = null;
        _students = const [];
        _challenges = const [];
      }
    });
  }

  Future<void> _select(Map<String, dynamic> cls) async {
    setState(() {
      _selectedClass = cls;
      _students = null;
      _challenges = null;
    });
    final classId = cls['id'] as String;
    final students = await OnlineService.I.classWithStudents(classId);
    final challenges = await OnlineService.I.challengeDisplayForClass(classId);
    if (!mounted) return;
    setState(() {
      _students = students;
      _challenges = challenges;
    });
  }

  Future<void> _createClass() async {
    final controller = TextEditingController();
    final cls = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n(context, 'New class', 'Bagong klase')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
              hintText: l10n(context, 'e.g. Grade 9 - Sampaguita',
                  'hal. Grade 9 - Sampaguita')),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n(context, 'Cancel', 'Kanselahin'))),
          FilledButton(
              onPressed: () =>
                  Navigator.pop(context, {'name': controller.text.trim()}),
              child: Text(l10n(context, 'Create', 'Gumawa'))),
        ],
      ),
    );
    if (cls == null || (cls['name'] as String? ?? '').isEmpty) return;
    final created = await OnlineService.I.createClass(cls['name'] as String);
    if (created != null) {
      await _loadClasses();
      if (mounted) _select(created);
      return;
    }
    final le = OnlineService.I.lastError;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'Could not create the class.${le == null ? '' : ' (${le.toString().split('\n').first})'}'),
        backgroundColor: C.red,
      ));
    }
  }

  Future<void> _deleteClass() async {
    final cls = _selectedClass;
    if (cls == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n(context, 'Delete class?', 'Burahin ang klase?')),
        content: Text(l10n(
            context,
            '${cls['name']} and all of its challenges and student records will be permanently removed.',
            'Ang ${cls['name']} at lahat ng hamon at tala ng estudyante nito ay tuluyang buburahin.')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n(context, 'Cancel', 'Kanselahin'))),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: C.red),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n(context, 'Delete', 'Burahin'))),
        ],
      ),
    );
    if (ok != true) return;
    final done = await OnlineService.I.deleteClass(cls['id'] as String);
    if (!mounted) return;
    if (!done) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: C.red,
          content: Text(l10n(context, 'Could not delete the class.',
              'Hindi nabura ang klase.'))));
      return;
    }
    setState(() {
      _selectedClass = null;
      _students = const [];
      _challenges = const [];
    });
    await _loadClasses();
  }

  Future<void> _switchAccount() async {
    await OnlineService.I.signOutTeacher();
    if (!mounted) return;
    goReplace(context, const TeacherSignInScreen());
  }

  @override
  Widget build(BuildContext context) {
    if (!OnlineService.I.teacherSignedIn) {
      return Scaffold(
        appBar: AppBar(
            title:
                Text(l10n(context, 'Teacher dashboard', 'Dashboard ng guro'))),
        body: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.lock_rounded, color: subText(context), size: 40),
            const SizedBox(height: 12),
            BigButton(
              l10n(context, 'Sign in as teacher', 'Mag-sign in bilang guro'),
              color: C.orange,
              icon: Icons.co_present_rounded,
              onTap: () => go(context, const TeacherSignInScreen()),
            ),
          ]),
        ),
      );
    }
    if (_classes == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_classes!.isEmpty) {
      final email = OnlineService.I.teacherEmail ?? '';
      final err = OnlineService.I.lastError;
      return Scaffold(
        appBar: _appBar(context, null),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.class_rounded, color: subText(context), size: 44),
              const SizedBox(height: 10),
              Text(l10n(context, 'No classes yet.', 'Wala pang klase.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: ink(context), fontWeight: FontWeight.w800)),
              if (email.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                    l10n(context, 'Signed in as $email',
                        'Naka-sign in bilang $email'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: subText(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ],
              if (err != null) ...[
                const SizedBox(height: 8),
                Text(err.toString().split('\n').first,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: C.red, fontSize: 11)),
              ],
              const SizedBox(height: 14),
              BigButton(l10n(context, 'CREATE A CLASS', 'GUMAWA NG KLASE'),
                  color: C.green, icon: Icons.add_rounded, onTap: _createClass),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _switchAccount,
                child: Text(
                    l10n(context, 'Sign in with another account',
                        'Mag-sign in sa ibang account'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: C.blue, fontWeight: FontWeight.w800)),
              ),
            ]),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: _appBar(context, _selectedClass),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: C.green,
        foregroundColor: Colors.white,
        heroTag: 'dashAdd',
        onPressed: _tab == 0 ? _createClass : _newChallenge,
        icon: Icon(_tab == 0 ? Icons.add_rounded : Icons.quiz_rounded),
        label: Text(_tab == 0
            ? l10n(context, 'CLASS', 'KLASE')
            : l10n(context, 'CHALLENGE', 'HAMON')),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: SegmentedButton<int>(
            segments: [
              ButtonSegment(
                  value: 0,
                  icon: const Icon(Icons.bar_chart_rounded, size: 18),
                  label: Text(l10n(context, 'Scores', 'Iskor'))),
              ButtonSegment(
                  value: 1,
                  icon: const Icon(Icons.quiz_rounded, size: 18),
                  label: Text(l10n(context, 'Challenges', 'Mga hamon'))),
            ],
            selected: {_tab},
            onSelectionChanged: (v) => setState(() => _tab = v.first),
          ),
        ),
        // Section tabs — one chip per class/section; tap to switch.
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (final cls in _classes!)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: const Icon(Icons.groups_rounded, size: 18),
                    labelStyle: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: _selectedClass != null &&
                                cls['id'] == _selectedClass!['id']
                            ? Colors.white
                            : null),
                    label: Text('${cls['name'] ?? 'Class'}'.trim()),
                    selected: _selectedClass != null &&
                        cls['id'] == _selectedClass!['id'],
                    onSelected: (_) => setState(() {
                      _tab = 0;
                      _select(cls);
                    }),
                  ),
                ),
            ],
          ),
        ),
        // Prominent join code — always visible so it's easy to share.
        if (_selectedClass != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
            child: AppCard(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              color: C.blue.withValues(alpha: .15),
              child: GestureDetector(
                // Tapping the class code jumps to the students (Scores tab)
                // and refreshes the list.
                onTap: () {
                  setState(() => _tab = 0);
                  _select(_selectedClass!);
                },
                child: Row(children: [
                  const Icon(Icons.key_rounded, color: C.blue, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n(context, 'CLASS CODE', 'CODE NG KLASE'),
                              style: TextStyle(
                                  color: ink(context),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 11)),
                          Text('${_selectedClass!['code']}',
                              style: const TextStyle(
                                  color: C.blue,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 3)),
                        ]),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Clipboard.setData(
                          ClipboardData(text: '${_selectedClass!['code']}'));
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(l10n(context, 'Class code copied.',
                              'Nakopya ang code ng klase.'))));
                    },
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: Text(l10n(context, 'COPY', 'KOPYAHIN')),
                  ),
                  IconButton(
                    tooltip: l10n(context, 'Delete class', 'Burahin ang klase'),
                    icon: const Icon(Icons.delete_outline_rounded,
                        size: 20, color: C.red),
                    onPressed: _deleteClass,
                  ),
                ]),
              ),
            ),
          ),
        Expanded(
          child: _tab == 0 ? _scoreList() : _challengeList(),
        ),
      ]),
    );
  }

  PreferredSizeWidget _appBar(
      BuildContext context, Map<String, dynamic>? selected) {
    return AppBar(
      title: Text(
          '${l10n(context, 'Teacher dashboard', 'Dashboard ng guro')}${selected == null ? '' : ' · ${selected['name']}'}',
          overflow: TextOverflow.ellipsis),
      actions: [
        IconButton(
          tooltip: l10n(context, 'Refresh', 'I-refresh'),
          icon: const Icon(Icons.refresh_rounded, size: 22),
          onPressed: () async {
            final state = this;
            if (state._selectedClass != null) {
              await state._select(state._selectedClass!);
            } else {
              await state._loadClasses();
            }
          },
        ),
        IconButton(
          tooltip: l10n(context, 'Sign out', 'Mag-sign out'),
          icon: const Icon(Icons.logout_rounded, size: 22),
          onPressed: () async {
            final state = this;
            await OnlineService.I.signOutTeacher();
            if (!state.mounted) return;
            // Back to the lock screen (role picker) to choose who's next.
            goReplace(state.context, const WelcomeScreen());
          },
        ),
      ],
    );
  }

  // ---- scores tab ----

  Widget _scoreList() {
    if (_students == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_students!.isEmpty) {
      return Center(
          child: Text(
              l10n(
                  context,
                  'No students joined yet. Share the class code with them.',
                  'Wala pang nag join. Ibahagi ang code ng klase sa mga estudyante.'),
              textAlign: TextAlign.center,
              style: TextStyle(color: subText(context))));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
      children: [
        for (final st in _students!) _StudentCard(student: st),
      ],
    );
  }

  // ---- challenges tab ----

  Widget _challengeList() {
    if (_challenges == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_challenges!.isEmpty) {
      return Center(
          child: Padding(
        padding: const EdgeInsets.all(28),
        child: Text(
            l10n(
                context,
                'No teacher challenges yet. Create one and it will replace the built-in quiz for that session.',
                'Wala pang hamon. Gumawa at papalitan nito ang nakahandaing hamon sa sesyon na iyon.'),
            textAlign: TextAlign.center,
            style: TextStyle(color: subText(context))),
      ));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
      children: [
        for (final ch in _challenges!)
          _ChallengeCard(
            challenge: ch,
            onDeleted: () => _select(_selectedClass!),
            onEdit: () => _editChallenge(ch),
          ),
      ],
    );
  }

  Future<void> _newChallenge() async {
    if (_selectedClass == null) return;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) =>
          _ChallengeEditorDialog(classId: _selectedClass!['id'] as String),
    );
    if (saved == true) {
      _select(_selectedClass!);
    }
  }

  /// UPDATE: opens the same editor pre-filled with the saved challenge.
  Future<void> _editChallenge(TeacherChallenge ch) async {
    if (_selectedClass == null) return;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => _ChallengeEditorDialog(
        classId: _selectedClass!['id'] as String,
        existing: ch,
      ),
    );
    if (saved == true) {
      _select(_selectedClass!);
    }
  }
}

// ===========================================================================
// Student score card (expandable)
// ===========================================================================

class _StudentCard extends StatelessWidget {
  final Map<String, dynamic> student;
  const _StudentCard({required this.student});

  @override
  Widget build(BuildContext context) {
    final scores = (student['scores'] as List<dynamic>? ?? const [])
        .map((j) => OnlineScore.fromJson(Map<String, dynamic>.from(j as Map)))
        .toList();
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(student['name'] as String? ?? '',
              style: const TextStyle(fontWeight: FontWeight.w900)),
          subtitle: Text(
              l10n(context, '${scores.length} scores recorded',
                  '${scores.length} nakarehistrong iskor'),
              style: TextStyle(color: subText(context), fontSize: 11)),
          children: [
            if (scores.isEmpty)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(l10n(context, 'No scores yet.', 'Wala pang iskor.'),
                    style: TextStyle(color: subText(context), fontSize: 12)),
              )
            else
              for (final sc in scores)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: Row(children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: C.blue.withValues(alpha: .15),
                          borderRadius: BorderRadius.circular(8)),
                      child: Text('${sc.sessionId}',
                          style: const TextStyle(
                              color: C.blue,
                              fontWeight: FontWeight.w900,
                              fontSize: 13)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                          '${sc.kind == 'teacher_challenge' ? l10n(context, 'Custom', 'Kustom') : l10n(context, 'Session', 'Sesyon')}${sc.kind == 'teacher_challenge' ? '' : ' ${sc.sessionId}'} · ${sc.label}',
                          style: const TextStyle(fontSize: 12)),
                    ),
                    Text('${sc.score}/${sc.maxScore}',
                        style: const TextStyle(
                            color: C.green, fontWeight: FontWeight.w900)),
                  ]),
                ),
          ],
        ),
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  final TeacherChallenge challenge;
  final VoidCallback onDeleted;
  final VoidCallback onEdit;
  const _ChallengeCard(
      {required this.challenge, required this.onDeleted, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Tap anywhere on the card to read the full challenge.
      onTap: () => _showDetails(context),
      child: AppCard(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: C.orange, borderRadius: BorderRadius.circular(20)),
              child: Text('SESSION ${challenge.sessionId}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900)),
            ),
            const Spacer(),
            InkWell(
              onTap: onEdit,
              child: const Icon(Icons.edit_rounded, color: C.blue, size: 20),
            ),
            const SizedBox(width: 12),
            InkWell(
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(l10n(
                        context, 'Delete challenge?', 'Burahin ang hamon?')),
                    content: Text(challenge.title),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(l10n(context, 'Cancel', 'Kanselahin'))),
                      FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: C.red),
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(l10n(context, 'Delete', 'Burahin'))),
                    ],
                  ),
                );
                if (ok == true && context.mounted) {
                  await OnlineService.I.deleteChallenge(challenge.id);
                  onDeleted();
                }
              },
              child: const Icon(Icons.delete_outline_rounded,
                  color: C.red, size: 20),
            ),
          ]),
          const SizedBox(height: 8),
          Text(challenge.title,
              style:
                  const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
          if (challenge.isLink) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: C.blue.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.link_rounded, size: 12, color: C.blue),
                SizedBox(width: 3),
                Text('WEBSITE LINK',
                    style: TextStyle(
                        color: C.blue,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900)),
              ]),
            ),
          ],
          if (challenge.mode == 'duo' || challenge.mode == 'group') ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: C.blue.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(
                    challenge.mode == 'duo'
                        ? Icons.people_alt_rounded
                        : Icons.groups_rounded,
                    size: 12,
                    color: C.blue),
                const SizedBox(width: 3),
                Text(
                    l10n(context, challenge.mode == 'duo' ? 'DUO' : 'GROUP',
                        challenge.mode == 'duo' ? 'DUO' : 'PANGKAT'),
                    style: const TextStyle(
                        color: C.blue,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900)),
              ]),
            ),
          ],
          const SizedBox(height: 4),
          Text(challenge.prompt,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: subText(context), fontSize: 12)),
        ]),
      ),
    );
  }

  /// READ view: the full challenge (prompt, choices with the correct one
  /// marked, explanation and mode) without opening the editor.
  void _showDetails(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(challenge.title),
        content: SingleChildScrollView(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(spacing: 6, runSpacing: 4, children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                        color: C.orange,
                        borderRadius: BorderRadius.circular(20)),
                    child: Text('SESSION ${challenge.sessionId}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w900)),
                  ),
                  if (challenge.isLink)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                          color: C.blue.withValues(alpha: .14),
                          borderRadius: BorderRadius.circular(20)),
                      child:
                          const Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.link_rounded, size: 11, color: C.blue),
                        SizedBox(width: 3),
                        Text('LINK',
                            style: TextStyle(
                                color: C.blue,
                                fontSize: 10,
                                fontWeight: FontWeight.w900)),
                      ]),
                    ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                        color: challenge.mode == 'solo'
                            ? C.blue.withValues(alpha: .14)
                            : C.green.withValues(alpha: .14),
                        borderRadius: BorderRadius.circular(20)),
                    child: Text(
                        challenge.mode == 'solo'
                            ? 'SOLO'
                            : challenge.mode == 'duo'
                                ? 'DUO'
                                : 'GROUP',
                        style: TextStyle(
                            color: challenge.mode == 'solo' ? C.blue : C.green,
                            fontSize: 10,
                            fontWeight: FontWeight.w900)),
                  ),
                ]),
                const SizedBox(height: 10),
                Text(challenge.prompt),
                if (challenge.isLink) ...[
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: C.blue),
                    onPressed: () async {
                      final url = Uri.tryParse(challenge.prompt.trim());
                      if (url != null &&
                          (url.scheme == 'http' || url.scheme == 'https')) {
                        await launchUrl(url,
                            mode: LaunchMode.externalApplication);
                      }
                    },
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: Text(l10n(context, 'OPEN LINK', 'BUKSAN ANG LINK')),
                  ),
                ],
                if (!challenge.isLink) ...[
                  const SizedBox(height: 12),
                  Text(l10n(context, 'CHOICES', 'PAGPIPILYAN'),
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: subText(context))),
                  const SizedBox(height: 6),
                  for (var i = 0; i < challenge.choices.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: i == challenge.answer
                              ? C.green
                              : subText(context),
                          child: Text('${i + 1}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900)),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(challenge.choices[i])),
                        if (i == challenge.answer) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.check_circle_rounded,
                              color: C.green, size: 18),
                        ],
                      ]),
                    ),
                ],
                if (challenge.explanation.trim().isNotEmpty &&
                    !challenge.isLink) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .05),
                        borderRadius: BorderRadius.circular(10)),
                    child: Text(challenge.explanation,
                        style:
                            TextStyle(color: subText(context), fontSize: 12.5)),
                  ),
                ],
              ]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n(context, 'Close', 'Isara')),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// Challenge editor dialog
// ===========================================================================

class _ChallengeEditorDialog extends StatefulWidget {
  final String classId;
  final TeacherChallenge? existing; // null = create, non-null = edit
  const _ChallengeEditorDialog({required this.classId, this.existing});

  @override
  State<_ChallengeEditorDialog> createState() => _ChallengeEditorDialogState();
}

class _ChallengeEditorDialogState extends State<_ChallengeEditorDialog> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _prompt = TextEditingController();
  final _choices = List.generate(4, (_) => TextEditingController());
  final _explanation = TextEditingController();
  final _link = TextEditingController();
  String _mode = 'solo';
  String _kind = 'quiz'; // 'quiz' = manual questions, 'link' = website link
  int _session = 1;
  int _answer = 0;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _title.text = e.title;
      _prompt.text = e.prompt;
      for (var i = 0; i < _choices.length && i < e.choices.length; i++) {
        _choices[i].text = e.choices[i];
      }
      _explanation.text = e.explanation;
      _mode = e.mode;
      _session = e.sessionId;
      _answer = e.answer < 0 || e.answer > 3 ? 0 : e.answer;
      if (e.isLink) {
        _kind = 'link';
        _link.text = e.prompt;
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _prompt.dispose();
    for (final c in _choices) {
      c.dispose();
    }
    _explanation.dispose();
    _link.dispose();
    super.dispose();
  }

  Widget _modeChip(String mode, String en, String tl, IconData icon,
      String enDesc, String tlDesc) {
    final selected = _mode == mode;
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => setState(() => _mode = mode),
      label: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 14, color: selected ? C.green : subText(context)),
          const SizedBox(width: 4),
          Text(l10n(context, en, tl),
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: selected ? C.green : null)),
        ]),
        Text(l10n(context, enDesc, tlDesc),
            style: TextStyle(color: subText(context), fontSize: 9.5)),
      ]),
    );
  }

  InputDecoration _dec(BuildContext context, String hint) => InputDecoration(
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        // White field on both light & dark mode, so text must stay dark.
        hintStyle: const TextStyle(color: Colors.black45),
      );

  Widget _field(String label, TextEditingController c, String hint,
      {bool multiline = false, String? Function(String?)? validator}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: subText(context))),
      const SizedBox(height: 4),
      TextFormField(
        controller: c,
        style: const TextStyle(color: C.navy),
        maxLines: multiline ? 3 : 1,
        keyboardType: TextInputType.url,
        decoration: _dec(context, hint),
        validator: validator,
      ),
      const SizedBox(height: 10),
    ]);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    // Link challenges store the URL in the prompt column (no extra column
    // needed); quiz challenges store the question text there.
    var prompt = _prompt.text.trim();
    var choices = _choices.map((c) => c.text.trim()).toList();
    var answer = _answer;
    var explanation = _explanation.text.trim();
    if (_kind == 'link') {
      var url = _link.text.trim();
      if (url.isNotEmpty &&
          !url.toLowerCase().startsWith('http://') &&
          !url.toLowerCase().startsWith('https://')) {
        url = 'https://$url';
      }
      prompt = url;
      choices = const ['OPEN'];
      answer = 0;
      explanation = '';
    }
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final modeLost = !OnlineService.I.lastModeSaveSupported && _mode != 'solo';
    final existing = widget.existing;
    final ok = existing == null
        ? await OnlineService.I.addChallenge(
            classId: widget.classId,
            sessionId: _session,
            title: _title.text.trim(),
            prompt: prompt,
            choices: choices,
            answer: answer,
            explanation: explanation,
            mode: _mode,
          )
        : await OnlineService.I.updateChallenge(
            existing.id,
            sessionId: _session,
            title: _title.text.trim(),
            prompt: prompt,
            choices: choices,
            answer: answer,
            explanation: explanation,
            mode: _mode,
          );
    if (ok && modeLost) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(
          duration: const Duration(seconds: 8),
          backgroundColor: C.red,
          content: Text(
            l10n(
                context,
                'Saved as SOLO — the server is missing the "mode" column. Run this in the Supabase SQL editor, then set DUO again: ALTER TABLE challenges ADD COLUMN IF NOT EXISTS mode text NOT NULL DEFAULT \'solo\';',
                'Na-save bilang SOLO — kulang ang "mode" column sa server. Takbuhin ito sa Supabase SQL editor, pagkatapos piliing muli ang DUO: ALTER TABLE challenges ADD COLUMN IF NOT EXISTS mode text NOT NULL DEFAULT \'solo\';'),
          )));
    }
    nav.pop(ok);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.existing == null
              ? l10n(context, 'New challenge', 'Bagong hamon')
              : l10n(context, 'Edit challenge', 'I-edit ang hamon')),
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.pop(context, false),
          ),
        ),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              Text(l10n(context, 'TYPE', 'URI'),
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: subText(context))),
              const SizedBox(height: 4),
              Wrap(spacing: 6, runSpacing: 6, children: [
                ChoiceChip(
                  selected: _kind == 'quiz',
                  onSelected: (_) => setState(() => _kind = 'quiz'),
                  label: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.edit_note_rounded,
                        size: 16,
                        color: _kind == 'quiz' ? C.green : subText(context)),
                    const SizedBox(width: 4),
                    Text(l10n(context, 'BUILD A QUIZ', 'GAWAANG QUIZ'),
                        style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: _kind == 'quiz' ? C.green : null)),
                  ]),
                ),
                ChoiceChip(
                  selected: _kind == 'link',
                  onSelected: (_) => setState(() => _kind = 'link'),
                  label: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.link_rounded,
                        size: 16,
                        color: _kind == 'link' ? C.green : subText(context)),
                    const SizedBox(width: 4),
                    Text(l10n(context, 'WEBSITE LINK', 'LINK NG WEBSITE'),
                        style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: _kind == 'link' ? C.green : null)),
                  ]),
                ),
              ]),
              Text(
                  _kind == 'quiz'
                      ? l10n(
                          context,
                          'Write your own question, 4 choices and 1 correct answer.',
                          'Sumulat ng tanong, 4 pagpipilian at 1 tamang sagot.')
                      : l10n(
                          context,
                          'Paste a website address — students tap a button to open it.',
                          'I-paste ang address ng website — magtatap ang estudyante para buksan ito.'),
                  style: TextStyle(color: subText(context), fontSize: 10.5)),
              const SizedBox(height: 10),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (var s = 1; s <= 8; s++)
                  ChoiceChip(
                    label: Text(l10n(context, 'S$s', 'S$s')),
                    selected: _session == s,
                    onSelected: (_) => setState(() => _session = s),
                  ),
              ]),
              const SizedBox(height: 12),
              Text(l10n(context, 'MODE', 'MODA'),
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: subText(context))),
              const SizedBox(height: 4),
              Wrap(spacing: 6, runSpacing: 6, children: [
                _modeChip('solo', 'SOLO', 'SOLO', Icons.person_rounded,
                    'Answer alone', 'Mag-isa sasagot'),
                _modeChip('duo', 'DUO', 'DUO', Icons.people_alt_rounded,
                    'With a partner', 'May kapareha'),
                _modeChip('group', 'GROUP', 'PANGKAT', Icons.groups_rounded,
                    'Whole team together', 'Buong pangkat'),
              ]),
              const SizedBox(height: 12),
              _field(
                  l10n(context, 'TITLE', 'PAMAGAT'),
                  _title,
                  l10n(
                      context, 'e.g. Speed Challenge', 'hal. Speed Challenge')),
              if (_kind == 'link')
                _field(
                    l10n(context, 'WEBSITE LINK', 'LINK NG WEBSITE'),
                    _link,
                    l10n(context, 'https://example.com',
                        'https://halimbawa.com'), validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) {
                    return l10n(context, 'Required', 'Kailangan');
                  }
                  if (t.contains(' ') || !t.contains('.')) {
                    return l10n(context, 'Not a valid link', 'Di-wastong link');
                  }
                  return null;
                }),
              if (_kind == 'quiz')
                _field(
                    l10n(context, 'QUESTION', 'TANONG'),
                    _prompt,
                    l10n(
                        context, 'What will you ask?', 'Ano ang itatanong mo?'),
                    multiline: true),
              if (_kind == 'quiz')
                Text(l10n(context, 'ANSWER CHOICES', 'PAGPIPILYAN'),
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: subText(context))),
              const SizedBox(height: 4),
              // The teacher taps the numbered circle of the correct answer.
              if (_kind == 'quiz')
                Text.rich(
                  TextSpan(children: [
                    TextSpan(
                        text:
                            l10n(context, 'Correct answer: ', 'Tamang sagot: '),
                        style: TextStyle(
                            color: subText(context),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700)),
                    TextSpan(
                        text: _choices[_answer].text.trim().isEmpty
                            ? l10n(context, 'Choice ${_answer + 1}',
                                'Pagpipilian ${_answer + 1}')
                            : _choices[_answer].text.trim(),
                        style: const TextStyle(
                            color: C.green,
                            fontSize: 13,
                            fontWeight: FontWeight.w900)),
                  ]),
                ),
              const SizedBox(height: 6),
              if (_kind == 'quiz')
                for (var i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 4),
                      decoration: BoxDecoration(
                        color: _answer == i
                            ? const Color(0xFF29B859).withValues(alpha: .08)
                            : Colors.white.withValues(alpha: .04),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: _answer == i
                                ? C.green
                                : Colors.white.withValues(alpha: .10),
                            width: _answer == i ? 2 : 1),
                      ),
                      child: Row(children: [
                        // tap the circle to mark the correct answer
                        InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => setState(() => _answer = i),
                          child: CircleAvatar(
                            radius: 16,
                            backgroundColor:
                                _answer == i ? C.green : subText(context),
                            child: Text('${i + 1}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w900)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _choices[i],
                            style: const TextStyle(color: C.navy),
                            onChanged: (_) => setState(
                                () {}), // refresh "Correct answer" label
                            validator: (v) => v == null || v.trim().isEmpty
                                ? l10n(context, 'Required', 'Kailangan')
                                : null,
                            decoration: _dec(
                                context,
                                l10n(context, 'Choice ${i + 1}',
                                    'Pagpipilian ${i + 1}')),
                          ),
                        ),
                        if (_answer == i) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.check_circle_rounded,
                              color: C.green, size: 20),
                        ],
                      ]),
                    ),
                  ),
              if (_kind == 'quiz')
                _field(
                    l10n(context, 'EXPLANATION (shown after answering)',
                        'PALIWANAG (pagkatapos sumagot)'),
                    _explanation,
                    l10n(context, 'Why is that the right answer?',
                        'Bakit iyon ang tamang sagot?'),
                    multiline: true),
              BigButton(
                widget.existing == null
                    ? l10n(context, 'CREATE CHALLENGE', 'GAWAAN NG HAMON')
                    : l10n(context, 'SAVE CHANGES', 'I-SAVE ANG PAGBABAGO'),
                color: C.green,
                icon: Icons.check_rounded,
                onTap: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
