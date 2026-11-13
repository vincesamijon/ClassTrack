import 'package:flutter/material.dart';

import '../services/account_email_service.dart';
import '../services/auth_service.dart';
import '../widgets/theme_mode_scope.dart';
import '../widgets/workspace_palette.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _email = TextEditingController();
  final _firstName = TextEditingController();
  final _middleName = TextEditingController();
  final _lastName = TextEditingController();
  final _nickname = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _auth = AuthService();
  final _accountEmails = AccountEmailService();
  final _emailFocusNode = FocusNode();
  List<String> _knownEmails = [];
  bool _createMode = false;
  bool _loading = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  String? _error;
  String? _message;

  @override
  void initState() {
    super.initState();
    _loadKnownEmails();
  }

  Future<void> _loadKnownEmails() async {
    final emails = await _accountEmails.loadEmails();
    if (mounted) setState(() => _knownEmails = emails);
  }

  void _toggleMode() {
    setState(() {
      _createMode = !_createMode;
      _error = null;
      _message = null;
      _password.clear();
      _confirmPassword.clear();
    });
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    if (email.isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Enter your email and password.');
      return;
    }
    if (_createMode &&
        (_firstName.text.trim().isEmpty ||
            _lastName.text.trim().isEmpty ||
            _nickname.text.trim().isEmpty)) {
      setState(
        () => _error = 'Enter your first name, last name, and school nickname.',
      );
      return;
    }
    if (_createMode && _password.text != _confirmPassword.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    if (_createMode && _password.text.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _message = null;
    });
    try {
      if (_createMode) {
        final firstName = _firstName.text.trim();
        final middleName = _middleName.text.trim();
        final lastName = _lastName.text.trim();
        await _auth.signUp(
          email,
          _password.text,
          metadata: {
            'first_name': firstName,
            'middle_name': middleName,
            'last_name': lastName,
            'full_name': [
              firstName,
              middleName,
              lastName,
            ].where((part) => part.isNotEmpty).join(' '),
            'preferred_nickname': _nickname.text.trim(),
          },
        );
        if (!mounted) return;
        setState(() {
          _password.clear();
          _confirmPassword.clear();
          _message =
              'Check $email and open the confirmation link before signing in.';
        });
      } else {
        await _auth.signIn(email, _password.text);
        await _accountEmails.rememberEmail(email);
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _firstName.dispose();
    _middleName.dispose();
    _lastName.dispose();
    _nickname.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = WorkspacePalette(ThemeModeScope.of(context).seedColor);
    return Scaffold(
      backgroundColor: palette.backgroundDeep,
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _AuroraPainter(palette))),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 500;
                final narrow = constraints.maxWidth < 360;
                final horizontalPadding = (constraints.maxWidth * 0.06)
                    .clamp(16.0, compact ? 24.0 : 42.0)
                    .toDouble();
                final verticalPadding = (constraints.maxHeight * 0.06)
                    .clamp(24.0, 48.0)
                    .toDouble();
                final cardPadding = narrow ? 18.0 : (compact ? 24.0 : 44.0);
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: verticalPadding,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - verticalPadding * 2)
                          .clamp(0.0, double.infinity),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 500),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _BrandHeader(compact: narrow),
                            SizedBox(height: compact ? 34 : 40),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(cardPadding),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(34),
                                border: Border.all(
                                  color: palette.outline.withValues(alpha: 0.72),
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: palette.accentBright.withValues(
                                      alpha: 0.35,
                                    ),
                                    blurRadius: 24,
                                    spreadRadius: -10,
                                  ),
                                  BoxShadow(
                                    color: palette.backgroundDeep.withValues(
                                      alpha: 0.6,
                                    ),
                                    blurRadius: 38,
                                    offset: Offset(0, 18),
                                  ),
                                ],
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    palette.accentDeep.withValues(alpha: 0.44),
                                    palette.accent.withValues(alpha: 0.22),
                                    palette.backgroundDeep.withValues(
                                      alpha: 0.72,
                                    ),
                                  ],
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 250),
                                    child: Column(
                                      key: ValueKey(_createMode),
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _createMode
                                              ? 'Create your account'
                                              : 'Welcome back',
                                          style: theme.textTheme.headlineMedium
                                              ?.copyWith(
                                                color: const Color(0xfff2fbff),
                                                fontSize: narrow
                                                    ? 30
                                                    : (compact ? 34 : 38),
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: -1,
                                              ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          _createMode
                                              ? 'Set up your instructor workspace.'
                                              : 'Your courses, students, and attendance\nin one place.',
                                          style: theme.textTheme.bodyLarge
                                              ?.copyWith(
                                                color: palette.muted,
                                                height: 1.4,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: compact ? 28 : 36),
                                  AnimatedSize(
                                    duration: const Duration(milliseconds: 250),
                                    child: _createMode
                                        ? Column(
                                            children: [
                                              TextField(
                                                controller: _firstName,
                                                textCapitalization:
                                                    TextCapitalization.words,
                                                style: const TextStyle(
                                                  color: Color(0xffeffbff),
                                                ),
                                                decoration: _glassInput(
                                                  'First name',
                                                  Icons.person_outline,
                                                  palette,
                                                ),
                                              ),
                                              const SizedBox(height: 14),
                                              TextField(
                                                controller: _middleName,
                                                textCapitalization:
                                                    TextCapitalization.words,
                                                style: const TextStyle(
                                                  color: Color(0xffeffbff),
                                                ),
                                                decoration: _glassInput(
                                                  'Middle name (optional)',
                                                  Icons.person_outline,
                                                  palette,
                                                ),
                                              ),
                                              const SizedBox(height: 14),
                                              TextField(
                                                controller: _lastName,
                                                textCapitalization:
                                                    TextCapitalization.words,
                                                style: const TextStyle(
                                                  color: Color(0xffeffbff),
                                                ),
                                                decoration: _glassInput(
                                                  'Last name',
                                                  Icons.person_outline,
                                                  palette,
                                                ),
                                              ),
                                              const SizedBox(height: 14),
                                              TextField(
                                                controller: _nickname,
                                                textCapitalization:
                                                    TextCapitalization.words,
                                                style: const TextStyle(
                                                  color: Color(0xffeffbff),
                                                ),
                                                decoration: _glassInput(
                                                  'Preferred school nickname',
                                                  Icons.badge_outlined,
                                                  palette,
                                                ),
                                              ),
                                              const SizedBox(height: 14),
                                            ],
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  _EmailField(
                                    controller: _email,
                                    focusNode: _emailFocusNode,
                                    knownEmails: _knownEmails,
                                    palette: palette,
                                  ),
                                  const SizedBox(height: 14),
                                  TextField(
                                    controller: _password,
                                    obscureText: !_showPassword,
                                    autofillHints: const [
                                      AutofillHints.password,
                                    ],
                                    style: const TextStyle(
                                      color: Color(0xffeffbff),
                                    ),
                                    decoration:
                                        _glassInput(
                                          'Password',
                                          Icons.lock_outline,
                                          palette,
                                        ).copyWith(
                                          helperText: _createMode
                                              ? 'At least 6 characters'
                                              : null,
                                          helperStyle: TextStyle(
                                            color: palette.muted,
                                          ),
                                          suffixIcon: IconButton(
                                            tooltip: _showPassword
                                                ? 'Hide password'
                                                : 'Show password',
                                            onPressed: () => setState(
                                              () => _showPassword =
                                                  !_showPassword,
                                            ),
                                            color: const Color(0xffe6fbff),
                                            icon: Icon(
                                              _showPassword
                                                  ? Icons
                                                        .visibility_off_outlined
                                                  : Icons.visibility_outlined,
                                            ),
                                          ),
                                        ),
                                  ),
                                  AnimatedSize(
                                    duration: const Duration(milliseconds: 250),
                                    child: _createMode
                                        ? Padding(
                                            padding: const EdgeInsets.only(
                                              top: 14,
                                            ),
                                            child: TextField(
                                              controller: _confirmPassword,
                                              obscureText:
                                                  !_showConfirmPassword,
                                              style: const TextStyle(
                                                color: Color(0xffeffbff),
                                              ),
                                              decoration:
                                                  _glassInput(
                                                    'Confirm password',
                                                    Icons.lock_reset_outlined,
                                                    palette,
                                                  ).copyWith(
                                                    suffixIcon: IconButton(
                                                      tooltip:
                                                          _showConfirmPassword
                                                          ? 'Hide password'
                                                          : 'Show password',
                                                      onPressed: () => setState(
                                                        () => _showConfirmPassword =
                                                            !_showConfirmPassword,
                                                      ),
                                                      color: const Color(
                                                        0xffe6fbff,
                                                      ),
                                                      icon: Icon(
                                                        _showConfirmPassword
                                                            ? Icons
                                                                  .visibility_off_outlined
                                                            : Icons
                                                                  .visibility_outlined,
                                                      ),
                                                    ),
                                                  ),
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  if (_error != null) ...[
                                    const SizedBox(height: 12),
                                    Text(
                                      _error!,
                                      style: const TextStyle(
                                        color: Color(0xffffb4ab),
                                      ),
                                    ),
                                  ],
                                  if (_message != null) ...[
                                    const SizedBox(height: 12),
                                    Text(
                                      _message!,
                                      style: TextStyle(
                                        color: palette.accentBright,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 24),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 58,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            palette.accent,
                                            palette.accentDeep,
                                            palette.accentBright,
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(40),
                                        boxShadow: [
                                          BoxShadow(
                                            color: palette.accentBright
                                                .withValues(alpha: 0.6),
                                            blurRadius: 18,
                                            spreadRadius: -5,
                                          ),
                                        ],
                                      ),
                                      child: FilledButton.icon(
                                        onPressed: _loading ? null : _submit,
                                        style: FilledButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          disabledBackgroundColor:
                                              Colors.transparent,
                                          foregroundColor: Colors.white,
                                          shape: const StadiumBorder(),
                                          textStyle: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        icon: Icon(
                                          _createMode
                                              ? Icons.person_add_alt_1
                                              : Icons.login,
                                        ),
                                        label: _loading
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: Colors.white,
                                                    ),
                                              )
                                            : Text(
                                                _createMode
                                                    ? 'Create account'
                                                    : 'Sign in',
                                              ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Divider(
                                          color: palette.outline.withValues(
                                            alpha: 0.4,
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        child: Text(
                                          'or',
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: palette.muted,
                                              ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Divider(
                                          color: palette.outline.withValues(
                                            alpha: 0.4,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Center(
                                    child: TextButton(
                                      onPressed: _loading ? null : _toggleMode,
                                      style: TextButton.styleFrom(
                                        foregroundColor: palette.accentBright,
                                      ),
                                      child: Text(
                                        _createMode
                                            ? 'Already have an account? Sign in'
                                            : 'Create an instructor account',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Center(
                                    child: Text(
                                      'John Vince Samijon & Brianna Mae Biloy',
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: palette.muted.withValues(
                                              alpha: 0.72,
                                            ),
                                            fontSize: 12,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration _glassInput(
  String label,
  IconData icon,
  WorkspacePalette palette,
) {
  return InputDecoration(
    labelText: label,
    labelStyle: TextStyle(color: palette.muted),
    prefixIcon: Icon(icon, color: const Color(0xffe1faff)),
    filled: true,
    fillColor: palette.glassFill,
    contentPadding: const EdgeInsets.symmetric(vertical: 18),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: BorderSide(color: palette.outline.withValues(alpha: 0.4)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: BorderSide(color: palette.outline.withValues(alpha: 0.4)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: BorderSide(color: palette.accentBright, width: 1.5),
    ),
  );
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = WorkspacePalette(ThemeModeScope.of(context).seedColor);
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _BrandMark(size: compact ? 48 : 60),
            SizedBox(width: compact ? 12 : 18),
            Text(
              'ClassTrack',
              style: TextStyle(
                color: Color(0xfff0fbff),
                fontSize: compact ? 24 : 28,
                fontWeight: FontWeight.w700,
                height: 1.02,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'S T U D E N T   R E C O R D   A P P L I C A T I O N',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: palette.accentBright,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Icon(Icons.school_rounded, color: Colors.white, size: size * 0.52),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  const _AuroraPainter(this.palette);

  final WorkspacePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            palette.background,
            palette.backgroundDeep,
            palette.background,
          ],
        ).createShader(bounds),
    );

    final glowPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 38);
    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.18),
      size.width * 0.28,
      glowPaint..color = palette.backgroundGlow,
    );
    canvas.drawCircle(
      Offset(size.width * 0.08, size.height * 0.78),
      size.width * 0.32,
      glowPaint..color = palette.backgroundGlow,
    );

    _drawWave(
      canvas,
      size,
      [
        Offset(-size.width * 0.1, size.height * 0.22),
        Offset(size.width * 0.2, size.height * 0.11),
        Offset(size.width * 0.31, -size.height * 0.02),
        Offset(size.width * 0.56, -size.height * 0.05),
      ],
      palette.accentBright,
      42,
    );
    _drawWave(
      canvas,
      size,
      [
        Offset(size.width * 1.08, size.height * 0.25),
        Offset(size.width * 0.77, size.height * 0.31),
        Offset(size.width * 0.83, size.height * 0.58),
        Offset(size.width * 1.08, size.height * 0.63),
      ],
      palette.accent,
      54,
    );
    _drawWave(
      canvas,
      size,
      [
        Offset(-size.width * 0.1, size.height * 0.62),
        Offset(size.width * 0.21, size.height * 0.52),
        Offset(size.width * 0.32, size.height * 0.88),
        Offset(size.width * 0.08, size.height * 1.08),
      ],
      palette.accentBright,
      64,
    );
    _drawWave(
      canvas,
      size,
      [
        Offset(size.width * 1.08, size.height * 0.78),
        Offset(size.width * 0.71, size.height * 0.83),
        Offset(size.width * 0.6, size.height * 0.95),
        Offset(size.width * 0.55, size.height * 1.08),
      ],
      palette.accent,
      58,
    );

    _drawOrb(canvas, Offset(size.width * 0.1, size.height * 0.25), 27);
    _drawOrb(canvas, Offset(size.width * 0.91, size.height * 0.69), 24);
  }

  void _drawWave(
    Canvas canvas,
    Size size,
    List<Offset> points,
    Color color,
    double strokeWidth,
  ) {
    final path = Path()
      ..moveTo(points[0].dx, points[0].dy)
      ..cubicTo(
        points[1].dx,
        points[1].dy,
        points[2].dx,
        points[2].dy,
        points[3].dx,
        points[3].dy,
      );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.13)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            color.withValues(alpha: 0),
            color.withValues(alpha: 0.9),
            palette.accentBright.withValues(alpha: 0.75),
            color.withValues(alpha: 0.05),
          ],
        ).createShader(Offset.zero & size),
    );
  }

  void _drawOrb(Canvas canvas, Offset center, double radius) {
    final bounds = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(-0.4, -0.5),
          colors: [
            palette.accentBright,
            palette.accentDeep,
            palette.backgroundDeep,
          ],
        ).createShader(bounds),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = palette.accentBright.withValues(alpha: 0.75),
    );
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter oldDelegate) =>
      palette.accent != oldDelegate.palette.accent;
}

class _EmailField extends StatelessWidget {
  const _EmailField({
    required this.controller,
    required this.focusNode,
    required this.knownEmails,
    required this.palette,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final List<String> knownEmails;
  final WorkspacePalette palette;

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<String>(
      textEditingController: controller,
      focusNode: focusNode,
      optionsBuilder: (value) {
        final query = value.text.trim().toLowerCase();
        return knownEmails.where(
          (email) => query.isEmpty || email.contains(query),
        );
      },
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 4,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: ListView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: options.length,
              itemBuilder: (context, index) {
                final email = options.elementAt(index);
                return ListTile(
                  leading: const Icon(Icons.account_circle_outlined),
                  title: Text(email),
                  onTap: () => onSelected(email),
                );
              },
            ),
          ),
        ),
      ),
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
          TextField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.username, AutofillHints.email],
            style: const TextStyle(color: Color(0xffeffbff)),
            decoration: _glassInput(
              'Email address',
              Icons.email_outlined,
              palette,
            ),
          ),
    );
  }
}
