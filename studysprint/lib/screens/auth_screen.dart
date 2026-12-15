import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../services/focus_guard.dart';
import '../state/study_state.dart';
import '../widgets/profile_setup_sheet.dart';

/// Dedicated Sign In / Sign Up screen (usable standalone or embedded in Account tab)
/// with Class & Board/Exam onboarding, Role switch, password strength check, and Guest entry.
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.state,
    this.initialSignUp = false,
    this.embedded = false,
    this.onDone,
  });

  final StudyState state;
  final bool initialSignUp;
  final bool embedded;
  final void Function(String? role)? onDone;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  late bool _isSignUp;
  bool _obscurePassword = true;
  bool _submitting = false;
  bool _submittedOnce = false;
  String? _serverError;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _passwordCtrl;

  String _role = 'Student';
  late String _studentClass;
  late String _boardOrExam;

  @override
  void initState() {
    super.initState();
    _isSignUp = widget.initialSignUp;
    final p = widget.state.data.profile;
    _nameCtrl = TextEditingController(
      text: p.name == 'Riya (Sample)' ? '' : p.name,
    );
    _emailCtrl = TextEditingController(text: p.email ?? '');
    _passwordCtrl = TextEditingController();
    _role = p.role == 'Parent' ? 'Parent' : 'Student';
    _studentClass =
        kStudentClasses.contains(p.studentClass) ? p.studentClass : 'Class 10';
    _boardOrExam =
        kBoardsAndExams.contains(p.boardOrExam) ? p.boardOrExam : 'CBSE';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  ({String label, double score, Color color}) _passwordStrength(String pwd) {
    if (pwd.isEmpty) {
      return (label: 'Enter at least 6 characters', score: 0.0, color: AppTheme.mutedInk);
    }
    var pts = 0;
    if (pwd.length >= 6) pts++;
    if (pwd.length >= 8) pts++;
    if (RegExp(r'[0-9]').hasMatch(pwd)) pts++;
    if (RegExp(r'[A-Z!@#$%^&*(),.?":{}|<>]').hasMatch(pwd)) pts++;
    return switch (pts) {
      <= 1 => (label: 'Weak (use 6+ chars & numbers)', score: 0.3, color: AppTheme.danger),
      2 => (label: 'Fair', score: 0.6, color: AppTheme.warning),
      3 => (label: 'Good', score: 0.8, color: AppTheme.primaryOrange),
      _ => (label: 'Strong', score: 1.0, color: AppTheme.success),
    };
  }

  void _fillDemo({required String role}) {
    setState(() {
      _isSignUp = true;
      _role = role;
      _nameCtrl.text = role == 'Parent' ? 'Sunita Sharma' : 'Aarav Sharma';
      _emailCtrl.text = role == 'Parent'
          ? 'parent.${DateTime.now().millisecondsSinceEpoch % 10000}@studysprint.demo'
          : 'aarav.${DateTime.now().millisecondsSinceEpoch % 10000}@studysprint.demo';
      _passwordCtrl.text = 'Sprint@2026';
      _studentClass = 'Class 12';
      _boardOrExam = 'JEE (Main & Adv)';
      _serverError = null;
    });
  }

  Future<void> _submit() async {
    setState(() {
      _submittedOnce = true;
      _serverError = null;
    });
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    final String? error;
    if (_isSignUp) {
      error = await widget.state.signUpAccount(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        role: _role,
        studentClass: _studentClass,
        boardOrExam: _boardOrExam,
      );
    } else {
      error = await widget.state.loginAccount(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
    }

    if (!mounted) return;
    setState(() => _submitting = false);

    if (error != null) {
      setState(() => _serverError = error);
      return;
    }

    final signedRole = widget.state.data.profile.role;
    if (widget.embedded || widget.onDone != null) {
      if (widget.embedded) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Signed in as ${widget.state.data.profile.name} (${widget.state.data.profile.studentClass} · ${widget.state.data.profile.boardOrExam})',
            ),
          ),
        );
      }
      widget.onDone?.call(signedRole);
    } else {
      Navigator.of(context).pop(signedRole);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.state.data.profile;
    final strength = _passwordStrength(_passwordCtrl.text);

    final cardContent = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: const BorderSide(color: AppTheme.warmBorder, width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.softPeach,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          color: AppTheme.deepOrange,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isSignUp
                                  ? 'Create StudySprint Account'
                                  : 'Sign In to StudySprint',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Text(
                              'Choose Class & Board/Exam for personalized AI quizzes and cloud workspace sync.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.mutedInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (profile.isLoggedIn) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF86EFAC)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_user, color: AppTheme.success),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Signed in as ${profile.name} (${profile.role} · ${profile.studentClass} · ${profile.boardOrExam})',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              await widget.state.logoutToGuest();
                              if (!context.mounted) return;
                              if (widget.embedded) {
                                widget.onDone?.call(null);
                              } else {
                                Navigator.of(context).pop();
                              }
                            },
                            child: const Text('Sign Out'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  SegmentedButton<bool>(
                    segments: const <ButtonSegment<bool>>[
                      ButtonSegment<bool>(
                        value: false,
                        icon: Icon(Icons.login),
                        label: Text('Sign In'),
                      ),
                      ButtonSegment<bool>(
                        value: true,
                        icon: Icon(Icons.person_add_outlined),
                        label: Text('Sign Up'),
                      ),
                    ],
                    selected: <bool>{_isSignUp},
                    onSelectionChanged: (sel) => setState(() {
                      _isSignUp = sel.first;
                      _serverError = null;
                      _submittedOnce = false;
                    }),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.school_outlined, size: 16, color: AppTheme.deepOrange),
                        label: const Text('1-Click Fill Student (JEE)', style: TextStyle(fontSize: 12)),
                        onPressed: () => _fillDemo(role: 'Student'),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.family_restroom_outlined, size: 16, color: AppTheme.deepOrange),
                        label: const Text('1-Click Fill Parent', style: TextStyle(fontSize: 12)),
                        onPressed: () => _fillDemo(role: 'Parent'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AutofillGroup(
                    child: Form(
                      key: _formKey,
                      autovalidateMode: _submittedOnce
                          ? AutovalidateMode.onUserInteraction
                          : AutovalidateMode.disabled,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_isSignUp) ...[
                            TextFormField(
                              controller: _nameCtrl,
                              textInputAction: TextInputAction.next,
                              autofillHints: const <String>[AutofillHints.name],
                              decoration: const InputDecoration(
                                labelText: 'Full Name',
                                hintText: 'e.g. Aarav Sharma',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (v) {
                                if (!_isSignUp) return null;
                                if (v == null || v.trim().length < 2) {
                                  return 'Enter your full name (min 2 chars).';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              value: _role,
                              decoration: const InputDecoration(
                                labelText: 'Account Role',
                                prefixIcon: Icon(Icons.badge_outlined),
                              ),
                              items: const <DropdownMenuItem<String>>[
                                DropdownMenuItem(value: 'Student', child: Text('Student')),
                                DropdownMenuItem(value: 'Parent', child: Text('Parent / Mentor')),
                              ],
                              onChanged: (v) {
                                if (v != null) setState(() => _role = v);
                              },
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              value: _studentClass,
                              decoration: const InputDecoration(
                                labelText: 'Select Class / Grade',
                                prefixIcon: Icon(Icons.school_outlined),
                              ),
                              items: kStudentClasses
                                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _studentClass = v);
                              },
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              value: _boardOrExam,
                              decoration: const InputDecoration(
                                labelText: 'Board / Entrance Exam',
                                prefixIcon: Icon(Icons.track_changes_outlined),
                              ),
                              items: kBoardsAndExams
                                  .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _boardOrExam = v);
                              },
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextFormField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autocorrect: false,
                            enableSuggestions: false,
                            autofillHints: const <String>[
                              AutofillHints.email,
                              AutofillHints.username,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Email Address',
                              hintText: 'student@example.com',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: (v) {
                              final s = (v ?? '').trim();
                              if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(s)) {
                                return 'Enter a valid email address.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _passwordCtrl,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            autofillHints: _isSignUp
                                ? const <String>[AutofillHints.newPassword]
                                : const <String>[AutofillHints.password],
                            onChanged: (_) => setState(() {}),
                            onFieldSubmitted: (_) => _submit(),
                            decoration: InputDecoration(
                              labelText: 'Password (min 6 characters)',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                            validator: (v) {
                              if ((v ?? '').length < 6) {
                                return 'Password must be at least 6 characters.';
                              }
                              return null;
                            },
                          ),
                          if (_isSignUp) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: strength.score,
                                      minHeight: 6,
                                      backgroundColor: AppTheme.softPeach,
                                      color: strength.color,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  strength.label,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: strength.color,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (_serverError != null) ...[
                            const SizedBox(height: 12),
                            Semantics(
                              liveRegion: true,
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppTheme.danger),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.error_outline,
                                      color: AppTheme.danger,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _serverError!,
                                        style: const TextStyle(
                                          color: AppTheme.danger,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: _submitting ? null : _submit,
                            child: _submitting
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppTheme.white,
                                    ),
                                  )
                                : Text(
                                    _isSignUp
                                        ? 'Create Account & Start Studying'
                                        : 'Sign In to StudySprint',
                                  ),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () {
                              if (widget.onDone != null) {
                                widget.onDone!.call(null);
                              } else {
                                Navigator.of(context).pop();
                              }
                            },
                            icon: const Icon(Icons.explore_outlined),
                            label: const Text(
                              'Continue as Guest / Demo (No Login Needed)',
                            ),
                          ),
                          if (FocusGuardPlatform.isWebPlatform) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.softPeach,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppTheme.warmBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text(
                                    'Want to block Instagram & mobile apps on Android?',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12.5,
                                      color: AppTheme.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  OutlinedButton.icon(
                                    onPressed: FocusGuardPlatform.downloadAndroidApk,
                                    icon: const Icon(Icons.android, color: AppTheme.success),
                                    label: const Text('Download Android App (.apk) — Click Here'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.embedded) {
      return cardContent;
    }

    return Scaffold(
      backgroundColor: AppTheme.canvasBg,
      appBar: AppBar(
        title: const Text('Account · Sign In & Sign Up'),
      ),
      body: cardContent,
    );
  }
}
