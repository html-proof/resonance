import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/providers.dart';
import '../../shared/widgets/artwork.dart';
import 'auth_controller.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: ResonanceLogo(size: 88)));
}

/// The only way in: Google sign-in through Firebase. New accounts continue
/// to onboarding, returning listeners go straight to their home.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  Future<void> _continueWithGoogle() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).signInWithGoogle();
      // Success: the router leaves this screen. Cancelled: nothing to say.
    } on ApiException catch (error) {
      _error = switch (error.kind) {
        ApiErrorKind.forbidden => error.message,
        ApiErrorKind.rateLimited =>
          'Too many sign-in attempts. Try again in a minute.',
        ApiErrorKind.network || ApiErrorKind.timeout =>
          "Can't reach Resonance. Check your connection and try again.",
        _ => 'Sign-in failed: ${error.message}',
      };
    } on Object catch (error) {
      _error = describeError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Animation<double> _step(double begin) => CurvedAnimation(
    parent: _intro,
    curve: Interval(begin, math.min(begin + 0.55, 1), curve: Curves.easeOut),
  );

  Widget _reveal(double begin, Widget child) {
    final animation = _step(begin);
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.12),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expired = ref.watch(authControllerProvider.select((s) => s.expired));
    final available = ref.watch(googleIdentityProvider).isAvailable;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.6),
            radius: 1.2,
            colors: [
              theme.colorScheme.primary.withValues(alpha: 0.28),
              theme.colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    const Spacer(),
                    _reveal(0, const ResonanceLogo(size: 96)),
                    const SizedBox(height: 28),
                    _reveal(
                      0.15,
                      Text('Resonance', style: theme.textTheme.displaySmall),
                    ),
                    const SizedBox(height: 12),
                    _reveal(
                      0.25,
                      Text(
                        'Music that learns what you love.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    if (expired) ...[
                      const SizedBox(height: 20),
                      _Notice(
                        color: theme.colorScheme.tertiaryContainer,
                        text: 'Your session expired. Please sign in again.',
                      ),
                    ],
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _error == null
                          ? const SizedBox.shrink()
                          : Padding(
                              key: ValueKey(_error),
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _Notice(
                                color: theme.colorScheme.errorContainer,
                                text: _error!,
                                icon: Icons.error_outline_rounded,
                              ),
                            ),
                    ),
                    _reveal(
                      0.4,
                      GoogleSignInButton(
                        busy: _busy,
                        onPressed: available ? _continueWithGoogle : null,
                      ),
                    ),
                    if (!available) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Google sign-in is not set up for this build.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    _reveal(
                      0.5,
                      Text(
                        'By continuing you agree to let Resonance use your '
                        'listening activity to personalise recommendations. '
                        'You can reset or delete it at any time.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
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

/// "Continue with Google", following Google's sign-in button guidelines
/// (white surface, the four-colour G, neutral label).
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({
    super.key,
    required this.onPressed,
    this.busy = false,
  });

  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 54,
    child: FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1F1F1F),
        disabledBackgroundColor: Colors.white.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      onPressed: busy ? null : onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (busy)
            const SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Color(0xFF4285F4),
              ),
            )
          else
            const CustomPaint(
              size: Size.square(22),
              painter: _GoogleLogoPainter(),
            ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              busy ? 'Signing in…' : 'Continue with Google',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    ),
  );
}

class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.2;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.width - stroke) / 2,
    );
    Paint arc(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    const quarter = math.pi / 2;
    // Blue (right, with the bar), green (bottom), yellow (left), red (top).
    canvas
      ..drawArc(
        rect,
        -0.12 * math.pi,
        0.4 * math.pi,
        false,
        arc(const Color(0xFF4285F4)),
      )
      ..drawArc(
        rect,
        0.28 * math.pi,
        quarter * 1.0,
        false,
        arc(const Color(0xFF34A853)),
      )
      ..drawArc(
        rect,
        0.78 * math.pi,
        quarter * 0.9,
        false,
        arc(const Color(0xFFFBBC05)),
      )
      ..drawArc(
        rect,
        1.23 * math.pi,
        quarter * 1.05,
        false,
        arc(const Color(0xFFEA4335)),
      )
      ..drawRect(
        Rect.fromLTWH(
          size.width / 2,
          size.height / 2 - stroke / 2,
          size.width / 2 - stroke * 0.05,
          stroke,
        ),
        Paint()..color = const Color(0xFF4285F4),
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Notice extends StatelessWidget {
  const _Notice({required this.color, required this.text, this.icon});

  final Color color;
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 10)],
        Expanded(child: Text(text)),
      ],
    ),
  );
}
