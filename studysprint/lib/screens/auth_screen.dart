import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../services/focus_guard.dart';
import '../state/study_state.dart';
import '../widgets/profile_setup_sheet.dart';
import '../widgets/rega_mascot.dart';

/// Regain-inspired Nocturnal Aurora Login & Sign-Up Screen.
/// Features starry mountain aurora backdrop, Rega buddy mascot, Exam Marquee,
/// instant Demo Fill, Guest Demo entry, and 1-click Android APK download.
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

  static const List<String> _examMarquee = <String>[
    'JEE',
    'NEET',
    'CBSE',
    'ICSE',
    'CUET',
    'Boards',
    'UPSC',
  ];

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
        label: 'Enter at least 6 characters',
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
      3 => (label: 'Good', score: 0.80, color: AppTheme.regainLime),
      _ => (label: 'Strong', score: 1.0, color: AppTheme.regainLimeBright),
    };
  }

  void _fillDemoCredentials({required String role}) {
    setState(() {
      _role = role;
      _nameCtrl.text = role == 'Parent' ? 'Anita Sharma (Parent)' : 'Aarav Sharma';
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

    final bodyContent = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Regain-style Floating Glass Navigation Pill Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceDark.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.lineBorder),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const RegaMascot(pose: RegaPose.studying, size: 30),
                        const SizedBox(width: 8),
                        const Flexible(
                          child: Text(
                            'StudySprint · Regain Buddy',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: AppTheme.crispWhite,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.mossyTint,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppTheme.limeBorder),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_rounded, size: 14, color: AppTheme.starGold),
                          SizedBox(width: 3),
                          Text(
                            '4.7 Focus',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.regainLime,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 18),

            // Hero Header with Rega Mascot & Exam Marquee
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.forestDark.withValues(alpha: 0.72),
                    AppTheme.cardDark,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.limeBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const RegaMascot(
                        pose: RegaPose.hero,
                        size: 72,
                        semanticLabel: 'Rega Study Buddy Mascot',
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.mossyTint,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AppTheme.limeBorder),
                              ),
                              child: const Text(
                                'MINDFUL FOCUS · APP BLOCKER',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                  color: AppTheme.regainLime,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Account · Sign In & Sign Up',
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.crispWhite,
                                height: 1.15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Stay focused with Pomodoro blocks, YouTube Study Mode, AI quizzes & Instagram screen-time shield.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppTheme.mutedGray,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _examMarquee
                        .map(
                          (tag) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceDark,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppTheme.lineBorder),
                            ),
                            child: Text(
                              tag,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.crispWhite,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  if (profile.isLoggedIn) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.mossyTint,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.limeBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_user, color: AppTheme.regainLime, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Signed in as ${profile.name} (${profile.role})',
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
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Mode Toggle + Regain Auth Form Card
            Card(
              color: AppTheme.surfaceDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: const BorderSide(color: AppTheme.lineBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          icon: Icon(Icons.login_rounded, size: 17),
                          label: Text('Sign In'),
                        ),
                        ButtonSegment(
                          value: true,
                          icon: Icon(Icons.person_add_outlined, size: 17),
                          label: Text('Sign Up'),
                        ),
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
                    const SizedBox(height: 14),

                    if (_isSignUp) ...[
                      const Text(
                        'I am signing up as',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          ChoiceChip(
                            label: const Text('Student'),
                            avatar: const Icon(Icons.school_outlined,
                                size: 16, color: AppTheme.regainLime),
                            selected: _role == 'Student',
                            onSelected: (_) => setState(() => _role = 'Student'),
                          ),
                          ChoiceChip(
                            label: const Text('Parent'),
                            avatar: const Icon(Icons.family_restroom_outlined,
                                size: 16, color: AppTheme.regainLime),
                            selected: _role == 'Parent',
                            onSelected: (_) => setState(() => _role = 'Parent'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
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
                            TextFormField(
                              controller: _nameCtrl,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Full Name',
                                hintText: 'e.g. Aarav Sharma',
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
                              hintText: 'Minimum 6 characters',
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
                                      minHeight: 6,
                                      backgroundColor: AppTheme.surfaceHigh,
                                      color: strength.color,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  strength.label,
                                  style: TextStyle(
                                    fontSize: 12,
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
                    const SizedBox(height: 14),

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

                    FilledButton.icon(
                      onPressed: _submitting ? null : _submit,
                      icon: _submitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppTheme.ctaInk,
                              ),
                            )
                          : Icon(_isSignUp ? Icons.rocket_launch_outlined : Icons.login_rounded),
                      label: Text(
                        _submitting
                            ? 'Please wait...'
                            : _isSignUp
                                ? 'Create Account & Start Studying'
                                : 'Sign In & Sync Progress',
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        if (widget.onDone != null) {
                          widget.onDone!(null);
                        } else if (!widget.embedded && Navigator.of(context).canPop()) {
                          Navigator.of(context).pop(null);
                        }
                      },
                      icon: const Icon(Icons.explore_outlined),
                      label: const Text('Continue as Guest / Demo (No Login Needed)'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Demo Quick Fill + Download Android APK Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardDark,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.lineBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '1-Click Demo Credentials (Judges & Testing)',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _fillDemoCredentials(role: 'Student'),
                        icon: const Icon(Icons.school_outlined, size: 17),
                        label: const Text('Fill Student Demo'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _fillDemoCredentials(role: 'Parent'),
                        icon: const Icon(Icons.family_restroom_outlined, size: 17),
                        label: const Text('Fill Parent Demo'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.mossyTint,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.limeBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.android_rounded, color: AppTheme.regainLime),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Want Real Instagram & Shorts App Blocking?',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                  color: AppTheme.crispWhite,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Browsers cannot force-close Android apps. Download the StudySprint APK and enable Accessibility Service in Settings.',
                          style: TextStyle(fontSize: 12, color: AppTheme.mutedGray),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.crispWhite,
                            foregroundColor: AppTheme.ctaInk,
                          ),
                          onPressed: () {
                            FocusGuardPlatform.downloadAndroidApk();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Downloading StudySprint.apk — install & enable Accessibility Service in Focus -> App Shield.',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.download_rounded),
                          label: const Text('Download Android App (.apk)'),
                        ),
                      ],
                    ),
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
      return AuroraMountainBackdrop(child: bodyContent);
    }

    return Scaffold(
      backgroundColor: AppTheme.canvasBlack,
      body: AuroraMountainBackdrop(
        child: SafeArea(child: bodyContent),
      ),
    );
  }
}
