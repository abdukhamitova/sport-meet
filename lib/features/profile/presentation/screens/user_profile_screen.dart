import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/gradient_button.dart';

class UserProfileScreen extends StatefulWidget {
  final String userId;
  const UserProfileScreen({super.key, required this.userId});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  Map<String, dynamic>? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final data = await Supabase.instance.client
        .from('profiles')
        .select()
        .eq('id', widget.userId)
        .maybeSingle();

    setState(() {
      _profile = data;
      _isLoading = false;
    });
  }

  Color _levelColor(String? level) {
    switch (level) {
      case 'Начинающий': return AppColors.beginner;
      case 'Средний': return AppColors.intermediate;
      case 'Про': return AppColors.pro;
      default: return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_profile == null) {
      return Scaffold(
        body: Center(
          child: Text('Профиль не найден',
            style: GoogleFonts.inter(color: AppColors.textSecondary)),
        ),
      );
    }

    final name = _profile!['name'] ?? 'Без имени';
    final city = _profile!['city'] ?? '';
    final bio = _profile!['bio'] ?? '';
    final sport = _profile!['sport'] ?? '';
    final level = _profile!['level'] ?? '';
    final avatarEmoji = _profile!['avatar_emoji'] ?? '💪';
    final avatarUrl = _profile!['avatar_url'] as String?;
    final activeDays = List<int>.from(_profile!['active_days'] ?? []);
    final levelColor = _levelColor(level);

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0, left: 0, right: 0, height: 300,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.gradStart.withValues(alpha: 0.35), AppColors.bg],
                ),
              ),
            ),
          ),
          Positioned(left: 50, top: 20,
            child: Container(width: 220, height: 220,
              decoration: BoxDecoration(shape: BoxShape.circle,
                color: AppColors.gradStart.withValues(alpha: 0.12)))),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // App bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.pop(),
                          child: Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Avatar
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [levelColor.withValues(alpha: 0.8), AppColors.gradStart.withValues(alpha: 0.7)],
                      ),
                    ),
                    child: avatarUrl != null
                        ? ClipOval(child: Image.network(avatarUrl, fit: BoxFit.cover, width: 80, height: 80))
                        : Center(child: Text(avatarEmoji, style: const TextStyle(fontSize: 38))),
                  ),
                  const SizedBox(height: 12),
                  Text(name,
                    style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(city.isNotEmpty ? city : 'Город не указан',
                    style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  // Tags
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (sport.isNotEmpty) _Tag(label: sport),
                      if (sport.isNotEmpty && level.isNotEmpty) const SizedBox(width: 8),
                      if (level.isNotEmpty) _Tag(label: '🏆 $level'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Bottom card
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(32), topRight: Radius.circular(32),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(height: 3,
                          decoration: BoxDecoration(
                            gradient: AppGradients.accentLine,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(32), topRight: Radius.circular(32)),
                          )),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(28, 24, 28, 32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (bio.isNotEmpty) ...[
                                Text('О себе',
                                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary)),
                                const SizedBox(height: 10),
                                Text(bio,
                                  style: GoogleFonts.inter(fontSize: 14, color: Colors.white, height: 1.5)),
                                const SizedBox(height: 20),
                                Container(height: 1, color: AppColors.divider),
                                const SizedBox(height: 16),
                              ],
                              if (activeDays.isNotEmpty) ...[
                                Text('Расписание',
                                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary)),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: List.generate(7, (i) => _DayBubble(
                                    label: AppConstants.weekDays[i],
                                    isActive: activeDays.contains(i),
                                  )),
                                ),
                                const SizedBox(height: 24),
                                Container(height: 1, color: AppColors.divider),
                                const SizedBox(height: 20),
                              ],
                              GradientButton(
                                text: '💬 Написать',
                                height: 56,
                                borderRadius: 16,
                                fontSize: 14,
                                onTap: () => context.push('/chat/${widget.userId}'),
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
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag({required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
    ),
    child: Text(label, style: GoogleFonts.inter(fontSize: 13, color: Colors.white)),
  );
}

class _DayBubble extends StatelessWidget {
  final String label;
  final bool isActive;
  const _DayBubble({required this.label, required this.isActive});
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 200),
    width: 38, height: 38,
    decoration: BoxDecoration(
      gradient: isActive ? AppGradients.brand : null,
      color: isActive ? null : AppColors.input,
      borderRadius: BorderRadius.circular(12),
      border: isActive ? null : Border.all(color: Colors.white.withValues(alpha: 0.08)),
    ),
    child: Center(
      child: Text(label,
        style: GoogleFonts.inter(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w500)),
    ),
  );
}
