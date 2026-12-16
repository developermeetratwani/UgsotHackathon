import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/study_models.dart';

class ApiLogEntry {
  const ApiLogEntry({
    required this.method,
    required this.path,
    required this.statusCode,
    required this.timestamp,
    required this.note,
  });

  final String method;
  final String path;
  final int statusCode;
  final String timestamp;
  final String note;
}

class CoachAskResult {
  const CoachAskResult({
    required this.reply,
    required this.source, // 'groq' | 'local'
  });

  final String reply;
  final String source;
}

class PledgeOrderResult {
  const PledgeOrderResult({
    required this.ok,
    required this.mode, // 'razorpay_test' | 'sandbox'
    this.orderId,
    this.keyId,
    this.amountPaise = 10000,
    this.message = '',
  });

  final bool ok;
  final String mode;
  final String? orderId;
  final String? keyId;
  final int amountPaise;
  final String message;
}

/// Optional REST client connecting Flutter to the Node/MongoDB/Groq/Razorpay backend.
/// Gracefully degrades when running standalone in static browser mode.
class ApiSyncService {
  ApiSyncService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  final List<ApiLogEntry> recentLogs = <ApiLogEntry>[];
  bool backendOnline = false;
  String storageEngine = 'Browser LocalStorage';

  String resolveBaseUrl(String configuredUrl) {
    if (configuredUrl.isNotEmpty) {
      return configuredUrl.replaceAll(RegExp(r'/+$'), '');
    }
    if (kIsWeb) {
      final origin = Uri.base.origin;
      // When developing on Vite/Flutter debug port, default to localhost:4000;
      // when served directly by Express backend, same origin /api works seamlessly.
      if (origin.contains(':5173') || origin.contains('localhost:') && !origin.contains(':4000')) {
        return 'http://localhost:4000';
      }
      return origin;
    }
    return 'https://studysprint.developermeetratwani.workers.dev';
  }

  Map<String, String> _headers(String workspaceId) => <String, String>{
        'Content-Type': 'application/json',
        'X-Workspace-Id': workspaceId,
      };

  void _record(String method, String path, int code, String note) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final ss = now.second.toString().padLeft(2, '0');
    recentLogs.insert(
      0,
      ApiLogEntry(
        method: method,
        path: path,
        statusCode: code,
        timestamp: '$hh:$mm:$ss',
        note: note,
      ),
    );
    if (recentLogs.length > 25) recentLogs.removeLast();
  }

  Future<bool> checkHealth(String baseUrl, String workspaceId) async {
    try {
      final res = await _client
          .get(Uri.parse('$baseUrl/api/health'), headers: _headers(workspaceId))
          .timeout(const Duration(seconds: 3));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        backendOnline = true;
        storageEngine = json['database']?.toString() ?? 'Backend API';
        _record('GET', '/api/health', 200, storageEngine);
        return true;
      }
    } catch (_) {}
    backendOnline = false;
    storageEngine = 'Browser LocalStorage';
    return false;
  }

  Future<WorkspaceData?> fetchWorkspace(
    String baseUrl,
    String workspaceId,
  ) async {
    try {
      final res = await _client
          .get(
            Uri.parse('$baseUrl/api/workspace'),
            headers: _headers(workspaceId),
          )
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        final wsJson = decoded['workspace'] as Map<String, dynamic>?;
        if (wsJson != null) {
          _record('GET', '/api/workspace', 200, 'Loaded user workspace');
          return WorkspaceData.fromJson(wsJson);
        }
      }
    } catch (_) {}
    return null;
  }

  Future<WorkspaceData?> syncWorkspace(
    String baseUrl,
    String workspaceId,
    WorkspaceData data,
  ) async {
    try {
      final res = await _client
          .put(
            Uri.parse('$baseUrl/api/workspace'),
            headers: _headers(workspaceId),
            body: jsonEncode(data.toJson()),
          )
          .timeout(const Duration(seconds: 4));
      _record('PUT', '/api/workspace', res.statusCode, 'Synced ${data.sessions.length} sessions');
      if (res.statusCode == 200) {
        backendOnline = true;
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        if (body['workspace'] is Map<String, dynamic>) {
          return WorkspaceData.fromJson(body['workspace'] as Map<String, dynamic>);
        }
      }
    } catch (_) {
      backendOnline = false;
    }
    return null;
  }

  Future<void> pushFocusStatus({
    required String baseUrl,
    required String workspaceId,
    required bool active,
    required String subject,
    required List<String> blockedDomains,
    required bool blockShorts,
  }) async {
    try {
      final res = await _client
          .post(
            Uri.parse('$baseUrl/api/focus-status'),
            headers: _headers(workspaceId),
            body: jsonEncode(<String, dynamic>{
              'active': active,
              'subject': subject,
              'blockedDomains': blockedDomains,
              'blockShorts': blockShorts,
            }),
          )
          .timeout(const Duration(seconds: 3));
      _record('POST', '/api/focus-status', res.statusCode, active ? 'Shield ON' : 'Shield OFF');
    } catch (_) {}
  }

  Future<CoachAskResult> askCoach({
    required String baseUrl,
    required String workspaceId,
    required Map<String, dynamic> contextSummary,
    required String question,
    required String localFallbackReply,
  }) async {
    try {
      final res = await _client
          .post(
            Uri.parse('$baseUrl/api/coach/ask'),
            headers: _headers(workspaceId),
            body: jsonEncode(<String, dynamic>{
              'question': question,
              'summary': contextSummary,
            }),
          )
          .timeout(const Duration(seconds: 12));
      _record('POST', '/api/coach/ask', res.statusCode, 'AI Study Coach');
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final reply = json['reply']?.toString() ?? '';
        final source = json['source']?.toString() ?? 'local';
        if (reply.isNotEmpty) {
          return CoachAskResult(reply: reply, source: source);
        }
      }
    } catch (_) {}
    return CoachAskResult(reply: localFallbackReply, source: 'local');
  }

  Future<String?> createShareLink({
    required String baseUrl,
    required String workspaceId,
    required String studentAlias,
    required Map<String, dynamic> summary,
  }) async {
    try {
      final res = await _client
          .post(
            Uri.parse('$baseUrl/api/share'),
            headers: _headers(workspaceId),
            body: jsonEncode(<String, dynamic>{
              'alias': studentAlias,
              'summary': summary,
            }),
          )
          .timeout(const Duration(seconds: 4));
      _record('POST', '/api/share', res.statusCode, 'Created mentor link');
      if (res.statusCode == 201 || res.statusCode == 200) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final shareId = json['shareId']?.toString();
        if (shareId != null && shareId.isNotEmpty) {
          return '$baseUrl/share/$shareId';
        }
      }
    } catch (_) {}
    return null;
  }

  Future<({String source, List<QuizQuestion> questions})> generateQuiz({
    required String baseUrl,
    required String workspaceId,
    required String subject,
    required String topic,
    required String studentClass,
    required String boardOrExam,
  }) async {
    try {
      final res = await _client
          .post(
            Uri.parse('$baseUrl/api/quiz/generate'),
            headers: _headers(workspaceId),
            body: jsonEncode(<String, dynamic>{
              'subject': subject,
              'topic': topic,
              'studentClass': studentClass,
              'boardOrExam': boardOrExam,
              'count': 4,
            }),
          )
          .timeout(const Duration(seconds: 12));
      _record('POST', '/api/quiz/generate', res.statusCode, '$subject ($boardOrExam)');
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final rawQs = (json['questions'] as List<dynamic>? ?? <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(QuizQuestion.fromJson)
            .where((q) => q.question.isNotEmpty)
            .toList();
        if (rawQs.isNotEmpty) {
          return (source: json['source']?.toString() ?? 'groq', questions: rawQs);
        }
      }
    } catch (_) {}
    return (source: 'local', questions: <QuizQuestion>[]);
  }

  Future<StudyGroup?> fetchGroup({
    required String baseUrl,
    required String workspaceId,
    required String code,
  }) async {
    try {
      final res = await _client
          .get(
            Uri.parse('$baseUrl/api/groups/${Uri.encodeComponent(code)}'),
            headers: _headers(workspaceId),
          )
          .timeout(const Duration(seconds: 4));
      _record('GET', '/api/groups/$code', res.statusCode, 'Load group');
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        if (json['group'] is Map<String, dynamic>) {
          return StudyGroup.fromJson(json['group'] as Map<String, dynamic>);
        }
      }
    } catch (_) {}
    return null;
  }

  Future<StudyGroup?> createGroup({
    required String baseUrl,
    required String workspaceId,
    required String name,
    required int targetWeeklyMinutes,
    required GroupMember member,
  }) async {
    try {
      final res = await _client
          .post(
            Uri.parse('$baseUrl/api/groups'),
            headers: _headers(workspaceId),
            body: jsonEncode(<String, dynamic>{
              'name': name,
              'targetWeeklyMinutes': targetWeeklyMinutes,
              'member': member.toJson(),
            }),
          )
          .timeout(const Duration(seconds: 5));
      _record('POST', '/api/groups', res.statusCode, name);
      if (res.statusCode == 201 || res.statusCode == 200) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        if (json['group'] is Map<String, dynamic>) {
          return StudyGroup.fromJson(json['group'] as Map<String, dynamic>);
        }
      }
    } catch (_) {}
    return null;
  }

  Future<StudyGroup?> joinOrSyncGroup({
    required String baseUrl,
    required String workspaceId,
    required String code,
    required GroupMember member,
  }) async {
    try {
      final res = await _client
          .post(
            Uri.parse('$baseUrl/api/groups/${Uri.encodeComponent(code)}/join'),
            headers: _headers(workspaceId),
            body: jsonEncode(<String, dynamic>{'member': member.toJson()}),
          )
          .timeout(const Duration(seconds: 4));
      _record('POST', '/api/groups/$code/join', res.statusCode, 'Sync leaderboard');
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        if (json['group'] is Map<String, dynamic>) {
          return StudyGroup.fromJson(json['group'] as Map<String, dynamic>);
        }
      }
    } catch (_) {}
    return null;
  }

  Future<StudyGroup?> sendGroupMessage({
    required String baseUrl,
    required String workspaceId,
    required String code,
    required String author,
    required String text,
  }) async {
    try {
      final res = await _client
          .post(
            Uri.parse('$baseUrl/api/groups/${Uri.encodeComponent(code)}/message'),
            headers: _headers(workspaceId),
            body: jsonEncode(<String, dynamic>{'author': author, 'text': text}),
          )
          .timeout(const Duration(seconds: 4));
      _record('POST', '/api/groups/$code/message', res.statusCode, 'Group message');
      if (res.statusCode == 201 || res.statusCode == 200) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        if (json['group'] is Map<String, dynamic>) {
          return StudyGroup.fromJson(json['group'] as Map<String, dynamic>);
        }
      }
    } catch (_) {}
    return null;
  }

  Future<PledgeOrderResult> createPledgeOrder({
    required String baseUrl,
    required String workspaceId,
    required int amountInr,
    required String goalText,
  }) async {
    try {
      final res = await _client
          .post(
            Uri.parse('$baseUrl/api/pledge/create-order'),
            headers: _headers(workspaceId),
            body: jsonEncode(<String, dynamic>{
              'amountInr': amountInr,
              'goalText': goalText,
            }),
          )
          .timeout(const Duration(seconds: 8));
      _record('POST', '/api/pledge/create-order', res.statusCode, '₹$amountInr pledge order');
      if (res.statusCode == 200 || res.statusCode == 201) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        return PledgeOrderResult(
          ok: true,
          mode: json['mode']?.toString() ?? 'sandbox',
          orderId: json['orderId']?.toString(),
          keyId: json['keyId']?.toString(),
          amountPaise: (json['amountPaise'] as num?)?.toInt() ?? amountInr * 100,
          message: json['message']?.toString() ?? '',
        );
      }
    } catch (_) {}
    return PledgeOrderResult(
      ok: true,
      mode: 'sandbox',
      orderId: 'order_local_${DateTime.now().millisecondsSinceEpoch}',
      amountPaise: amountInr * 100,
      message: 'Offline local sandbox pledge activated.',
    );
  }

  Future<bool> verifyPledgePayment({
    required String baseUrl,
    required String workspaceId,
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    try {
      final res = await _client
          .post(
            Uri.parse('$baseUrl/api/pledge/verify'),
            headers: _headers(workspaceId),
            body: jsonEncode(<String, dynamic>{
              'orderId': orderId,
              'paymentId': paymentId,
              'signature': signature,
            }),
          )
          .timeout(const Duration(seconds: 5));
      _record('POST', '/api/pledge/verify', res.statusCode, 'Verified pledge');
      return res.statusCode == 200;
    } catch (_) {
      return true;
    }
  }

  Future<({bool ok, String? error, Map<String, dynamic>? user})> signUp({
    required String baseUrl,
    required String workspaceId,
    required String name,
    required String email,
    required String password,
    required String role,
    required String studentClass,
    required String boardOrExam,
  }) async {
    try {
      final res = await _client
          .post(
            Uri.parse('$baseUrl/api/auth/signup'),
            headers: _headers(workspaceId),
            body: jsonEncode(<String, dynamic>{
              'name': name,
              'email': email,
              'password': password,
              'role': role,
              'studentClass': studentClass,
              'boardOrExam': boardOrExam,
              'workspaceId': workspaceId,
            }),
          )
          .timeout(const Duration(seconds: 6));
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      _record('POST', '/api/auth/signup', res.statusCode, email);
      if (res.statusCode == 201 && body['ok'] == true) {
        return (
          ok: true,
          error: null,
          user: body['user'] as Map<String, dynamic>?,
        );
      }
      return (
        ok: false,
        error: body['error']?.toString() ?? 'Could not create account.',
        user: null,
      );
    } catch (_) {
      return (ok: false, error: 'NETWORK_OFFLINE', user: null);
    }
  }

  Future<({bool ok, String? error, Map<String, dynamic>? user})> login({
    required String baseUrl,
    required String workspaceId,
    required String email,
    required String password,
  }) async {
    try {
      final res = await _client
          .post(
            Uri.parse('$baseUrl/api/auth/login'),
            headers: _headers(workspaceId),
            body: jsonEncode(<String, dynamic>{
              'email': email,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 6));
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      _record('POST', '/api/auth/login', res.statusCode, email);
      if (res.statusCode == 200 && body['ok'] == true) {
        return (
          ok: true,
          error: null,
          user: body['user'] as Map<String, dynamic>?,
        );
      }
      return (
        ok: false,
        error: body['error']?.toString() ?? 'Invalid credentials.',
        user: null,
      );
    } catch (_) {
      return (ok: false, error: 'NETWORK_OFFLINE', user: null);
    }
  }
}
