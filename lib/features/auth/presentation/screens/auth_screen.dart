import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grit/shared/providers/auth_provider.dart';
import 'package:grit/src/theme/grit_colors.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen>
    with SingleTickerProviderStateMixin {
  bool _isSignIn = true;
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailFocus = FocusNode();
  final _nameFocus = FocusNode();

  late final AnimationController _animController;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _fade = CurvedAnimation(parent: _animController, curve: Curves.easeInOut);
    _animController.value = 1.0;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _emailFocus.dispose();
    _nameFocus.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    _animController.reverse().then((_) {
      setState(() => _isSignIn = !_isSignIn);
      _animController.forward();
    });
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    ref.read(authNotifierProvider).completeAuth();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.bg,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.opaque,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
            child: FadeTransition(
              opacity: _fade,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Logo(),
                  const SizedBox(height: 28),
                  _Headline(isSignIn: _isSignIn),
                  const SizedBox(height: 24),
                  if (!_isSignIn) ...[
                    _FieldLabel('Name'),
                    const SizedBox(height: 6),
                    _TextField(
                      controller: _nameController,
                      focusNode: _nameFocus,
                      placeholder: 'Your name',
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => _emailFocus.requestFocus(),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _FieldLabel('Email'),
                  const SizedBox(height: 6),
                  _TextField(
                    controller: _emailController,
                    focusNode: _emailFocus,
                    placeholder: 'name@example.com',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 16),
                  _PrimaryButton(
                    label: _isSignIn ? 'Continue' : 'Get started',
                    onTap: _submit,
                  ),
                  const SizedBox(height: 22),
                  _Divider(),
                  const SizedBox(height: 16),
                  _SocialButton(
                    label: 'Continue with Apple',
                    icon: _AppleIcon(),
                    onTap: _submit,
                  ),
                  const SizedBox(height: 8),
                  _SocialButton(
                    label: 'Continue with Google',
                    icon: const _GoogleIcon(),
                    onTap: _submit,
                  ),
                  const SizedBox(height: 28),
                  _ToggleLink(isSignIn: _isSignIn, onTap: _toggleMode),
                  const SizedBox(height: 16),
                  _TermsFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: GritColors.primary,
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Icon(Icons.bolt, size: 20, color: GritColors.onPrimary),
        ),
        const SizedBox(width: 8),
        Text(
          'GritFlow',
          style: GoogleFonts.manrope(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: GritColors.primary,
            letterSpacing: -0.38,
          ),
        ),
      ],
    );
  }
}

class _Headline extends StatelessWidget {
  final bool isSignIn;
  const _Headline({required this.isSignIn});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          isSignIn ? 'Welcome back' : 'Create account',
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: context.colors.onBg,
            letterSpacing: -0.52,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isSignIn
              ? 'Pick up your streak right where you left off.'
              : 'Start your habit journey today.',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: context.colors.onSurfaceVariant,
      ),
    );
  }
}

class _TextField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String placeholder;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  const _TextField({
    required this.controller,
    required this.focusNode,
    required this.placeholder,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.done,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Focus(
      child: Builder(
        builder: (ctx) {
          final hasFocus = Focus.of(ctx).hasFocus;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasFocus
                    ? GritColors.primary
                    : context.colors.outlineVariant,
                width: hasFocus ? 2 : 1,
              ),
            ),
            child: TextFormField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              onFieldSubmitted: onSubmitted,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: context.colors.onSurface,
              ),
              decoration: InputDecoration(
                hintText: placeholder,
                hintStyle: GoogleFonts.inter(
                  fontSize: 14,
                  color: context.colors.outline,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                border: InputBorder.none,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _PrimaryButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: GritColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: GritColors.onPrimary,
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: context.colors.outlineVariant)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            'Or',
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(child: Container(height: 1, color: context.colors.outlineVariant)),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final VoidCallback onTap;
  const _SocialButton({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.colors.outlineVariant),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: context.colors.onBg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleLink extends StatelessWidget {
  final bool isSignIn;
  final VoidCallback onTap;
  const _ToggleLink({required this.isSignIn, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final prefix = isSignIn ? "New to GritFlow? " : "Already have an account? ";
    final action = isSignIn ? "Create account" : "Sign in";
    return Text.rich(
      TextSpan(
        text: prefix,
        style: GoogleFonts.inter(
          fontSize: 13,
          color: context.colors.onSurfaceVariant,
        ),
        children: [
          TextSpan(
            text: action,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: context.colors.onBg,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()..onTap = onTap,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

class _TermsFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: 'By continuing, you agree to our ',
        style: GoogleFonts.inter(
          fontSize: 11,
          color: context.colors.onSurfaceVariant,
          height: 1.5,
        ),
        children: [
          TextSpan(
            text: 'Terms',
            style: GoogleFonts.inter(
              fontSize: 11,
              color: context.colors.onBg,
              decoration: TextDecoration.underline,
            ),
          ),
          const TextSpan(text: ' and '),
          TextSpan(
            text: 'Privacy',
            style: GoogleFonts.inter(
              fontSize: 11,
              color: context.colors.onBg,
              decoration: TextDecoration.underline,
            ),
          ),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

// ── Social icons ──────────────────────────────────────────────────────────────

class _AppleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 16,
      height: 16,
      child: CustomPaint(painter: _ApplePainter(context.colors.onBg)),
    );
  }
}

class _ApplePainter extends CustomPainter {
  final Color color;
  const _ApplePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(size.width * 0.71, 0)
      ..cubicTo(size.width * 0.71, 0, size.width * 0.76, size.height * 0.10,
          size.width * 0.76, size.height * 0.20)
      ..cubicTo(size.width * 0.76, size.height * 0.30, size.width * 0.68,
          size.height * 0.37, size.width * 0.60, size.height * 0.37)
      ..cubicTo(size.width * 0.52, size.height * 0.37, size.width * 0.50,
          size.height * 0.31, size.width * 0.40, size.height * 0.31)
      ..cubicTo(size.width * 0.30, size.height * 0.31, size.width * 0.24,
          size.height * 0.37, size.width * 0.24, size.height * 0.37)
      ..cubicTo(size.width * 0.10, size.height * 0.52, size.width * 0.10,
          size.height * 0.75, size.width * 0.22, size.height * 0.88)
      ..cubicTo(size.width * 0.30, size.height * 0.96, size.width * 0.40,
          size.height, size.width * 0.48, size.height)
      ..cubicTo(size.width * 0.56, size.height, size.width * 0.60,
          size.height * 0.94, size.width * 0.68, size.height * 0.94)
      ..cubicTo(size.width * 0.76, size.height * 0.94, size.width * 0.80,
          size.height, size.width * 0.88, size.height)
      ..cubicTo(size.width * 0.96, size.height, size.width,
          size.height * 0.94, size.width, size.height * 0.88)
      ..cubicTo(size.width * 0.88, size.height * 0.78, size.width * 0.84,
          size.height * 0.58, size.width * 0.84, size.height * 0.42)
      ..cubicTo(size.width * 0.84, size.height * 0.26, size.width * 0.76,
          size.height * 0.12, size.width * 0.71, 0)
      ..close();
    canvas.drawPath(path, paint);

    // Leaf
    final leaf = Path()
      ..moveTo(size.width * 0.50, size.height * 0.12)
      ..cubicTo(size.width * 0.50, size.height * 0.12, size.width * 0.62,
          0, size.width * 0.76, 0)
      ..cubicTo(size.width * 0.76, size.height * 0.14, size.width * 0.64,
          size.height * 0.25, size.width * 0.50, size.height * 0.25)
      ..close();
    canvas.drawPath(leaf, paint);
  }

  @override
  bool shouldRepaint(_ApplePainter old) => old.color != color;
}

class _GoogleIcon extends StatelessWidget {
  const _GoogleIcon();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 16,
      height: 16,
      child: CustomPaint(painter: _GooglePainter()),
    );
  }
}

class _GooglePainter extends CustomPainter {
  const _GooglePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void draw(Color c, Path p) =>
        canvas.drawPath(p, Paint()..color = c);

    // Blue
    draw(
      const Color(0xFF4285F4),
      Path()
        ..moveTo(w, h * 0.51)
        ..cubicTo(w, h * 0.44, w * 0.94, h * 0.38, w * 0.85, h * 0.38)
        ..lineTo(w * 0.50, h * 0.38)
        ..lineTo(w * 0.50, h * 0.56)
        ..lineTo(w * 0.75, h * 0.56)
        ..cubicTo(w * 0.72, h * 0.64, w * 0.62, h * 0.69, w * 0.50, h * 0.69)
        ..cubicTo(w * 0.34, h * 0.69, w * 0.21, h * 0.56, w * 0.21, h * 0.50)
        ..lineTo(w * 0.21, h * 0.50)
        ..cubicTo(w * 0.21, h * 0.35, w * 0.34, h * 0.23, w * 0.50, h * 0.23)
        ..cubicTo(w * 0.58, h * 0.23, w * 0.65, h * 0.26, w * 0.71, h * 0.31)
        ..lineTo(w * 0.84, h * 0.19)
        ..cubicTo(w * 0.76, h * 0.11, w * 0.64, h * 0.06, w * 0.50, h * 0.06)
        ..cubicTo(w * 0.22, h * 0.06, 0, h * 0.26, 0, h * 0.50)
        ..cubicTo(0, h * 0.74, w * 0.22, h * 0.94, w * 0.50, h * 0.94)
        ..cubicTo(w * 0.76, h * 0.94, w, h * 0.76, w, h * 0.51)
        ..close(),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
