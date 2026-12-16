/// Domain models for StudySprint + Focus Shield +
/// Student Profile (Class/Board), Topic Quizzes, Study Groups, and Parent Portal.
class StudySession {
  const StudySession({
    required this.id,
    required this.date,
    required this.subject,
    this.topic = '',
    required this.minutes,
    required this.confidence,
    this.tag = 'None',
    this.focusIntegrity = 100,
    this.distractionCount = 0,
    required this.createdAt,
  });

  final String id;
  final String date;
  final String subject;
  final String topic;
  final int minutes;
  final int confidence;
  final String tag;
  final int focusIntegrity;
  final int distractionCount;
  final int createdAt;

  StudySession copyWith({
    String? id,
    String? date,
    String? subject,
    String? topic,
    int? minutes,
    int? confidence,
    String? tag,
    int? focusIntegrity,
    int? distractionCount,
    int? createdAt,
  }) {
    return StudySession(
      id: id ?? this.id,
      date: date ?? this.date,
      subject: subject ?? this.subject,
      topic: topic ?? this.topic,
      minutes: minutes ?? this.minutes,
      confidence: confidence ?? this.confidence,
      tag: tag ?? this.tag,
      focusIntegrity: focusIntegrity ?? this.focusIntegrity,
      distractionCount: distractionCount ?? this.distractionCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'date': date,
        'subject': subject,
        'topic': topic,
        'minutes': minutes,
        'confidence': confidence,
        'tag': tag,
        'focusIntegrity': focusIntegrity,
        'distractionCount': distractionCount,
        'createdAt': createdAt,
      };

  static StudySession? fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    final date = json['date']?.toString() ?? '';
    final subject = json['subject']?.toString() ?? '';
    final minutes = (json['minutes'] as num?)?.toInt() ?? 0;
    final confidence = (json['confidence'] as num?)?.toInt() ?? 0;
    if (id.isEmpty || date.isEmpty || subject.isEmpty || minutes <= 0) {
      return null;
    }
    return StudySession(
      id: id,
      date: date,
      subject: subject,
      topic: json['topic']?.toString() ?? '',
      minutes: minutes,
      confidence: confidence.clamp(1, 5),
      tag: json['tag']?.toString() ?? 'None',
      focusIntegrity: ((json['focusIntegrity'] as num?)?.toInt() ?? 100).clamp(0, 100),
      distractionCount: ((json['distractionCount'] as num?)?.toInt() ?? 0).clamp(0, 999),
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
    );
  }
}

class StudentProfile {
  const StudentProfile({
    this.name = 'Riya (Sample)',
    this.studentClass = 'Class 10',
    this.boardOrExam = 'CBSE',
    this.profileCustomized = false,
    this.email,
    this.role = 'Student',
    this.isLoggedIn = false,
    this.avatarData,
  });

  final String name;
  final String studentClass;
  final String boardOrExam;
  final bool profileCustomized;
  final String? email;
  final String role;
  final bool isLoggedIn;
  final String? avatarData;

  StudentProfile copyWith({
    String? name,
    String? studentClass,
    String? boardOrExam,
    bool? profileCustomized,
    String? email,
    String? role,
    bool? isLoggedIn,
    String? avatarData,
    bool clearAvatar = false,
  }) {
    return StudentProfile(
      name: name ?? this.name,
      studentClass: studentClass ?? this.studentClass,
      boardOrExam: boardOrExam ?? this.boardOrExam,
      profileCustomized: profileCustomized ?? this.profileCustomized,
      email: email ?? this.email,
      role: role ?? this.role,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      avatarData: clearAvatar ? null : (avatarData ?? this.avatarData),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'studentClass': studentClass,
        'boardOrExam': boardOrExam,
        'profileCustomized': profileCustomized,
        'email': email,
        'role': role,
        'isLoggedIn': isLoggedIn,
        if (avatarData != null) 'avatarData': avatarData,
      };

  factory StudentProfile.fromJson(Map<String, dynamic> json) => StudentProfile(
        name: (json['name']?.toString().trim().isNotEmpty ?? false)
            ? json['name'].toString().trim()
            : 'Riya (Sample)',
        studentClass: json['studentClass']?.toString() ?? 'Class 10',
        boardOrExam: json['boardOrExam']?.toString() ?? 'CBSE',
        profileCustomized: json['profileCustomized'] == true,
        email: json['email']?.toString(),
        role: json['role']?.toString() == 'Parent' ? 'Parent' : 'Student',
        isLoggedIn: json['isLoggedIn'] == true,
        avatarData: json['avatarData']?.toString(),
      );
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final opts = (json['options'] as List<dynamic>? ?? <dynamic>[])
        .map((e) => e.toString())
        .toList();
    return QuizQuestion(
      id: json['id']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      options: opts.length >= 2 ? opts : const <String>['A', 'B', 'C', 'D'],
      correctIndex: ((json['correctIndex'] as num?)?.toInt() ?? 0)
          .clamp(0, opts.isNotEmpty ? opts.length - 1 : 0),
      explanation: json['explanation']?.toString() ?? '',
    );
  }
}

class TopicQuizAttempt {
  const TopicQuizAttempt({
    required this.id,
    required this.date,
    required this.subject,
    required this.topic,
    required this.studentClass,
    required this.boardOrExam,
    required this.score,
    required this.total,
    this.source = 'local',
    required this.createdAt,
  });

  final String id;
  final String date;
  final String subject;
  final String topic;
  final String studentClass;
  final String boardOrExam;
  final int score;
  final int total;
  final String source;
  final int createdAt;

  int get percent => total <= 0 ? 0 : ((score / total) * 100).round();

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'date': date,
        'subject': subject,
        'topic': topic,
        'studentClass': studentClass,
        'boardOrExam': boardOrExam,
        'score': score,
        'total': total,
        'source': source,
        'createdAt': createdAt,
      };

  factory TopicQuizAttempt.fromJson(Map<String, dynamic> json) => TopicQuizAttempt(
        id: json['id']?.toString() ?? '',
        date: json['date']?.toString() ?? '',
        subject: json['subject']?.toString() ?? '',
        topic: json['topic']?.toString() ?? '',
        studentClass: json['studentClass']?.toString() ?? 'Class 10',
        boardOrExam: json['boardOrExam']?.toString() ?? 'CBSE',
        score: (json['score'] as num?)?.toInt() ?? 0,
        total: ((json['total'] as num?)?.toInt() ?? 5).clamp(1, 20),
        source: json['source']?.toString() ?? 'local',
        createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
      );
}

class ParentPortalConfig {
  const ParentPortalConfig({
    this.passActive = false,
    this.planName = 'Parent & AI Tutor Pass',
    this.amountInr = 199,
    this.paymentId,
    this.orderId,
    this.paidAt,
    this.rewardGoal = 'Weekend treat when weekly goal + 75% quiz average met',
  });

  final bool passActive;
  final String planName;
  final int amountInr;
  final String? paymentId;
  final String? orderId;
  final String? paidAt;
  final String rewardGoal;

  ParentPortalConfig copyWith({
    bool? passActive,
    String? planName,
    int? amountInr,
    String? paymentId,
    String? orderId,
    String? paidAt,
    String? rewardGoal,
  }) {
    return ParentPortalConfig(
      passActive: passActive ?? this.passActive,
      planName: planName ?? this.planName,
      amountInr: amountInr ?? this.amountInr,
      paymentId: paymentId ?? this.paymentId,
      orderId: orderId ?? this.orderId,
      paidAt: paidAt ?? this.paidAt,
      rewardGoal: rewardGoal ?? this.rewardGoal,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'passActive': passActive,
        'planName': planName,
        'amountInr': amountInr,
        'paymentId': paymentId,
        'orderId': orderId,
        'paidAt': paidAt,
        'rewardGoal': rewardGoal,
      };

  factory ParentPortalConfig.fromJson(Map<String, dynamic> json) => ParentPortalConfig(
        passActive: json['passActive'] == true,
        planName: json['planName']?.toString() ?? 'Parent & AI Tutor Pass',
        amountInr: (json['amountInr'] as num?)?.toInt() ?? 199,
        paymentId: json['paymentId']?.toString(),
        orderId: json['orderId']?.toString(),
        paidAt: json['paidAt']?.toString(),
        rewardGoal: json['rewardGoal']?.toString() ??
            'Weekend treat when weekly goal + 75% quiz average met',
      );
}

class GroupMember {
  const GroupMember({
    required this.id,
    required this.name,
    required this.studentClass,
    required this.boardOrExam,
    required this.weeklyMinutes,
    required this.quizAvgPercent,
    required this.streakDays,
    this.isFocusingNow = false,
  });

  final String id;
  final String name;
  final String studentClass;
  final String boardOrExam;
  final int weeklyMinutes;
  final int quizAvgPercent;
  final int streakDays;
  final bool isFocusingNow;

  int get points => weeklyMinutes + (quizAvgPercent * 2) + (streakDays * 15);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'studentClass': studentClass,
        'boardOrExam': boardOrExam,
        'weeklyMinutes': weeklyMinutes,
        'quizAvgPercent': quizAvgPercent,
        'streakDays': streakDays,
        'isFocusingNow': isFocusingNow,
      };

  factory GroupMember.fromJson(Map<String, dynamic> json) => GroupMember(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? 'Student',
        studentClass: json['studentClass']?.toString() ?? 'Class 10',
        boardOrExam: json['boardOrExam']?.toString() ?? 'CBSE',
        weeklyMinutes: (json['weeklyMinutes'] as num?)?.toInt() ?? 0,
        quizAvgPercent: (json['quizAvgPercent'] as num?)?.toInt() ?? 0,
        streakDays: (json['streakDays'] as num?)?.toInt() ?? 0,
        isFocusingNow: json['isFocusingNow'] == true,
      );
}

class GroupMessage {
  const GroupMessage({
    required this.id,
    required this.author,
    required this.text,
    required this.timestamp,
  });

  final String id;
  final String author;
  final String text;
  final String timestamp;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'author': author,
        'text': text,
        'timestamp': timestamp,
      };

  factory GroupMessage.fromJson(Map<String, dynamic> json) => GroupMessage(
        id: json['id']?.toString() ?? '',
        author: json['author']?.toString() ?? 'Member',
        text: json['text']?.toString() ?? '',
        timestamp: json['timestamp']?.toString() ?? '',
      );
}

class StudyGroup {
  const StudyGroup({
    required this.code,
    required this.name,
    required this.targetWeeklyMinutes,
    required this.members,
    required this.messages,
  });

  final String code;
  final String name;
  final int targetWeeklyMinutes;
  final List<GroupMember> members;
  final List<GroupMessage> messages;

  List<GroupMember> get rankedMembers {
    final copy = List<GroupMember>.from(members);
    copy.sort((a, b) => b.points.compareTo(a.points));
    return copy;
  }

  int get totalGroupMinutes =>
      members.fold<int>(0, (sum, m) => sum + m.weeklyMinutes);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'code': code,
        'name': name,
        'targetWeeklyMinutes': targetWeeklyMinutes,
        'members': members.map((m) => m.toJson()).toList(),
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  factory StudyGroup.fromJson(Map<String, dynamic> json) => StudyGroup(
        code: json['code']?.toString() ?? 'SS-10CBSE',
        name: json['name']?.toString() ?? 'Class 10 CBSE Warriors',
        targetWeeklyMinutes: (json['targetWeeklyMinutes'] as num?)?.toInt() ?? 900,
        members: (json['members'] as List<dynamic>? ?? <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(GroupMember.fromJson)
            .toList(),
        messages: (json['messages'] as List<dynamic>? ?? <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(GroupMessage.fromJson)
            .toList(),
      );
}

class SyllabusTopic {
  const SyllabusTopic({
    required this.id,
    required this.subject,
    required this.chapter,
    this.completed = false,
    this.confidence = 3,
  });

  final String id;
  final String subject;
  final String chapter;
  final bool completed;
  final int confidence;

  SyllabusTopic copyWith({
    bool? completed,
    int? confidence,
    String? chapter,
    String? subject,
  }) {
    return SyllabusTopic(
      id: id,
      subject: subject ?? this.subject,
      chapter: chapter ?? this.chapter,
      completed: completed ?? this.completed,
      confidence: confidence ?? this.confidence,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'subject': subject,
        'chapter': chapter,
        'completed': completed,
        'confidence': confidence,
      };

  factory SyllabusTopic.fromJson(Map<String, dynamic> json) => SyllabusTopic(
        id: json['id']?.toString() ?? '',
        subject: json['subject']?.toString() ?? '',
        chapter: json['chapter']?.toString() ?? '',
        completed: json['completed'] == true,
        confidence: ((json['confidence'] as num?)?.toInt() ?? 3).clamp(1, 5),
      );
}

class ExamTarget {
  const ExamTarget({
    required this.id,
    required this.subject,
    required this.title,
    required this.examDate,
    this.dailyTargetMinutes = 45,
  });

  final String id;
  final String subject;
  final String title;
  final String examDate;
  final int dailyTargetMinutes;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'subject': subject,
        'title': title,
        'examDate': examDate,
        'dailyTargetMinutes': dailyTargetMinutes,
      };

  factory ExamTarget.fromJson(Map<String, dynamic> json) => ExamTarget(
        id: json['id']?.toString() ?? '',
        subject: json['subject']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        examDate: json['examDate']?.toString() ?? '',
        dailyTargetMinutes: ((json['dailyTargetMinutes'] as num?)?.toInt() ?? 45).clamp(10, 600),
      );
}

class TimetableBlock {
  const TimetableBlock({
    required this.id,
    required this.weekday,
    required this.subject,
    required this.plannedMinutes,
  });

  final String id;
  final int weekday;
  final String subject;
  final int plannedMinutes;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'weekday': weekday,
        'subject': subject,
        'plannedMinutes': plannedMinutes,
      };

  factory TimetableBlock.fromJson(Map<String, dynamic> json) => TimetableBlock(
        id: json['id']?.toString() ?? '',
        weekday: ((json['weekday'] as num?)?.toInt() ?? 1).clamp(1, 7),
        subject: json['subject']?.toString() ?? '',
        plannedMinutes: ((json['plannedMinutes'] as num?)?.toInt() ?? 30).clamp(10, 600),
      );
}

class BlockedAppRule {
  const BlockedAppRule({
    required this.id,
    required this.appName,
    required this.identifier,
    required this.category,
    this.blockedDuringFocus = true,
    this.dailyLimitMinutes = 20,
    this.usedMinutesToday = 0,
  });

  final String id;
  final String appName;
  final String identifier;
  final String category;
  final bool blockedDuringFocus;
  final int dailyLimitMinutes;
  final int usedMinutesToday;

  BlockedAppRule copyWith({
    bool? blockedDuringFocus,
    int? dailyLimitMinutes,
    int? usedMinutesToday,
  }) {
    return BlockedAppRule(
      id: id,
      appName: appName,
      identifier: identifier,
      category: category,
      blockedDuringFocus: blockedDuringFocus ?? this.blockedDuringFocus,
      dailyLimitMinutes: dailyLimitMinutes ?? this.dailyLimitMinutes,
      usedMinutesToday: usedMinutesToday ?? this.usedMinutesToday,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'appName': appName,
        'identifier': identifier,
        'category': category,
        'blockedDuringFocus': blockedDuringFocus,
        'dailyLimitMinutes': dailyLimitMinutes,
        'usedMinutesToday': usedMinutesToday,
      };

  factory BlockedAppRule.fromJson(Map<String, dynamic> json) => BlockedAppRule(
        id: json['id']?.toString() ?? '',
        appName: json['appName']?.toString() ?? '',
        identifier: json['identifier']?.toString() ?? '',
        category: json['category']?.toString() ?? 'Social',
        blockedDuringFocus: json['blockedDuringFocus'] != false,
        dailyLimitMinutes: ((json['dailyLimitMinutes'] as num?)?.toInt() ?? 20).clamp(0, 300),
        usedMinutesToday: ((json['usedMinutesToday'] as num?)?.toInt() ?? 0).clamp(0, 600),
      );
}

class FocusPledge {
  const FocusPledge({
    this.status = 'none',
    this.amountInr = 100,
    this.goalText = 'Hit weekly study target & keep < 3 distractions',
    this.orderId,
    this.paymentId,
    this.updatedAt,
  });

  final String status;
  final int amountInr;
  final String goalText;
  final String? orderId;
  final String? paymentId;
  final String? updatedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'status': status,
        'amountInr': amountInr,
        'goalText': goalText,
        'orderId': orderId,
        'paymentId': paymentId,
        'updatedAt': updatedAt,
      };

  factory FocusPledge.fromJson(Map<String, dynamic> json) => FocusPledge(
        status: json['status']?.toString() ?? 'none',
        amountInr: ((json['amountInr'] as num?)?.toInt() ?? 100).clamp(10, 5000),
        goalText: json['goalText']?.toString() ?? 'Hit weekly study target',
        orderId: json['orderId']?.toString(),
        paymentId: json['paymentId']?.toString(),
        updatedAt: json['updatedAt']?.toString(),
      );
}

class WorkspaceData {
  const WorkspaceData({
    required this.sessions,
    required this.weeklyGoalHours,
    required this.syllabus,
    required this.exams,
    required this.timetable,
    required this.blockedApps,
    this.profile = const StudentProfile(),
    this.quizAttempts = const <TopicQuizAttempt>[],
    this.parentPortal = const ParentPortalConfig(),
    this.joinedGroupCode = 'SS-10CBSE',
    this.blockShortsAndReels = true,
    this.strictFocusLock = true,
    this.alwaysShieldApps = false,
    this.blocksTriggeredToday = 4,
    this.minutesReclaimed = 55,
    this.focusCoins = 120,
    this.mindDump = const <String>[],
    this.pledge = const FocusPledge(),
  });

  final List<StudySession> sessions;
  final double weeklyGoalHours;
  final List<SyllabusTopic> syllabus;
  final List<ExamTarget> exams;
  final List<TimetableBlock> timetable;
  final List<BlockedAppRule> blockedApps;
  final StudentProfile profile;
  final List<TopicQuizAttempt> quizAttempts;
  final ParentPortalConfig parentPortal;
  final String joinedGroupCode;
  final bool blockShortsAndReels;
  final bool strictFocusLock;
  final bool alwaysShieldApps;
  final int blocksTriggeredToday;
  final int minutesReclaimed;
  final int focusCoins;
  final List<String> mindDump;
  final FocusPledge pledge;

  WorkspaceData copyWith({
    List<StudySession>? sessions,
    double? weeklyGoalHours,
    List<SyllabusTopic>? syllabus,
    List<ExamTarget>? exams,
    List<TimetableBlock>? timetable,
    List<BlockedAppRule>? blockedApps,
    StudentProfile? profile,
    List<TopicQuizAttempt>? quizAttempts,
    ParentPortalConfig? parentPortal,
    String? joinedGroupCode,
    bool? blockShortsAndReels,
    bool? strictFocusLock,
    bool? alwaysShieldApps,
    int? blocksTriggeredToday,
    int? minutesReclaimed,
    int? focusCoins,
    List<String>? mindDump,
    FocusPledge? pledge,
  }) {
    return WorkspaceData(
      sessions: sessions ?? this.sessions,
      weeklyGoalHours: weeklyGoalHours ?? this.weeklyGoalHours,
      syllabus: syllabus ?? this.syllabus,
      exams: exams ?? this.exams,
      timetable: timetable ?? this.timetable,
      blockedApps: blockedApps ?? this.blockedApps,
      profile: profile ?? this.profile,
      quizAttempts: quizAttempts ?? this.quizAttempts,
      parentPortal: parentPortal ?? this.parentPortal,
      joinedGroupCode: joinedGroupCode ?? this.joinedGroupCode,
      blockShortsAndReels: blockShortsAndReels ?? this.blockShortsAndReels,
      strictFocusLock: strictFocusLock ?? this.strictFocusLock,
      alwaysShieldApps: alwaysShieldApps ?? this.alwaysShieldApps,
      blocksTriggeredToday: blocksTriggeredToday ?? this.blocksTriggeredToday,
      minutesReclaimed: minutesReclaimed ?? this.minutesReclaimed,
      focusCoins: focusCoins ?? this.focusCoins,
      mindDump: mindDump ?? this.mindDump,
      pledge: pledge ?? this.pledge,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'sessions': sessions.map((s) => s.toJson()).toList(),
        'weeklyGoalHours': weeklyGoalHours,
        'syllabus': syllabus.map((s) => s.toJson()).toList(),
        'exams': exams.map((e) => e.toJson()).toList(),
        'timetable': timetable.map((t) => t.toJson()).toList(),
        'blockedApps': blockedApps.map((b) => b.toJson()).toList(),
        'profile': profile.toJson(),
        'quizAttempts': quizAttempts.map((q) => q.toJson()).toList(),
        'parentPortal': parentPortal.toJson(),
        'joinedGroupCode': joinedGroupCode,
        'blockShortsAndReels': blockShortsAndReels,
        'strictFocusLock': strictFocusLock,
        'alwaysShieldApps': alwaysShieldApps,
        'blocksTriggeredToday': blocksTriggeredToday,
        'minutesReclaimed': minutesReclaimed,
        'focusCoins': focusCoins,
        'mindDump': mindDump,
        'pledge': pledge.toJson(),
      };

  factory WorkspaceData.fromJson(Map<String, dynamic> json) {
    final rawSessions = (json['sessions'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(StudySession.fromJson)
        .whereType<StudySession>()
        .toList();
    final rawSyllabus = (json['syllabus'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(SyllabusTopic.fromJson)
        .where((s) => s.id.isNotEmpty && s.subject.isNotEmpty)
        .toList();
    final rawExams = (json['exams'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(ExamTarget.fromJson)
        .where((e) => e.id.isNotEmpty && e.subject.isNotEmpty)
        .toList();
    final rawTimetable = (json['timetable'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(TimetableBlock.fromJson)
        .where((t) => t.id.isNotEmpty && t.subject.isNotEmpty)
        .toList();
    final rawBlocked = (json['blockedApps'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(BlockedAppRule.fromJson)
        .where((b) => b.id.isNotEmpty && b.appName.isNotEmpty)
        .toList();
    final rawQuizzes = (json['quizAttempts'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(TopicQuizAttempt.fromJson)
        .where((q) => q.id.isNotEmpty && q.subject.isNotEmpty)
        .toList();

    return WorkspaceData(
      sessions: rawSessions,
      weeklyGoalHours: ((json['weeklyGoalHours'] as num?)?.toDouble() ?? 10.0).clamp(0.5, 168.0),
      syllabus: rawSyllabus,
      exams: rawExams,
      timetable: rawTimetable,
      blockedApps: rawBlocked,
      profile: json['profile'] is Map<String, dynamic>
          ? StudentProfile.fromJson(json['profile'] as Map<String, dynamic>)
          : const StudentProfile(),
      quizAttempts: rawQuizzes,
      parentPortal: json['parentPortal'] is Map<String, dynamic>
          ? ParentPortalConfig.fromJson(json['parentPortal'] as Map<String, dynamic>)
          : const ParentPortalConfig(),
      joinedGroupCode: json['joinedGroupCode']?.toString() ?? 'SS-10CBSE',
      blockShortsAndReels: json['blockShortsAndReels'] != false,
      strictFocusLock: json['strictFocusLock'] != false,
      alwaysShieldApps: json['alwaysShieldApps'] == true,
      blocksTriggeredToday: (json['blocksTriggeredToday'] as num?)?.toInt() ?? 0,
      minutesReclaimed: (json['minutesReclaimed'] as num?)?.toInt() ?? 0,
      focusCoins: (json['focusCoins'] as num?)?.toInt() ?? 0,
      mindDump: (json['mindDump'] as List<dynamic>? ?? <dynamic>[])
          .map((e) => e.toString())
          .toList(),
      pledge: json['pledge'] is Map<String, dynamic>
          ? FocusPledge.fromJson(json['pledge'] as Map<String, dynamic>)
          : const FocusPledge(),
    );
  }
}
