import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../state/study_state.dart';
import '../widgets/profile_setup_sheet.dart';

/// Dedicated Sign In / Sign Up screen with Class & Board/Exam onboarding,
/// Role switch (Student / Parent), accessible password toggle, and Guest demo entry.
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.state,
    this.initialSignUp = false,
  });

  final StudyState state;
  final bool initialSignUp;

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

    Navigator.of(context).pop(widget.state.data.profile.role);
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.state.data.profile;

    return Scaffold(
      backgroundColor: AppTheme.canvasBg,
      appBar: AppBar(
        title: const Text('Account · Sign In & Sign Up'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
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
                                    : 'Welcome Back to StudySprint',
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const Text(
                                'Pick your Class & Board/Exam so AI generates syllabus-exact quizzes.',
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
                                if (context.mounted) Navigator.of(context).pop();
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
                    const SizedBox(height: 16),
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
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.explore_outlined),
                              label: const Text(
                                'Continue as Guest / Demo (No Login Needed)',
                              ),
                            ),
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
      ),
    );
  }
}
