import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/sport_input.dart';
import '../../domain/bloc/auth_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(SignInRequested(_emailCtrl.text.trim(), _passCtrl.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (ctx, state) {
        if (state is AuthAuthenticated) ctx.go('/home/0');
        if (state is AuthFailure) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            // ── Background gradient (diagonal purple, Figma: bg-grad)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppGradients.loginBg,
                ),
              ),
            ),
            // ── Decorative ellipses
            Positioned(
              left: -100, top: -80,
              child: _GlowCircle(size: 300, color: AppColors.gradStart, opacity: 0.18),
            ),
            Positioned(
              left: 300, top: 50,
              child: _GlowCircle(size: 200, color: AppColors.gradEnd, opacity: 0.15),
            ),
            Positioned(
              left: 30, top: 370,
              child: _GlowCircle(size: 110, color: AppColors.gradStart, opacity: 0.12),
            ),
            // ── Content
            SafeArea(
              child: Column(
                children: [
                  // Status bar spacer
                  const SizedBox(height: 44),
                  // ── Logo area
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.12),
                      border: Border.all(color: Colors.white.withOpacity(0.15)),
                    ),
                    child: const Center(
                      child: Text('⚡', style: TextStyle(fontSize: 34)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'СПОРТМИТ',
                    style: GoogleFonts.inter(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Найди партнёра для тренировок',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.textAccent,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // ── Sport icons row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: ['🏃', '⚽', '🏋️', '🎾', '🚴'].map((e) =>
                      _SportIcon(emoji: e),
                    ).toList(),
                  ),
                  // ── Bottom card
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: _LoginCard(
                        formKey: _formKey,
                        emailCtrl: _emailCtrl,
                        passCtrl: _passCtrl,
                        obscure: _obscure,
                        onToggleObscure: () => setState(() => _obscure = !_obscure),
                        onSubmit: _submit,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl;
  final TextEditingController passCtrl;
  final bool obscure;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;

  const _LoginCard({
    required this.formKey,
    required this.emailCtrl,
    required this.passCtrl,
    required this.obscure,
    required this.onToggleObscure,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.gradStart.withOpacity(0.28),
            blurRadius: 40,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Accent line at top
          Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: AppGradients.accentLine,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(32),
                topRight: Radius.circular(32),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Добро пожаловать 👋',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Войди и начни тренироваться вместе',
                    style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 28),
                  SportInput(
                    controller: emailCtrl,
                    hint: '✉   Электронная почта',
                    keyboardType: TextInputType.emailAddress,
                    active: true,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 12),
                  SportInput(
                    controller: passCtrl,
                    hint: '🔒   Пароль',
                    obscureText: obscure,
                    validator: Validators.password,
                    suffix: IconButton(
                      icon: Icon(
                        obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: AppColors.textHint,
                        size: 18,
                      ),
                      onPressed: onToggleObscure,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {},
                      child: Text(
                        'Забыли пароль?',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textAccent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (ctx, state) => GradientButton(
                      text: 'Войти в SportMeet',
                      isLoading: state is AuthLoading,
                      onTap: onSubmit,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Divider with text
                  Row(
                    children: [
                      Expanded(child: Container(height: 1, color: AppColors.divider)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'или войти через',
                          style: GoogleFonts.inter(fontSize: 12, color: AppColors.textHint),
                        ),
                      ),
                      Expanded(child: Container(height: 1, color: AppColors.divider)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _SocialButton(label: 'G  Google')),
                      const SizedBox(width: 12),
                      Expanded(child: _SocialButton(label: ' Apple')),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: GestureDetector(
                      onTap: () => context.go('/register'),
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
                          children: [
                            const TextSpan(text: 'Нет аккаунта?  '),
                            TextSpan(
                              text: 'Зарегистрироваться',
                              style: GoogleFonts.inter(
                                color: AppColors.textAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  const _SocialButton({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.input,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Center(
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _SportIcon extends StatelessWidget {
  final String emoji;
  const _SportIcon({required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52, height: 52,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22))),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final double size;
  final Color color;
  final double opacity;
  const _GlowCircle({required this.size, required this.color, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(opacity),
      ),
    );
  }
}
