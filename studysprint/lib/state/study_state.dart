import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/date_utils.dart';
import '../models/study_models.dart';
import '../services/analytics_engine.dart';
import '../services/api_sync_service.dart';
import '../services/curriculum_quiz_bank.dart';
import '../services/focus_guard.dart';
import '../services/sample_data.dart';
import '../services/storage_service.dart';

class StudyState extends ChangeNotifier {
  StudyState({
    StorageService? storage,
    ApiSyncService? api,
    String? todayOverride,
  })  : _storage = storage ?? StorageService(),
        _api = api ?? ApiSyncService(),
        _todayOverride = todayOverride;

  final StorageService _storage;
  final ApiSyncService _api;
  final String? _todayOverride;

  WorkspaceData _data = SampleData.createRiyaSample();
  bool _initialized = false;
  String _workspaceId = '';
  String _apiBaseUrl = '';

  // Pomodoro & Focus Shield runtime state
  Timer? _ticker;
  int _selectedMinutes = 25;
  int _remainingSeconds = 25 * 60;
  bool _timerRunning = false;
  String _timerSubject = 'Science';
  String _timerTopic = 'Focus Sprint';
  int _sprintDistractions = 0;
  bool _focusLockEnabled = true;

  // Coach / Share / Groups runtime state
  String? _aiCoachReply;
  String _aiCoachSource = 'local';
  bool _askingCoach = false;
  String? _shareUrl;
  bool _generatingShare = false;
  StudyGroup? _activeGroup;
  bool _groupBusy = false;
  String _soundscape = 'No Music';
  double _soundscapeVolume = 0.6;
  bool _blockYtHomepage = true;
  bool _onlyStudyChannels = true;

  String get soundscape => _soundscape;
  double get soundscapeVolume => _soundscapeVolume;
  bool get blockYtHomepage => _blockYtHomepage;
  bool get onlyStudyChannels => _onlyStudyChannels;

  String get todayIso => _todayOverride ?? StudyDateUtils.todayIso();
  WorkspaceData get data => _data;
  bool get initialized => _initialized;
  String get workspaceId => _workspaceId;
  bool get backendOnline => _api.backendOnline;
  String get storageEngine => _api.storageEngine;
  List<ApiLogEntry> get apiLogs => _api.recentLogs;
  String get effectiveApiUrl => _api.resolveBaseUrl(_apiBaseUrl);

  int get selectedMinutes => _selectedMinutes;
  int get remainingSeconds => _remainingSeconds;
  bool get timerRunning => _timerRunning;
  String get timerSubject => _timerSubject;
  String get timerTopic => _timerTopic;
  int get sprintDistractions => _sprintDistractions;
  bool get focusLockEnabled => _focusLockEnabled;
  bool get alwaysShieldApps => _data.alwaysShieldApps;
  int get sprintFocusIntegrity => (100 - (_sprintDistractions * 8)).clamp(20, 100);

  String? get aiCoachReply => _aiCoachReply;
  String get aiCoachSource => _aiCoachSource;
  bool get askingCoach => _askingCoach;
  String? get shareUrl => _shareUrl;
  bool get generatingShare => _generatingShare;
  StudyGroup? get activeGroup => _activeGroup;
  bool get groupBusy => _groupBusy;

  DashboardMetrics get metrics => AnalyticsEngine.compute(_data, todayIso: todayIso);
  List<SmartAlert> get alerts => AnalyticsEngine.computeAlerts(metrics, _data, todayIso: todayIso);
  List<RevisionItem> get revisionQueue =>
      AnalyticsEngine.computeRevisionQueue(_data.sessions, todayIso: todayIso);
  CoachPlan get localCoach =>
      AnalyticsEngine.computeLocalCoach(metrics, revisionQueue, _data.exams, todayIso: todayIso);

  List<StudySession> get sortedSessions => AnalyticsEngine.sortNewestFirst(_data.sessions);

  List<String> get knownSubjects {
    final seen = <String, String>{
      'maths': 'Maths',
      'science': 'Science',
      'english': 'English',
      'computer science': 'Computer Science',
      'history': 'History',
    };
    for (final s in _data.sessions) {
      final k = s.subject.trim().toLowerCase();
      if (k.isNotEmpty) seen.putIfAbsent(k, () => s.subject.trim());
    }
    for (final s in _data.syllabus) {
      final k = s.subject.trim().toLowerCase();
      if (k.isNotEmpty) seen.putIfAbsent(k, () => s.subject.trim());
    }
    return seen.values.toList();
  }

  Future<void> init() async {
    _workspaceId = await _storage.getOrCreateWorkspaceId();
    _apiBaseUrl = await _storage.getApiBaseUrl();
    _data = await _storage.loadWorkspace(todayIso: _todayOverride);

    // Auto-join study group if opened via invite link (?group=CODE)
    final groupFromUrl = kIsWeb ? Uri.base.queryParameters['group']?.trim() : null;
    if (groupFromUrl != null && groupFromUrl.isNotEmpty) {
      _data = _data.copyWith(joinedGroupCode: groupFromUrl.toUpperCase());
    }
    _activeGroup = _buildFallbackGroup(_data.joinedGroupCode);
    _initialized = true;
    notifyListeners();

    if (!FocusGuardPlatform.isWebPlatform && _data.alwaysShieldApps) {
      unawaited(_syncActiveShieldState());
    }

    final online = await _api.checkHealth(effectiveApiUrl, _workspaceId);
    if (online) {
      await _api.syncWorkspace(effectiveApiUrl, _workspaceId, _data);
      await syncMeToGroup();
      notifyListeners();
    }
  }

  Future<void> setCustomApiUrl(String url) async {
    await _storage.setApiBaseUrl(url);
    _apiBaseUrl = url.trim();
    await _api.checkHealth(effectiveApiUrl, _workspaceId);
    notifyListeners();
  }

  Future<void> _commit(WorkspaceData next) async {
    _data = next;
    notifyListeners();
    await _storage.saveWorkspace(next);
    unawaited(_api.syncWorkspace(effectiveApiUrl, _workspaceId, next));
  }

  // F1: Add study session
  Future<void> addSession({
    required String date,
    required String subject,
    String topic = '',
    required int minutes,
    required int confidence,
    String tag = 'None',
    int focusIntegrity = 100,
    int distractionCount = 0,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final item = StudySession(
      id: 'ses_$now',
      date: date.trim(),
      subject: subject.trim(),
      topic: topic.trim(),
      minutes: minutes,
      confidence: confidence.clamp(1, 5),
      tag: tag,
      focusIntegrity: focusIntegrity,
      distractionCount: distractionCount,
      createdAt: now,
    );
    await _commit(_data.copyWith(
      sessions: <StudySession>[item, ..._data.sessions],
      focusCoins: _data.focusCoins + (distractionCount == 0 ? 25 : 10),
    ));
  }

  // F3: Edit study session
  Future<void> updateSession(StudySession updated) async {
    final nextList = _data.sessions.map((s) => s.id == updated.id ? updated : s).toList();
    await _commit(_data.copyWith(sessions: nextList));
  }

  // F3: Delete & restore (Undo)
  Future<StudySession?> deleteSession(String id) async {
    final idx = _data.sessions.indexWhere((s) => s.id == id);
    if (idx < 0) return null;
    final removed = _data.sessions[idx];
    final nextList = List<StudySession>.from(_data.sessions)..removeAt(idx);
    await _commit(_data.copyWith(sessions: nextList));
    return removed;
  }

  Future<void> restoreSession(StudySession session) async {
    if (_data.sessions.any((s) => s.id == session.id)) return;
    await _commit(_data.copyWith(sessions: <StudySession>[session, ..._data.sessions]));
  }

  // F5: Weekly goal
  Future<void> updateWeeklyGoal(double hours) async {
    await _commit(_data.copyWith(weeklyGoalHours: hours));
  }

  // Syllabus Tree
  Future<void> toggleSyllabus(String id) async {
    final next = _data.syllabus
        .map((t) => t.id == id ? t.copyWith(completed: !t.completed) : t)
        .toList();
    await _commit(_data.copyWith(syllabus: next));
  }

  Future<void> updateSyllabusConfidence(String id, int confidence) async {
    final next = _data.syllabus
        .map((t) => t.id == id ? t.copyWith(confidence: confidence.clamp(1, 5)) : t)
        .toList();
    await _commit(_data.copyWith(syllabus: next));
  }

  Future<void> addSyllabusTopic(String subject, String chapter, int confidence) async {
    final item = SyllabusTopic(
      id: 'syl_${DateTime.now().millisecondsSinceEpoch}',
      subject: subject.trim(),
      chapter: chapter.trim(),
      completed: false,
      confidence: confidence.clamp(1, 5),
    );
    await _commit(_data.copyWith(syllabus: <SyllabusTopic>[..._data.syllabus, item]));
  }

  Future<void> deleteSyllabusTopic(String id) async {
    await _commit(_data.copyWith(
      syllabus: _data.syllabus.where((t) => t.id != id).toList(),
    ));
  }

  // Exam Countdowns
  Future<void> addExam({
    required String subject,
    required String title,
    required String examDate,
    int dailyTargetMinutes = 45,
  }) async {
    final item = ExamTarget(
      id: 'ex_${DateTime.now().millisecondsSinceEpoch}',
      subject: subject.trim(),
      title: title.trim(),
      examDate: examDate.trim(),
      dailyTargetMinutes: dailyTargetMinutes.clamp(10, 600),
    );
    await _commit(_data.copyWith(exams: <ExamTarget>[..._data.exams, item]));
  }

  Future<void> deleteExam(String id) async {
    await _commit(_data.copyWith(
      exams: _data.exams.where((e) => e.id != id).toList(),
    ));
  }

  // Weekly Timetable
  Future<void> addTimetableBlock(int weekday, String subject, int plannedMinutes) async {
    final item = TimetableBlock(
      id: 'tt_${DateTime.now().millisecondsSinceEpoch}',
      weekday: weekday.clamp(1, 7),
      subject: subject.trim(),
      plannedMinutes: plannedMinutes.clamp(10, 600),
    );
    await _commit(_data.copyWith(timetable: <TimetableBlock>[..._data.timetable, item]));
  }

  Future<void> deleteTimetableBlock(String id) async {
    await _commit(_data.copyWith(
      timetable: _data.timetable.where((t) => t.id != id).toList(),
    ));
  }

  // App Blocker Rules
  bool get _shieldShouldBeActive => (_timerRunning && _focusLockEnabled) || _data.alwaysShieldApps;

  Future<void> _syncActiveShieldState() async {
    final active = _shieldShouldBeActive;
    final blockedIdentifiers = active
        ? _data.blockedApps
            .where((a) => a.blockedDuringFocus)
            .map((a) => '${a.appName} · ${a.identifier}')
            .toList()
        : const <String>[];
    unawaited(FocusGuardPlatform.syncNativeAppBlocker(
      active: active,
      blockedPackages: blockedIdentifiers,
      blockShorts: active && _data.blockShortsAndReels,
      subject: _timerRunning ? _timerSubject : 'Always-On Shield',
    ));
    unawaited(_api.pushFocusStatus(
      baseUrl: effectiveApiUrl,
      workspaceId: _workspaceId,
      active: active,
      subject: _timerRunning ? _timerSubject : 'Always-On Shield',
      blockedDomains: blockedIdentifiers,
      blockShorts: active && _data.blockShortsAndReels,
    ));
  }

  Future<void> setAlwaysShieldApps(bool value) async {
    await _commit(_data.copyWith(alwaysShieldApps: value));
    await _syncActiveShieldState();
  }

  Future<void> toggleAppBlock(String id) async {
    final next = _data.blockedApps
        .map((a) => a.id == id ? a.copyWith(blockedDuringFocus: !a.blockedDuringFocus) : a)
        .toList();
    await _commit(_data.copyWith(blockedApps: next));
    await _syncActiveShieldState();
  }

  Future<void> updateAppLimit(String id, int limitMinutes) async {
    final next = _data.blockedApps
        .map((a) => a.id == id ? a.copyWith(dailyLimitMinutes: limitMinutes.clamp(0, 300)) : a)
        .toList();
    await _commit(_data.copyWith(blockedApps: next));
  }

  Future<void> addBlockedApp(String name, String identifier, String category, int limit) async {
    final item = BlockedAppRule(
      id: 'blk_${DateTime.now().millisecondsSinceEpoch}',
      appName: name.trim(),
      identifier: identifier.trim(),
      category: category,
      blockedDuringFocus: true,
      dailyLimitMinutes: limit.clamp(5, 240),
    );
    await _commit(_data.copyWith(blockedApps: <BlockedAppRule>[..._data.blockedApps, item]));
    await _syncActiveShieldState();
  }

  Future<void> removeBlockedApp(String id) async {
    await _commit(_data.copyWith(
      blockedApps: _data.blockedApps.where((b) => b.id != id).toList(),
    ));
    await _syncActiveShieldState();
  }

  Future<void> setBlockShorts(bool value) async {
    await _commit(_data.copyWith(blockShortsAndReels: value));
    await _syncActiveShieldState();
  }

  Future<void> setStrictFocusLock(bool value) async {
    _focusLockEnabled = value;
    await _commit(_data.copyWith(strictFocusLock: value));
    await _syncActiveShieldState();
  }

  Future<void> simulateBlockedAttempt(String appId) async {
    await _commit(_data.copyWith(
      blocksTriggeredToday: _data.blocksTriggeredToday + 1,
      minutesReclaimed: _data.minutesReclaimed + 12,
      focusCoins: _data.focusCoins + 5,
    ));
    FocusGuardPlatform.playFocusChime(warning: true);
  }

  Future<void> addMindDumpNote(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    await _commit(_data.copyWith(mindDump: <String>[trimmed, ..._data.mindDump]));
  }

  Future<void> removeMindDumpNote(int index) async {
    final next = List<String>.from(_data.mindDump)..removeAt(index);
    await _commit(_data.copyWith(mindDump: next));
  }

  // Pomodoro Timer & Focus Shield Orchestration
  void setSoundscape(String track) {
    _soundscape = track;
    if (_timerRunning) {
      FocusGuardPlatform.startAmbientSoundscape(track, volume: _soundscapeVolume);
    }
    notifyListeners();
  }

  void previewSoundscape(String track) {
    _soundscape = track;
    if (track == 'No Music') {
      FocusGuardPlatform.stopAmbientSoundscape();
    } else {
      FocusGuardPlatform.startAmbientSoundscape(track, volume: _soundscapeVolume);
    }
    notifyListeners();
  }

  void setSoundscapeVolume(double volume) {
    _soundscapeVolume = volume.clamp(0.05, 1.0);
    FocusGuardPlatform.setAmbientVolume(_soundscapeVolume);
    notifyListeners();
  }

  void setBlockYtHomepage(bool value) {
    _blockYtHomepage = value;
    notifyListeners();
  }

  void setOnlyStudyChannels(bool value) {
    _onlyStudyChannels = value;
    notifyListeners();
  }

  void configureTimer({int? minutes, String? subject, String? topic, bool? focusLock}) {
    if (!_timerRunning && minutes != null) {
      _selectedMinutes = minutes.clamp(1, 180);
      _remainingSeconds = _selectedMinutes * 60;
    }
    if (subject != null) _timerSubject = subject;
    if (topic != null) _timerTopic = topic;
    if (focusLock != null) _focusLockEnabled = focusLock;
    notifyListeners();
  }

  Future<void> startTimer({bool requestFullscreen = false}) async {
    if (_timerRunning) return;
    _timerRunning = true;
    notifyListeners();

    if (_focusLockEnabled) {
      FocusGuardPlatform.attachVisibilityListener(recordDistractionSwitch);
      if (requestFullscreen) {
        unawaited(FocusGuardPlatform.enterFullscreen());
      }
    }
    if (_soundscape != 'No Music') {
      FocusGuardPlatform.startAmbientSoundscape(_soundscape, volume: _soundscapeVolume);
    }
    unawaited(_syncActiveShieldState());

    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        unawaited(_onTimerFinished());
      }
    });
  }

  Future<void> _onTimerFinished() async {
    _ticker?.cancel();
    _timerRunning = false;
    FocusGuardPlatform.detachVisibilityListener();
    FocusGuardPlatform.stopAmbientSoundscape();
    FocusGuardPlatform.playFocusChime();
    unawaited(FocusGuardPlatform.exitFullscreen());
    unawaited(_pushShieldOff());
    notifyListeners();
  }

  void pauseTimer() {
    _ticker?.cancel();
    _timerRunning = false;
    FocusGuardPlatform.detachVisibilityListener();
    FocusGuardPlatform.stopAmbientSoundscape();
    unawaited(FocusGuardPlatform.exitFullscreen());
    unawaited(_pushShieldOff());
    notifyListeners();
  }

  void resetTimer() {
    _ticker?.cancel();
    _timerRunning = false;
    _remainingSeconds = _selectedMinutes * 60;
    _sprintDistractions = 0;
    FocusGuardPlatform.detachVisibilityListener();
    FocusGuardPlatform.stopAmbientSoundscape();
    unawaited(FocusGuardPlatform.exitFullscreen());
    unawaited(_pushShieldOff());
    notifyListeners();
  }

  Future<void> _pushShieldOff() async {
    await _syncActiveShieldState();
  }

  void recordDistractionSwitch() {
    if (!_timerRunning || !_focusLockEnabled) return;
    _sprintDistractions++;
    FocusGuardPlatform.playFocusChime(warning: true);
    _data = _data.copyWith(blocksTriggeredToday: _data.blocksTriggeredToday + 1);
    notifyListeners();
  }

  Future<int> logCompletedSprint({required int confidence, String tag = 'None'}) async {
    final elapsedSeconds = (_selectedMinutes * 60) - _remainingSeconds;
    final elapsedMinutes = elapsedSeconds >= 60 ? (elapsedSeconds / 60).round() : _selectedMinutes;
    final integrity = sprintFocusIntegrity;
    final distractions = _sprintDistractions;

    pauseTimer();
    await addSession(
      date: todayIso,
      subject: _timerSubject,
      topic: _timerTopic.isEmpty ? 'Pomodoro Sprint' : _timerTopic,
      minutes: elapsedMinutes,
      confidence: confidence,
      tag: tag,
      focusIntegrity: integrity,
      distractionCount: distractions,
    );
    resetTimer();
    return elapsedMinutes;
  }

  // AI Coach (Groq backend with automatic local fallback)
  Future<void> askStudyCoach(String question) async {
    _askingCoach = true;
    notifyListeners();

    final m = metrics;
    final summary = <String, dynamic>{
      'last7DaysHours': double.parse(m.last7DaysHours.toStringAsFixed(1)),
      'weeklyGoalHours': m.goalHours,
      'remainingHours': double.parse(m.remainingHours.toStringAsFixed(1)),
      'weakestSubject': m.weakestSubject?.subject,
      'weakestConfidence': m.weakestSubject?.avgConfidence,
      'streakDays': m.streakDays,
      'subjects': m.subjectStats
          .map((s) => <String, dynamic>{
                'subject': s.subject,
                'weekMinutes': s.last7DaysMinutes,
                'avgConfidence': double.parse(s.avgConfidence.toStringAsFixed(1)),
                'daysSinceStudied': s.daysSinceStudied,
              })
          .toList(),
      'upcomingExams': _data.exams
          .map((e) => <String, dynamic>{
                'title': e.title,
                'subject': e.subject,
                'daysLeft': StudyDateUtils.daysBetween(todayIso, e.examDate),
              })
          .toList(),
    };

    final local = localCoach;
    final fallback = '${local.headline}\n\n• ${local.tips.join('\n• ')}';
    final result = await _api.askCoach(
      baseUrl: effectiveApiUrl,
      workspaceId: _workspaceId,
      contextSummary: summary,
      question: question,
      localFallbackReply: fallback,
    );

    _aiCoachReply = result.reply;
    _aiCoachSource = result.source;
    _askingCoach = false;
    notifyListeners();
  }

  // Read-only Mentor / Buddy Share Link
  Future<String?> generateShareLink(String alias) async {
    _generatingShare = true;
    notifyListeners();
    final m = metrics;
    final url = await _api.createShareLink(
      baseUrl: effectiveApiUrl,
      workspaceId: _workspaceId,
      studentAlias: alias.trim().isEmpty ? 'Riya (Sample)' : alias.trim(),
      summary: <String, dynamic>{
        'last7DaysHours': StudyDateUtils.formatHours(m.last7DaysHours),
        'weeklyGoalHours': StudyDateUtils.formatHours(m.goalHours),
        'streakDays': m.streakDays,
        'weakestSubject': m.weakestSubject?.subject ?? 'None',
        'subjects': m.subjectStats
            .map((s) => <String, dynamic>{
                  'subject': s.subject,
                  'hours': StudyDateUtils.formatHours(s.last7DaysMinutes / 60),
                  'confidence': s.avgConfidence.toStringAsFixed(1),
                })
            .toList(),
      },
    );
    _shareUrl = url;
    _generatingShare = false;
    notifyListeners();
    return url;
  }

  // Razorpay Test Mode / Sandbox Focus Pledge
  Future<PledgeOrderResult> startFocusPledgeOrder({
    required int amountInr,
    required String goalText,
  }) {
    return _api.createPledgeOrder(
      baseUrl: effectiveApiUrl,
      workspaceId: _workspaceId,
      amountInr: amountInr,
      goalText: goalText,
    );
  }

  Future<void> activateFocusPledge({
    required int amountInr,
    required String goalText,
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    await _api.verifyPledgePayment(
      baseUrl: effectiveApiUrl,
      workspaceId: _workspaceId,
      orderId: orderId,
      paymentId: paymentId,
      signature: signature,
    );
    await _commit(_data.copyWith(
      pledge: FocusPledge(
        status: 'active',
        amountInr: amountInr,
        goalText: goalText,
        orderId: orderId,
        paymentId: paymentId,
        updatedAt: todayIso,
      ),
      focusCoins: _data.focusCoins + 50,
    ));
  }

  Future<void> completeFocusPledge() async {
    await _commit(_data.copyWith(
      pledge: FocusPledge(
        status: 'completed',
        amountInr: _data.pledge.amountInr,
        goalText: _data.pledge.goalText,
        orderId: _data.pledge.orderId,
        paymentId: _data.pledge.paymentId,
        updatedAt: todayIso,
      ),
      focusCoins: _data.focusCoins + 100,
    ));
  }

  // Student Profile (Class & Board / Entrance Exam + Avatar)
  Future<void> updateProfile({
    required String name,
    required String studentClass,
    required String boardOrExam,
    String? avatarData,
  }) async {
    await _commit(_data.copyWith(
      profile: _data.profile.copyWith(
        name: name.trim().isEmpty ? 'Student' : name.trim(),
        studentClass: studentClass,
        boardOrExam: boardOrExam,
        avatarData: avatarData,
        profileCustomized: true,
      ),
    ));
    await syncMeToGroup();
  }

  Future<void> setAvatarData(String? avatarData) async {
    await _commit(_data.copyWith(
      profile: _data.profile.copyWith(
        avatarData: avatarData,
        clearAvatar: avatarData == null,
        profileCustomized: true,
      ),
    ));
  }

  Future<String?> signUpAccount({
    required String name,
    required String email,
    required String password,
    required String role,
    required String studentClass,
    required String boardOrExam,
    String? avatarData,
  }) async {
    final res = await _api.signUp(
      baseUrl: effectiveApiUrl,
      workspaceId: _workspaceId,
      name: name,
      email: email,
      password: password,
      role: role,
      studentClass: studentClass,
      boardOrExam: boardOrExam,
    );
    if (!res.ok && res.error != 'NETWORK_OFFLINE') {
      return res.error ?? 'Sign-up failed.';
    }
    final user = res.user;
    await _commit(_data.copyWith(
      profile: StudentProfile(
        name: user?['name']?.toString() ?? name.trim(),
        email: user?['email']?.toString() ?? email.trim().toLowerCase(),
        role: user?['role']?.toString() ?? role,
        studentClass: user?['studentClass']?.toString() ?? studentClass,
        boardOrExam: user?['boardOrExam']?.toString() ?? boardOrExam,
        avatarData: avatarData ?? _data.profile.avatarData,
        profileCustomized: true,
        isLoggedIn: true,
      ),
    ));
    await syncMeToGroup();
    return null;
  }

  Future<String?> loginAccount({
    required String email,
    required String password,
  }) async {
    final res = await _api.login(
      baseUrl: effectiveApiUrl,
      workspaceId: _workspaceId,
      email: email,
      password: password,
    );
    if (res.error == 'NETWORK_OFFLINE') {
      return 'Backend server unavailable — sign in locally using Sign Up tab.';
    }
    if (!res.ok || res.user == null) {
      return res.error ?? 'Invalid email or password.';
    }
    final user = res.user!;
    final remoteWs = user['workspaceId']?.toString() ?? '';
    if (remoteWs.isNotEmpty && remoteWs != _workspaceId) {
      _workspaceId = remoteWs;
      await _storage.saveWorkspaceId(remoteWs);
      final remoteData = await _api.fetchWorkspace(
        effectiveApiUrl,
        _workspaceId,
      );
      if (remoteData != null) {
        _data = remoteData;
      }
    }
    await _commit(_data.copyWith(
      profile: StudentProfile(
        name: user['name']?.toString() ?? _data.profile.name,
        email: user['email']?.toString() ?? email.trim().toLowerCase(),
        role: user['role']?.toString() ?? 'Student',
        studentClass: user['studentClass']?.toString() ?? _data.profile.studentClass,
        boardOrExam: user['boardOrExam']?.toString() ?? _data.profile.boardOrExam,
        profileCustomized: true,
        isLoggedIn: true,
      ),
    ));
    await syncMeToGroup();
    return null;
  }

  Future<void> logoutToGuest() async {
    await _commit(_data.copyWith(
      profile: _data.profile.copyWith(
        isLoggedIn: false,
      ),
    ));
  }

  // AI / Curriculum Topic Quiz
  Future<({String source, List<QuizQuestion> questions})> generateTopicQuiz({
    required String subject,
    required String topic,
  }) async {
    final p = _data.profile;
    final remote = await _api.generateQuiz(
      baseUrl: effectiveApiUrl,
      workspaceId: _workspaceId,
      subject: subject,
      topic: topic,
      studentClass: p.studentClass,
      boardOrExam: p.boardOrExam,
    );
    if (remote.questions.isNotEmpty) {
      return remote;
    }
    return (
      source: 'local',
      questions: CurriculumQuizBank.generate(
        subject: subject,
        topic: topic,
        studentClass: p.studentClass,
        boardOrExam: p.boardOrExam,
      ),
    );
  }

  Future<void> recordQuizAttempt({
    required String subject,
    required String topic,
    required int score,
    required int total,
    required String source,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final attempt = TopicQuizAttempt(
      id: 'qz_$now',
      date: todayIso,
      subject: subject,
      topic: topic,
      studentClass: _data.profile.studentClass,
      boardOrExam: _data.profile.boardOrExam,
      score: score,
      total: total,
      source: source,
      createdAt: now,
    );
    final bonusCoins = (score / total) >= 0.75 ? 30 : 15;
    await _commit(_data.copyWith(
      quizAttempts: <TopicQuizAttempt>[attempt, ..._data.quizAttempts],
      focusCoins: _data.focusCoins + bonusCoins,
    ));
    await syncMeToGroup();
  }

  // Parent Portal Pass & Reward Goal
  Future<void> activateParentPass({
    required int amountInr,
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    await _api.verifyPledgePayment(
      baseUrl: effectiveApiUrl,
      workspaceId: _workspaceId,
      orderId: orderId,
      paymentId: paymentId,
      signature: signature,
    );
    await _commit(_data.copyWith(
      parentPortal: _data.parentPortal.copyWith(
        passActive: true,
        amountInr: amountInr,
        orderId: orderId,
        paymentId: paymentId,
        paidAt: todayIso,
      ),
    ));
  }

  Future<void> updateParentRewardGoal(String rewardGoal) async {
    final trimmed = rewardGoal.trim();
    if (trimmed.isEmpty) return;
    await _commit(_data.copyWith(
      parentPortal: _data.parentPortal.copyWith(rewardGoal: trimmed),
    ));
  }

  // Study Groups & Live Leaderboard
  GroupMember _myGroupMember() {
    final m = metrics;
    return GroupMember(
      id: _workspaceId.isEmpty ? 'local_me' : _workspaceId,
      name: _data.profile.name,
      studentClass: _data.profile.studentClass,
      boardOrExam: _data.profile.boardOrExam,
      weeklyMinutes: m.last7DaysMinutes,
      quizAvgPercent: m.avgQuizPercent,
      streakDays: m.streakDays,
      isFocusingNow: _timerRunning,
    );
  }

  StudyGroup _buildFallbackGroup(String code) {
    final me = _myGroupMember();
    return StudyGroup(
      code: code,
      name: code == 'SS-10CBSE' ? 'Class 10 CBSE Sprint Squad' : 'Study Group $code',
      targetWeeklyMinutes: 1200,
      members: <GroupMember>[
        me,
        const GroupMember(
          id: 'demo_kabir',
          name: 'Kabir (Sample)',
          studentClass: 'Class 10',
          boardOrExam: 'CBSE',
          weeklyMinutes: 210,
          quizAvgPercent: 85,
          streakDays: 3,
          isFocusingNow: true,
        ),
        const GroupMember(
          id: 'demo_ananya',
          name: 'Ananya (Sample)',
          studentClass: 'Class 10',
          boardOrExam: 'CBSE',
          weeklyMinutes: 195,
          quizAvgPercent: 90,
          streakDays: 4,
          isFocusingNow: false,
        ),
        const GroupMember(
          id: 'demo_aarav',
          name: 'Aarav (Sample)',
          studentClass: 'Class 10',
          boardOrExam: 'JEE Foundation',
          weeklyMinutes: 140,
          quizAvgPercent: 75,
          streakDays: 2,
          isFocusingNow: false,
        ),
      ],
      messages: const <GroupMessage>[
        GroupMessage(
          id: 'm1',
          author: 'Kabir (Sample)',
          text: 'Starting a 25m Science revision sprint — join in!',
          timestamp: '19:40',
        ),
        GroupMessage(
          id: 'm2',
          author: 'Ananya (Sample)',
          text: 'Scored 4/4 on Maths Quadratic quiz!',
          timestamp: '20:05',
        ),
      ],
    );
  }

  Future<void> syncMeToGroup() async {
    final code = _data.joinedGroupCode;
    final me = _myGroupMember();
    final remote = await _api.joinOrSyncGroup(
      baseUrl: effectiveApiUrl,
      workspaceId: _workspaceId,
      code: code,
      member: me,
    );
    if (remote != null) {
      _activeGroup = remote;
    } else if (_activeGroup != null) {
      final others = _activeGroup!.members.where((m) => m.id != me.id).toList();
      _activeGroup = StudyGroup(
        code: _activeGroup!.code,
        name: _activeGroup!.name,
        targetWeeklyMinutes: _activeGroup!.targetWeeklyMinutes,
        members: <GroupMember>[me, ...others],
        messages: _activeGroup!.messages,
      );
    }
    notifyListeners();
  }

  Future<String?> createStudyGroup(String name, int targetWeeklyMinutes) async {
    _groupBusy = true;
    notifyListeners();
    final me = _myGroupMember();
    final created = await _api.createGroup(
      baseUrl: effectiveApiUrl,
      workspaceId: _workspaceId,
      name: name.trim(),
      targetWeeklyMinutes: targetWeeklyMinutes,
      member: me,
    );
    _groupBusy = false;
    if (created != null) {
      _activeGroup = created;
      await _commit(_data.copyWith(joinedGroupCode: created.code));
      return created.code;
    }
    final localCode = 'SS-${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}';
    _activeGroup = StudyGroup(
      code: localCode,
      name: name.trim(),
      targetWeeklyMinutes: targetWeeklyMinutes,
      members: <GroupMember>[me],
      messages: <GroupMessage>[
        GroupMessage(
          id: 'm_local',
          author: me.name,
          text: 'Created study group "${name.trim()}" ($localCode)',
          timestamp: 'Now',
        ),
      ],
    );
    await _commit(_data.copyWith(joinedGroupCode: localCode));
    return localCode;
  }

  Future<bool> joinStudyGroup(String rawCode) async {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) return false;
    _groupBusy = true;
    notifyListeners();
    final me = _myGroupMember();
    final joined = await _api.joinOrSyncGroup(
      baseUrl: effectiveApiUrl,
      workspaceId: _workspaceId,
      code: code,
      member: me,
    );
    _groupBusy = false;
    if (joined != null) {
      _activeGroup = joined;
      await _commit(_data.copyWith(joinedGroupCode: joined.code));
      return true;
    }
    if (!backendOnline) {
      _activeGroup = _buildFallbackGroup(code);
      await _commit(_data.copyWith(joinedGroupCode: code));
      return true;
    }
    notifyListeners();
    return false;
  }

  Future<void> sendGroupMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _activeGroup == null) return;
    final updated = await _api.sendGroupMessage(
      baseUrl: effectiveApiUrl,
      workspaceId: _workspaceId,
      code: _activeGroup!.code,
      author: _data.profile.name,
      text: trimmed,
    );
    if (updated != null) {
      _activeGroup = updated;
    } else {
      final now = DateTime.now();
      final ts = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      _activeGroup = StudyGroup(
        code: _activeGroup!.code,
        name: _activeGroup!.name,
        targetWeeklyMinutes: _activeGroup!.targetWeeklyMinutes,
        members: _activeGroup!.members,
        messages: <GroupMessage>[
          ..._activeGroup!.messages,
          GroupMessage(
            id: 'm_${now.millisecondsSinceEpoch}',
            author: _data.profile.name,
            text: trimmed,
            timestamp: ts,
          ),
        ],
      );
    }
    notifyListeners();
  }

  String buildCsvExport() {
    final buf = StringBuffer('Date,Subject,Topic,Minutes,Confidence,Tag,FocusIntegrity\n');
    for (final s in sortedSessions) {
      final topic = s.topic.replaceAll('"', '""');
      final subj = s.subject.replaceAll('"', '""');
      buf.writeln('${s.date},"$subj","$topic",${s.minutes},${s.confidence},${s.tag},${s.focusIntegrity}%');
    }
    return buf.toString();
  }

  Future<void> resetToSampleData() async {
    _aiCoachReply = null;
    _shareUrl = null;
    await _commit(SampleData.createRiyaSample(todayIso: todayIso));
  }

  Future<void> clearAllData() async {
    _aiCoachReply = null;
    _shareUrl = null;
    await _commit(WorkspaceData(
      sessions: const <StudySession>[],
      weeklyGoalHours: _data.weeklyGoalHours,
      syllabus: const <SyllabusTopic>[],
      exams: const <ExamTarget>[],
      timetable: const <TimetableBlock>[],
      blockedApps: _data.blockedApps,
      blockShortsAndReels: _data.blockShortsAndReels,
      strictFocusLock: _data.strictFocusLock,
      blocksTriggeredToday: 0,
      minutesReclaimed: 0,
      focusCoins: 0,
      mindDump: const <String>[],
      pledge: const FocusPledge(),
    ));
  }

  @override
  void dispose() {
    _ticker?.cancel();
    FocusGuardPlatform.detachVisibilityListener();
    super.dispose();
  }
}
