import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------

class TeacherChallenge {
  final String id;
  final int sessionId;
  final String title;
  final String prompt;
  final List<String> choices;
  final int answer;
  final String explanation;
  final String mode; // 'solo', 'duo' or 'group'

  /// True when this challenge is a website link rather than a quiz:
  /// the URL is stored in [prompt] (e.g. 'https://phet.colorado.edu/...'),
  /// so no extra database column is needed.
  bool get isLink {
    final t = prompt.trim().toLowerCase();
    return t.startsWith('http://') || t.startsWith('https://');
  }

  const TeacherChallenge({
    required this.id,
    required this.sessionId,
    required this.title,
    required this.prompt,
    required this.choices,
    required this.answer,
    required this.explanation,
    this.mode = 'solo',
  });

  factory TeacherChallenge.fromJson(Map<String, dynamic> j) {
    final rawChoices = j['choices'] as List<dynamic>;
    return TeacherChallenge(
      id: j['id'] as String,
      sessionId: j['session_id'] as int,
      title: j['title'] as String? ?? 'Challenge',
      prompt: j['prompt'] as String? ?? '',
      choices: rawChoices.map((e) => e.toString()).toList(),
      answer: (j['answer'] as num? ?? 0).toInt(),
      explanation: j['explanation'] as String? ?? '',
      mode: (j['mode'] as String? ?? 'solo').toLowerCase(),
    );
  }
}

class ClassInfo {
  final String id;
  final String code;
  final String name;
  const ClassInfo({required this.id, required this.code, required this.name});

  factory ClassInfo.fromJson(Map<String, dynamic> j) => ClassInfo(
        id: j['id'] as String,
        code: j['code'] as String,
        name: j['name'] as String? ?? '',
      );
}

class OnlineScore {
  final int sessionId;
  final String kind;
  final String label;
  final int score;
  final int maxScore;
  final String createdAt;
  const OnlineScore({
    required this.sessionId,
    required this.kind,
    required this.label,
    required this.score,
    required this.maxScore,
    required this.createdAt,
  });

  factory OnlineScore.fromJson(Map<String, dynamic> j) => OnlineScore(
        sessionId: (j['session_id'] as num).toInt(),
        kind: j['kind'] as String? ?? '',
        label: j['label'] as String? ?? '',
        score: (j['score'] as num).toInt(),
        maxScore: (j['max_score'] as num).toInt(),
        createdAt: j['created_at'] as String? ?? '',
      );
}

// ---------------------------------------------------------------------------
// Student identity kept on the device (join-code accounts, no passwords)
// ---------------------------------------------------------------------------

class StudentSession {
  final String classCode;
  final String className;
  final String studentId;
  final String name;
  const StudentSession({
    required this.classCode,
    required this.className,
    required this.studentId,
    required this.name,
  });

  factory StudentSession.fromPrefs(SharedPreferences p) {
    final code = p.getString('onlineStudentClassCode') ?? '';
    final id = p.getString('onlineStudentId') ?? '';
    final name = p.getString('onlineStudentName') ?? '';
    final className = p.getString('onlineStudentClassName') ?? '';
    if (code.isEmpty || id.isEmpty) {
      return const StudentSession(
          classCode: '', className: '', studentId: '', name: '');
    }
    return StudentSession(
        classCode: code, className: className, studentId: id, name: name);
  }
}

// ---------------------------------------------------------------------------
// Service
// ---------------------------------------------------------------------------

class OnlineService {
  OnlineService._();
  static final OnlineService I = OnlineService._();

  bool get online => SupabaseConfig.configured;

  /// True when the learner chose Offline mode: no network calls are made and
  /// local lessons, practice and progress keep working without internet.
  bool _offline = false;
  bool get offlineMode => _offline;
  void syncOfflineMode(bool value) => _offline = value;

  /// Online features are usable only when configured and not in Offline mode.
  bool get _active => online && !_offline;

  StudentSession? _student;
  StudentSession? get student => _student;

  ClassInfo? get teacherClass {
    // The dashboard loads classes on demand; this is a cache for quick checks.
    return _teacherClassCache;
  }

  ClassInfo? _teacherClassCache;

  /// Call once at app start (after Supabase is initialized).
  Future<void> restore() async {
    final p = await SharedPreferences.getInstance();
    // Keep the remembered class login even in Offline mode so switching back
    // to Online mode resumes the same class.
    _student = StudentSession.fromPrefs(p);
  }

  Future<void> setStudent(StudentSession? value) async {
    _student = value;
    final p = await SharedPreferences.getInstance();
    if (value == null) {
      await p.remove('onlineStudentClassCode');
      await p.remove('onlineStudentId');
      await p.remove('onlineStudentName');
      await p.remove('onlineStudentClassName');
    } else {
      await p.setString('onlineStudentClassCode', value.classCode);
      await p.setString('onlineStudentId', value.studentId);
      await p.setString('onlineStudentName', value.name);
      await p.setString('onlineStudentClassName', value.className);
    }
  }

  // A first-run role picker so the device knows teacher vs student early.
  Future<bool> welcomeSeen() async =>
      (await SharedPreferences.getInstance()).getBool('welcomeSeen') ?? false;

  Future<void> markWelcomeSeen() async =>
      (await SharedPreferences.getInstance()).setBool('welcomeSeen', true);

  Object? _lastError;
  Object? get lastError => _lastError;

  String? _authError; // last teacher auth failure reason

  Future<void> _try(Future<void> Function() body) async {
    try {
      await body();
      _lastError = null;
    } on PostgrestException catch (e) {
      _lastError = e;
    } catch (e) {
      // Keep network/other failures too, so the screen can say
      // "Could not connect" instead of blaming the class code.
      _lastError = e;
    }
  }

  static const _noConnection =
      'Could not connect. Check your internet connection and try again.';
  static const _offlineMessage =
      'Offline mode is on. Switch to Online mode in Settings to use online features.';

  // ----- teacher auth -----

  Future<bool> signInTeacher(String email, String password) async {
    if (!_active) {
      _authError = _offlineMessage;
      return false;
    }
    try {
      await Supabase.instance.client.auth
          .signInWithPassword(email: email, password: password);
      _authError = null;
      return true;
    } on AuthException catch (e) {
      _authError = e.message;
      return false;
    } catch (_) {
      _authError = _noConnection;
      return false;
    }
  }

  Future<bool> signUpTeacher(String email, String password, String name) async {
    if (!_active) {
      _authError = _offlineMessage;
      return false;
    }
    try {
      await Supabase.instance.client.auth
          .signUp(email: email, password: password, data: {'name': name});
      if (Supabase.instance.client.auth.currentUser == null) {
        // User row was created, but Supabase demands email confirmation —
        // treated as failure until "Confirm email" is disabled in Supabase.
        _authError =
            'Supabase requires email confirmation. Dashboard → Authentication → Sign In / Providers → Email → turn OFF "Confirm email", then try again.';
        return false;
      }
      _authError = null;
      return true;
    } on AuthException catch (e) {
      _authError = e.message;
      return false;
    } catch (_) {
      _authError = _noConnection;
      return false;
    }
  }

  /// Last auth failure reason (from sign-up/sign-in), for friendlier errors.
  String? get authError => _authError;

  /// Synchronous flag (may be false right after an app restart, while the
  /// locally saved Supabase session has not been reloaded yet).
  bool get teacherSignedIn =>
      _active && Supabase.instance.client.auth.currentUser != null;

  /// Email of the signed-in teacher, for the dashboard header/empty state.
  String? get teacherEmail => Supabase.instance.client.auth.currentUser?.email;

  /// Restores the teacher session from local storage if needed and reports
  /// whether the teacher is really signed in. Use this *before* showing a
  /// login page — this fixes "why do I have to log in again?" on the welcome
  /// screen and in Settings.
  Future<bool> teacherSessionOk() async {
    if (!_active) return false;
    final auth = Supabase.instance.client.auth;
    if (auth.currentUser != null) return true;
    try {
      final session = await auth.getSession();
      return session != null;
    } catch (_) {
      return false;
    }
  }

  Future<void> signOutTeacher() async {
    if (!_active) return;
    await Supabase.instance.client.auth.signOut();
    _teacherClassCache = null;
  }

  Future<Map<String, dynamic>?> createClass(String name) async {
    final client = Supabase.instance.client;
    final uid = client.auth.currentUser?.id;
    if (!_active || uid == null) return null;
    const letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    const digits = '23456789';
    final rnd = DateTime.now().microsecondsSinceEpoch;
    for (var attempt = 0; attempt < 10; attempt++) {
      final seed = rnd + attempt * 7919;
      final code = '${letters[seed % 24]}${letters[(seed ~/ 24) % 24]}'
          '${digits[(seed ~/ 591) % 8]}${digits[(seed ~/ 4700) % 8]}'
          '${digits[(seed ~/ 37629) % 8]}';
      try {
        final rows = await client.from('classes').insert({
          'code': code,
          'name': name,
          'teacher_id': uid,
        }).select();
        if (rows.isEmpty) return null;
        return Map<String, dynamic>.from(rows.first as Map);
      } on PostgrestException catch (e) {
        if (e.code != '23505') {
          _lastError = e;
          return null;
        }
      }
    }
    return null;
  }

  Future<StudentSession?> joinClass(String code, String name) async {
    if (!_active) return null;
    final codeClean = code.trim().toUpperCase();
    final nameClean = name.trim();
    if (codeClean.isEmpty || nameClean.isEmpty) return null;
    StudentSession? result;

    // Preferred path: join_class() looks the class up on the server, so it
    // keeps working once the classes table is readable by the owner only.
    var rpcMissing = false;
    await _try(() async {
      List<dynamic> rows;
      try {
        rows = await Supabase.instance.client.rpc(
          'join_class',
          params: {'p_code': codeClean, 'p_name': nameClean},
        ) as List;
      } catch (_) {
        rpcMissing = true; // database has not run supabase_hardening.sql yet
        return;
      }
      if (rows.isEmpty) return; // unknown class code
      final row = Map<String, dynamic>.from(rows.first as Map);
      result = StudentSession(
        classCode: row['class_code'] as String? ?? '',
        className: row['class_name'] as String? ?? '',
        studentId: row['student_id'] as String,
        name: row['student_name'] as String? ?? nameClean,
      );
    });
    if (result != null || !rpcMissing) return result;

    // Legacy path for older databases (open read/insert policies still on).
    await _try(() async {
      final classes = await Supabase.instance.client
          .from('classes')
          .select()
          .eq('code', codeClean);
      if (classes.isEmpty) return;
      final cls = Map<String, dynamic>.from(classes.first as Map);
      // Re-login with the same username in the same class reuses the existing
      // student row so scores/history stay linked to one student.
      final existing = await Supabase.instance.client
          .from('students')
          .select()
          .eq('class_id', cls['id'])
          .ilike('name', nameClean);
      if (existing.isNotEmpty) {
        final row = Map<String, dynamic>.from(existing.first as Map);
        result = StudentSession(
          classCode: cls['code'] as String? ?? '',
          className: cls['name'] as String? ?? '',
          studentId: row['id'] as String,
          name: nameClean,
        );
        return;
      }
      final rows = await Supabase.instance.client
          .from('students')
          .insert({'class_id': cls['id'], 'name': nameClean}).select();
      if (rows.isEmpty) return;
      result = StudentSession(
        classCode: cls['code'] as String? ?? '',
        className: cls['name'] as String? ?? '',
        studentId: (rows.first as Map)['id'] as String,
        name: nameClean,
      );
    });
    return result;
  }

  /// Records a score row for the signed-in student (fire-and-forget friendly).
  Future<void> reportScore({
    required int sessionId,
    required String kind,
    required String label,
    required int score,
    required int maxScore,
  }) async {
    final s = _student;
    if (!_active || s == null || s.studentId.isEmpty) return;
    await _try(() async {
      await Supabase.instance.client.from('scores').upsert({
        'student_id': s.studentId,
        'session_id': sessionId,
        'kind': kind,
        'label': label,
        'score': score,
        'max_score': maxScore,
      }, onConflict: 'student_id,session_id,kind,label');
    });
  }

  // ----- reads -----

  Future<List<TeacherChallenge>> challengesForClass(
      String classId, int sessionId) async {
    if (!_active) return const [];
    try {
      final rows = await Supabase.instance.client
          .from('challenges')
          .select()
          .eq('class_id', classId)
          .eq('session_id', sessionId)
          .order('created_at');
      return rows
          .map((j) =>
              TeacherChallenge.fromJson(Map<String, dynamic>.from(j as Map)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<List<TeacherChallenge>> challengesForCode(
      String code, int sessionId) async {
    if (!_active) return const [];
    final codeClean = code.trim().toUpperCase();
    // Preferred path: challenges_for_code() resolves the class code on the
    // server, so it still works when classes are owner-readable only.
    try {
      final rows = await Supabase.instance.client.rpc(
        'challenges_for_code',
        params: {'p_code': codeClean, 'p_session': sessionId},
      ) as List;
      return rows
          .map((j) =>
              TeacherChallenge.fromJson(Map<String, dynamic>.from(j as Map)))
          .toList();
    } catch (_) {
      // Older database without the function: fall back to direct reads.
    }
    try {
      final classes = await Supabase.instance.client
          .from('classes')
          .select('id')
          .eq('code', codeClean);
      if (classes.isEmpty) return const [];
      final classId = (classes.first as Map)['id'] as String;
      return await challengesForClass(classId, sessionId);
    } catch (_) {
      return const [];
    }
  }

  Future<List<OnlineScore>> scoresForStudent(String studentId) async {
    if (!_active) return const [];
    try {
      final rows = await Supabase.instance.client
          .from('scores')
          .select()
          .eq('student_id', studentId)
          .order('session_id');
      return rows
          .map((j) => OnlineScore.fromJson(Map<String, dynamic>.from(j as Map)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<List<Map<String, dynamic>>> classWithStudents(String classId) async {
    if (!_active) return const [];
    try {
      final rows = await Supabase.instance.client
          .from('students')
          .select(
              'id, name, created_at, scores(score, max_score, session_id, kind, label)')
          .eq('class_id', classId)
          .order('created_at');
      return rows.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<List<TeacherChallenge>> challengeDisplayForClass(
      String classId) async {
    if (!_active) return const [];
    try {
      final rows = await Supabase.instance.client
          .from('challenges')
          .select()
          .eq('class_id', classId)
          .order('session_id')
          .order('created_at');
      return rows
          .map((j) =>
              TeacherChallenge.fromJson(Map<String, dynamic>.from(j as Map)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<bool> deleteChallenge(String id) async {
    if (!_active) return false;
    try {
      await Supabase.instance.client.from('challenges').delete().eq('id', id);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Updates an existing teacher challenge. Falls back to an update without
  /// the mode column when the server database does not have it yet.
  Future<bool> updateChallenge(
    String id, {
    required int sessionId,
    required String title,
    required String prompt,
    required List<String> choices,
    required int answer,
    required String explanation,
    String mode = 'solo',
  }) async {
    if (!_active) return false;
    final base = {
      'session_id': sessionId,
      'title': title,
      'prompt': prompt,
      'choices': choices,
      'answer': answer,
      'explanation': explanation,
    };
    lastModeSaveSupported = true;
    try {
      await Supabase.instance.client
          .from('challenges')
          .update({...base, 'mode': mode}).eq('id', id);
      return true;
    } catch (_) {
      lastModeSaveSupported = false;
      try {
        await Supabase.instance.client
            .from('challenges')
            .update(base)
            .eq('id', id);
        return true;
      } catch (_) {
        return false;
      }
    }
  }

  /// Deletes a class together with its challenges and student records.
  /// Best-effort per table so the class is still removed even if a child
  /// table (e.g. scores) has no cascade rule.
  Future<bool> deleteClass(String classId) async {
    if (!_active) return false;
    final client = Supabase.instance.client;
    try {
      await client.from('challenges').delete().eq('class_id', classId);
    } catch (_) {}
    try {
      // scores has no class_id column, it belongs to a student row.
      final studs = await client.from('students').select('id').eq(
            'class_id',
            classId,
          );
      final ids = studs.map((s) => (s as Map)['id']).toList();
      if (ids.isNotEmpty) {
        await client.from('scores').delete().inFilter('student_id', ids);
      }
    } catch (_) {}
    try {
      await client.from('students').delete().eq('class_id', classId);
    } catch (_) {}
    try {
      await client.from('classes').delete().eq('id', classId);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> addChallenge({
    required String classId,
    required int sessionId,
    required String title,
    required String prompt,
    required List<String> choices,
    required int answer,
    required String explanation,
    String mode = 'solo',
  }) async {
    if (!_active) return false;
    final base = {
      'class_id': classId,
      'session_id': sessionId,
      'title': title,
      'prompt': prompt,
      'choices': choices,
      'answer': answer,
      'explanation': explanation,
    };
    lastModeSaveSupported = true;
    try {
      await Supabase.instance.client.from('challenges').insert({
        ...base,
        'mode': mode,
      });
      return true;
    } catch (_) {
      // The mode column may not exist yet on the server; retry without it
      // so challenge creation never breaks for older databases.
      lastModeSaveSupported = false;
      try {
        await Supabase.instance.client.from('challenges').insert(base);
        return true;
      } catch (_) {
        return false;
      }
    }
  }

  /// True when the server rejected the [mode] column on the last insert,
  /// i.e. a non-solo mode could not be stored (see [addChallenge]).
  bool lastModeSaveSupported = true;

  Future<List<Map<String, dynamic>>> myClasses() async {
    if (!_active) return const [];
    // Restores a saved session first: right after an app restart the sync
    // flag can still be false, which used to look like "no classes yet".
    if (!await teacherSessionOk()) return const [];
    final uid = Supabase.instance.client.auth.currentUser?.id;
    if (uid == null) return const [];
    try {
      _lastError = null;
      // Only the signed-in teacher's own classes. The dashboard used to list
      // every row in `classes`, which showed other teachers' classes too.
      final rows = await Supabase.instance.client
          .from('classes')
          .select()
          .eq('teacher_id', uid)
          .order('created_at');
      return rows.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (e) {
      // Surface the reason on the dashboard instead of a silent empty list
      // (e.g. a permission problem after a policy change).
      _lastError = e;
      return const [];
    }
  }
}
