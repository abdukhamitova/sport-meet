import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/sport_input.dart';
import '../../domain/bloc/auth_bloc.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameCtrl.dispose(); _ageCtrl.dispose();
    _emailCtrl.dispose(); _passCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
        SignUpRequested(_nameCtrl.text.trim(), _emailCtrl.text.trim(), _passCtrl.text),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (ctx, state) {
        if (state is AuthAuthenticated) ctx.go('/home/0');
        if (state is AuthFailure) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.redAccent),
          );
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(gradient: AppGradients.loginBg),
              ),
            ),
            Positioned(left: -80, top: -60,
              child: _GlowCircle(size: 260, color: AppColors.gradStart, opacity: 0.18)),
            Positioned(left: 270, top: 40,
              child: _GlowCircle(size: 180, color: AppColors.gradEnd, opacity: 0.15)),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 36),
                  const Text('⚡', style: TextStyle(fontSize: 34)),
                  const SizedBox(height: 12),
                  Text('СПОРТМИТ',
                    style: GoogleFonts.inter(fontSize: 38, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 2)),
                  const SizedBox(height: 4),
                  Text('Создай аккаунт',
                    style: GoogleFonts.inter(fontSize: 14, color: AppColors.textAccent, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: ['🏃', '⚽', '🏋️', '🎾', '🚴'].map((e) =>
                      _SportIcon(emoji: e)).toList(),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: _RegisterCard(
                        formKey: _formKey,
                        nameCtrl: _nameCtrl,
                        ageCtrl: _ageCtrl,
                        emailCtrl: _emailCtrl,
                        passCtrl: _passCtrl,
                        confirmCtrl: _confirmCtrl,
                        obscurePass: _obscurePass,
                        obscureConfirm: _obscureConfirm,
                        onTogglePass: () => setState(() => _obscurePass = !_obscurePass),
                        onToggleConfirm: () => setState(() => _obscureConfirm = !_obscureConfirm),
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

class _RegisterCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl, ageCtrl, emailCtrl, passCtrl, confirmCtrl;
  final bool obscurePass, obscureConfirm;
  final VoidCallback onTogglePass, onToggleConfirm, onSubmit;

  const _RegisterCard({
    required this.formKey, required this.nameCtrl, required this.ageCtrl,
    required this.emailCtrl, required this.passCtrl, required this.confirmCtrl,
    required this.obscurePass, required this.obscureConfirm,
    required this.onTogglePass, required this.onToggleConfirm, required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32), topRight: Radius.circular(32),
        ),
        boxShadow: [BoxShadow(color: AppColors.gradStart.withOpacity(0.28), blurRadius: 40, offset: const Offset(0, -8))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: 3,
            decoration: BoxDecoration(gradient: AppGradients.accentLine,
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)))),
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Создать аккаунт 🚀',
                    style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white)),
                  const SizedBox(height: 8),
                  Text('Заполни данные и начни находить партнёров',
                    style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 24),
                  // Name + Age row (Figma layout)
                  Row(
                    children: [
                      Expanded(
                        child: SportInput(controller: nameCtrl, hint: '👤 Имя', validator: Validators.name),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 110,
                        child: SportInput(
                          controller: ageCtrl, hint: '🎂 Возраст',
                          keyboardType: TextInputType.number,
                          validator: (v) => v == null || v.isEmpty ? 'Возраст' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SportInput(
                    controller: emailCtrl, hint: '✉   Электронная почта',
                    keyboardType: TextInputType.emailAddress, validator: Validators.email,
                  ),
                  const SizedBox(height: 12),
                  SportInput(
                    controller: passCtrl, hint: '🔒   Пароль',
                    obscureText: obscurePass, validator: Validators.password,
                    suffix: IconButton(
                      icon: Icon(obscurePass ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: AppColors.textHint, size: 18),
                      onPressed: onTogglePass,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SportInput(
                    controller: confirmCtrl, hint: '🔒   Повтор пароля',
                    obscureText: obscureConfirm,
                    validator: (v) => Validators.confirmPassword(v, passCtrl.text),
                    suffix: IconButton(
                      icon: Icon(obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: AppColors.textHint, size: 18),
                      onPressed: onToggleConfirm,
                    ),
                  ),
                  const SizedBox(height: 24),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (ctx, state) => GradientButton(
                      text: 'Создать аккаунт',
                      isLoading: state is AuthLoading,
                      onTap: onSubmit,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: Container(height: 1, color: AppColors.divider)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('или войти через',
                          style: GoogleFonts.inter(fontSize: 12, color: AppColors.textHint)),
                      ),
                      Expanded(child: Container(height: 1, color: AppColors.divider)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: _SocialBtn(label: 'G  Google')),
                    const SizedBox(width: 12),
                    Expanded(child: _SocialBtn(label: ' Apple')),
                  ]),
                  const SizedBox(height: 16),
                  Center(
                    child: GestureDetector(
                      onTap: () => context.go('/login'),
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
                          children: [
                            const TextSpan(text: 'Уже есть аккаунт?  '),
                            TextSpan(text: 'Войти',
                              style: GoogleFonts.inter(color: AppColors.textAccent, fontWeight: FontWeight.w600)),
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

class _SocialBtn extends StatelessWidget {
  final String label;
  const _SocialBtn({required this.label});
  @override
  Widget build(BuildContext context) => Container(
    height: 48,
    decoration: BoxDecoration(
      color: AppColors.input, borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.white.withOpacity(0.1))),
    child: Center(child: Text(label, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white))),
  );
}

class _SportIcon extends StatelessWidget {
  final String emoji;
  const _SportIcon({required this.emoji});
  @override
  Widget build(BuildContext context) => Container(
    width: 52, height: 52, margin: const EdgeInsets.symmetric(horizontal: 4),
    decoration: BoxDecoration(color: Colors.white.withOpacity(0.07), borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white.withOpacity(0.12))),
    child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22))),
  );
}

class _GlowCircle extends StatelessWidget {
  final double size; final Color color; final double opacity;
  const _GlowCircle({required this.size, required this.color, required this.opacity});
  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color.withOpacity(opacity)));
}
