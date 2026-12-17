import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../services/focus_guard.dart';
import '../state/study_state.dart';
import '../widgets/brand_logo.dart';
import '../widgets/profile_setup_sheet.dart';

/// Clean, calm StudySprint sign-in and onboarding screen.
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
  String? _avatarData;

  @override
  void initState() {
    super.initState();
    _isSignUp = widget.initialSignUp;
    final p = widget.state.data.profile;
    _nameCtrl = TextEditingController(
      text: p.name.contains('(Sample)') ? '' : p.name,
    );
    _emailCtrl = TextEditingController(text: p.email);
    _passwordCtrl = TextEditingController();
    _role = p.role == 'Parent' ? 'Parent' : 'Student';
    _studentClass =
        kStudentClasses.contains(p.studentClass) ? p.studentClass : 'Class 12';
    _boardOrExam = kBoardsAndExams.contains(p.boardOrExam)
        ? p.boardOrExam
        : 'JEE (Main & Adv)';
    _avatarData = p.avatarData;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  ({String label, double score, Color color}) _passwordStrength(String pwd) {
    if (pwd.isEmpty || pwd.length < 6) {
      return (
        label: 'At least 6 characters',
        score: 0.0,
        color: AppTheme.mutedGray,
      );
    }
    var points = 1;
    if (pwd.length >= 8) points++;
    if (RegExp(r'[0-9]').hasMatch(pwd)) points++;
    if (RegExp(r'[A-Z!@#\$%^&*(),.?":{}|<>]').hasMatch(pwd)) points++;
    return switch (points) {
      1 => (label: 'Weak', score: 0.25, color: AppTheme.danger),
      2 => (label: 'Fair', score: 0.55, color: AppTheme.warning),
      3 => (label: 'Good', score: 0.80, color: AppTheme.brandLime),
      _ => (label: 'Strong', score: 1.0, color: AppTheme.brandLimeBright),
    };
  }

  void _fillDemoCredentials({required String role}) {
    setState(() {
      _role = role;
      _nameCtrl.text = role == 'Parent' ? 'Anita Sharma' : 'Aarav Sharma';
      _emailCtrl.text =
          role == 'Parent' ? 'parent.demo@studysprint.app' : 'aarav.jee@studysprint.app';
      _passwordCtrl.text = 'Study@2026';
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
        avatarData: _avatarData,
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
              'Welcome back, ${widget.state.data.profile.name}',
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

    final bodyContent = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Clean Human Brand Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const StudySprintLogo(
                          size: 48,
                          semanticLabel: 'StudySprint Logo',
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'StudySprint',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.crispWhite,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              Text(
                                'Account · Sign In & Sign Up',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.mutedGray,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (profile.isLoggedIn) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.mossyTint,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.limeBorder),
                        ),
                        child: Row(
                          children: [
                            UserAvatar(
                              name: profile.name,
                              avatarData: profile.avatarData,
                              size: 36,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${profile.name} · ${profile.role}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.crispWhite,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () async {
                                await widget.state.logoutToGuest();
                                if (mounted) setState(() {});
                              },
                              child: const Text('Log Out'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      AvatarPickerRow(
                        name: profile.name,
                        avatarData: profile.avatarData,
                        onChanged: (next) async {
                          await widget.state.setAvatarData(next);
                          if (mounted) setState(() => _avatarData = next);
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Sign In / Sign Up Form Card
              Card(
                color: AppTheme.surfaceDark,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                  side: const BorderSide(color: AppTheme.lineBorder),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: false, label: Text('Sign In')),
                          ButtonSegment(value: true, label: Text('Sign Up')),
                        ],
                        selected: <bool>{_isSignUp},
                        onSelectionChanged: (v) {
                          setState(() {
                            _isSignUp = v.first;
                            _serverError = null;
                            _submittedOnce = false;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      if (_isSignUp) ...[
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            ChoiceChip(
                              label: const Text('Student'),
                              avatar: const Icon(Icons.school_outlined,
                                  size: 16, color: AppTheme.brandLime),
                              selected: _role == 'Student',
                              onSelected: (_) => setState(() => _role = 'Student'),
                            ),
                            ChoiceChip(
                              label: const Text('Parent'),
                              avatar: const Icon(Icons.family_restroom_outlined,
                                  size: 16, color: AppTheme.brandLime),
                              selected: _role == 'Parent',
                              onSelected: (_) => setState(() => _role = 'Parent'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                      ],

                      Form(
                        key: _formKey,
                        autovalidateMode: _submittedOnce
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_isSignUp) ...[
                              AvatarPickerRow(
                                name: _nameCtrl.text.isEmpty ? 'S' : _nameCtrl.text,
                                avatarData: _avatarData,
                                onChanged: (next) => setState(() => _avatarData = next),
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _nameCtrl,
                                textInputAction: TextInputAction.next,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'Full Name',
                                  hintText: 'Aarav Sharma',
                                  prefixIcon: Icon(Icons.badge_outlined),
                                ),
                                validator: (val) => (val == null || val.trim().length < 2)
                                    ? 'Enter at least 2 characters'
                                    : null,
                              ),
                              const SizedBox(height: 12),
                            ],
                            TextFormField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Email Address',
                                hintText: 'you@example.com',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: (val) {
                                final v = val?.trim() ?? '';
                                if (v.isEmpty || !v.contains('@') || !v.contains('.')) {
                                  return 'Enter a valid email address';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _passwordCtrl,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              onChanged: (_) => setState(() {}),
                              onFieldSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                                  onPressed: () =>
                                      setState(() => _obscurePassword = !_obscurePassword),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (val) => (val == null || val.length < 6)
                                  ? 'Password must be at least 6 characters'
                                  : null,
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
                                        minHeight: 5,
                                        backgroundColor: AppTheme.surfaceHigh,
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
                              const SizedBox(height: 14),
                              DropdownButtonFormField<String>(
                                value: _studentClass,
                                dropdownColor: AppTheme.surfaceHigh,
                                decoration: const InputDecoration(
                                  labelText: 'Select Class / Grade',
                                  prefixIcon: Icon(Icons.class_outlined),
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
                                dropdownColor: AppTheme.surfaceHigh,
                                decoration: const InputDecoration(
                                  labelText: 'Select Board / Entrance Exam',
                                  prefixIcon: Icon(Icons.menu_book_outlined),
                                ),
                                items: kBoardsAndExams
                                    .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _boardOrExam = v);
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (_serverError != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2B1215),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.danger),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline, color: AppTheme.danger, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _serverError!,
                                  style: const TextStyle(
                                    color: AppTheme.crispWhite,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      FilledButton(
                        onPressed: _submitting ? null : _submit,
                        child: Text(
                          _submitting
                              ? 'Please wait...'
                              : _isSignUp
                                  ? 'Create Account & Start Studying'
                                  : 'Sign In',
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () {
                          if (widget.onDone != null) {
                            widget.onDone!(null);
                          } else if (!widget.embedded && Navigator.of(context).canPop()) {
                            Navigator.of(context).pop(null);
                          }
                        },
                        child: const Text('Continue as Guest / Demo (No Login Needed)'),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        alignment: WrapAlignment.center,
                        children: [
                          const Text(
                            'Try demo account:',
                            style: TextStyle(fontSize: 12, color: AppTheme.mutedGray),
                          ),
                          TextButton(
                            onPressed: () => _fillDemoCredentials(role: 'Student'),
                            child: const Text('Student'),
                          ),
                          TextButton(
                            onPressed: () => _fillDemoCredentials(role: 'Parent'),
                            child: const Text('Parent'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              ),
              const SizedBox(height: 12),

              // Compact Android App Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.lineBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.android_rounded, color: AppTheme.brandLime, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'StudySprint for Android',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        FocusGuardPlatform.downloadAndroidApk();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Downloading StudySprint.apk...')),
                        );
                      },
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text('Download Android App (.apk)'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (widget.embedded) {
      return FocusBackdrop(child: bodyContent);
    }

    return Scaffold(
      backgroundColor: AppTheme.canvasBlack,
      body: FocusBackdrop(
        child: SafeArea(child: bodyContent),
      ),
    );
  }
}
