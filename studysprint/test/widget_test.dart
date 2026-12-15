import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studysprint/core/date_utils.dart';
import 'package:studysprint/core/validators.dart';
import 'package:studysprint/main.dart';
import 'package:studysprint/services/analytics_engine.dart';
import 'package:studysprint/services/sample_data.dart';
import 'package:studysprint/state/study_state.dart';

void main() {
  group('Calendar Date & F1 Validation', () {
    test('rejects impossible calendar dates and future dates', () {
      expect(StudyDateUtils.parseStrictDate('2026-02-30'), isNull);
      expect(StudyDateUtils.parseStrictDate('2026-02-29'), isNull);
      expect(StudyDateUtils.parseStrictDate('2024-02-29'), isNotNull);
      expect(StudyDateUtils.parseStrictDate('2026-04-31'), isNull);

      expect(StudyValidators.validateStudyDate('2026-02-30', todayIso: '2026-12-10'), isNotNull);
      expect(StudyValidators.validateStudyDate('2026-12-11', todayIso: '2026-12-10'), isNotNull);
      expect(StudyValidators.validateStudyDate('2026-12-10', todayIso: '2026-12-10'), isNull);
    });

    test('rejects blank subjects, negative/zero minutes, and invalid goals', () {
      expect(StudyValidators.validateSubject('   '), isNotNull);
      expect(StudyValidators.validateMinutes('-10'), isNotNull);
      expect(StudyValidators.validateMinutes('0'), isNotNull);
      expect(StudyValidators.validateMinutes('45'), isNull);
      expect(StudyValidators.validateWeeklyGoalHours('0'), isNotNull);
      expect(StudyValidators.validateWeeklyGoalHours('10'), isNull);
    });

    test('last 7 days window includes today and 6 preceding days only', () {
      const today = '2026-12-10';
      expect(StudyDateUtils.isWithinLast7Days('2026-12-10', today), isTrue);
      expect(StudyDateUtils.isWithinLast7Days('2026-12-04', today), isTrue);
      expect(StudyDateUtils.isWithinLast7Days('2026-12-03', today), isFalse);
    });
  });

  group('Analytics, Smart Alerts (F5/F6), and Spaced Repetition', () {
    test('Riya sample shows 3h studied, 7h short, Science 3-day neglect, and clears on new Science log',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      const today = '2026-12-10';
      final state = StudyState(todayOverride: today);
      await state.init();

      final m1 = state.metrics;
      expect(m1.last7DaysHours, closeTo(3.0, 0.01));
      expect(m1.remainingHours, closeTo(7.0, 0.01));
      expect(m1.weakestSubject?.subject, equals('Science'));

      final alertsBefore = state.alerts.map((a) => a.message).join(' | ');
      expect(alertsBefore, contains('haven’t studied Science for 3 days'));
      expect(alertsBefore, contains('7 hours short'));

      await state.addSession(
        date: today,
        subject: 'Science',
        topic: 'Optics',
        minutes: 60,
        confidence: 4,
      );

      final m2 = state.metrics;
      expect(m2.last7DaysHours, closeTo(4.0, 0.01));
      expect(m2.remainingHours, closeTo(6.0, 0.01));
      final alertsAfter = state.alerts.map((a) => a.message).join(' | ');
      expect(alertsAfter, isNot(contains('haven’t studied Science for 3 days')));
      expect(alertsAfter, contains('6 hours short'));
    });

    test('spaced repetition schedules earlier review for lower confidence', () {
      const today = '2026-12-10';
      final data = SampleData.createRiyaSample(todayIso: today);
      final queue = AnalyticsEngine.computeRevisionQueue(data.sessions, todayIso: today);
      final sci = queue.firstWhere((r) => r.subject == 'Science');
      final cs = queue.firstWhere((r) => r.subject == 'Computer Science');
      expect(sci.daysUntilDue, lessThan(0));
      expect(cs.daysUntilDue, equals(2));
    });
  });

  group('Profile, Topic Quiz, Study Groups, and Parent Portal', () {
    test('updates Class/Board, generates curriculum quiz, scores attempt, and updates Parent & Leaderboard',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final state = StudyState(todayOverride: '2026-12-10');
      await state.init();

      await state.updateProfile(
        name: 'Aarav',
        studentClass: 'Class 12',
        boardOrExam: 'JEE (Main & Adv)',
      );
      expect(state.data.profile.studentClass, equals('Class 12'));
      expect(state.data.profile.boardOrExam, equals('JEE (Main & Adv)'));

      final quiz = await state.generateTopicQuiz(subject: 'Maths', topic: 'Quadratics');
      expect(quiz.questions.length, greaterThanOrEqualTo(3));
      expect(quiz.questions.first.question, contains('JEE'));

      await state.recordQuizAttempt(
        subject: 'Maths',
        topic: 'Quadratics',
        score: 4,
        total: 4,
        source: quiz.source,
      );
      expect(state.data.quizAttempts.first.percent, equals(100));

      await state.activateParentPass(
        amountInr: 199,
        orderId: 'order_test_1',
        paymentId: 'pay_test_1',
        signature: 'sandbox_verified',
      );
      expect(state.data.parentPortal.passActive, isTrue);

      final code = await state.createStudyGroup('JEE Rockets', 1000);
      expect(code, isNotNull);
      expect(state.activeGroup?.rankedMembers.first.name, equals('Aarav'));
    });
  });

  group('UI Smoke & Responsive Rendering', () {
    testWidgets('renders all tabs without overflow on 375px mobile including Groups, Coach, Parent',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = StudyState(todayOverride: '2026-12-10');
      await state.init();

      await tester.pumpWidget(StudySprintApp(state: state));
      await tester.pumpAndSettle();

      // Website launches directly on Login / Sign-Up screen; 1-tap Guest Demo enters dashboard.
      expect(find.text('Account · Sign In & Sign Up'), findsOneWidget);
      await tester.ensureVisible(find.text('Continue as Guest / Demo (No Login Needed)'));
      await tester.tap(find.text('Continue as Guest / Demo (No Login Needed)'));
      await tester.pumpAndSettle();

      expect(find.text('StudySprint'), findsOneWidget);
      expect(find.text('Smart Alerts'), findsOneWidget);

      await tester.tap(find.text('Focus'));
      await tester.pumpAndSettle();
      expect(find.text('Regain App & Shorts Shield'), findsOneWidget);

      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(find.text('Filter & Search Sessions'), findsOneWidget);

      await tester.tap(find.text('Plan'));
      await tester.pumpAndSettle();
      expect(find.text('AI Topic Practice Quiz'), findsOneWidget);

      await tester.tap(find.text('Groups'));
      await tester.pumpAndSettle();
      expect(find.text('Group Leaderboard'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.auto_awesome_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Ask StudySprint AI Coach'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.family_restroom_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Parent Progress Portal'), findsOneWidget);
    });

    testWidgets('meets WCAG tap target, labeled target, contrast guidelines and 2.0x text scaling',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = StudyState(todayOverride: '2026-12-10');
      await state.init();

      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: StudySprintApp(state: state),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Login landing page meets WCAG guidelines at 2.0x scale, then enter Guest dashboard and verify too.
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      await tester.ensureVisible(find.text('Continue as Guest / Demo (No Login Needed)'));
      await tester.tap(find.text('Continue as Guest / Demo (No Login Needed)'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('opens Login / Sign Up page on launch and updates Class & Board locally',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      tester.view.physicalSize = const Size(1000, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = StudyState(todayOverride: '2026-12-10');
      await state.init();

      await tester.pumpWidget(StudySprintApp(state: state));
      await tester.pumpAndSettle();

      expect(find.text('Account · Sign In & Sign Up'), findsOneWidget);
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();
      expect(find.text('Select Class / Grade'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Meera Nair');
      await tester.enterText(find.byType(TextFormField).at(1), 'meera@example.com');
      await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
      await tester.ensureVisible(find.text('Create Account & Start Studying'));
      await tester.tap(find.text('Create Account & Start Studying'));
      await tester.pumpAndSettle();

      expect(state.data.profile.isLoggedIn, isTrue);
      expect(state.data.profile.name, equals('Meera Nair'));
      expect(find.text('StudySprint'), findsOneWidget);
    });
  });
}
