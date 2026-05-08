import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/upload_service.dart';
import '../../../../core/widgets/sport_input.dart';
import '../../../../core/widgets/gradient_button.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  String _selectedLevel = 'Средний';
  String _selectedSport = '';
  final List<bool> _activeDays = [false, false, false, false, false, false, false];
  bool _isLoading = true;
  bool _isSaving = false;
  File? _avatarFile;
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cityCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    final data = await Supabase.instance.client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (data != null) {
      final days = List<int>.from(data['active_days'] ?? []);
      setState(() {
        _nameCtrl.text = data['name'] ?? '';
        _cityCtrl.text = data['city'] ?? '';
        _bioCtrl.text = data['bio'] ?? '';
        _selectedLevel = data['level'] ?? 'Средний';
        _selectedSport = data['sport'] ?? '';
        _avatarUrl = data['avatar_url'];
        for (int i = 0; i < 7; i++) {
          _activeDays[i] = days.contains(i);
        }
      });
    }
    setState(() => _isLoading = false);
  }

  Future<void> _pickAvatar() async {
    final file = await UploadService.pickImage();
    if (file != null) setState(() => _avatarFile = file);
  }

  Future<void> _save() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    setState(() => _isSaving = true);

    final activeDaysList = <int>[];
    for (int i = 0; i < 7; i++) {
      if (_activeDays[i]) activeDaysList.add(i);
    }

    try {
      if (_avatarFile != null) {
        _avatarUrl = await UploadService.uploadFile(_avatarFile!, 'avatars');
      }
      await Supabase.instance.client.from('profiles').upsert({
        'id': user.id,
        'name': _nameCtrl.text.trim(),
        'city': _cityCtrl.text.trim(),
        'bio': _bioCtrl.text.trim(),
        'level': _selectedLevel,
        'sport': _selectedSport,
        'active_days': activeDaysList,
        if (_avatarUrl != null) 'avatar_url': _avatarUrl,
      });
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e'), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          Positioned(left: -60, top: 0,
            child: Container(width: 220, height: 220,
              decoration: BoxDecoration(shape: BoxShape.circle,
                color: AppColors.gradStart.withValues(alpha: 0.12)))),
          SafeArea(
            bottom: false,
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
                          child: const Center(child: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Colors.white)),
                        ),
                      ),
                      Expanded(
                        child: Text('Редактировать профиль',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                // Form
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Avatar picker
                        Center(
                          child: GestureDetector(
                            onTap: _pickAvatar,
                            child: Stack(
                              children: [
                                Container(
                                  width: 90, height: 90,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: AppGradients.brand,
                                  ),
                                  child: _avatarFile != null
                                      ? ClipOval(child: Image.file(_avatarFile!, fit: BoxFit.cover))
                                      : _avatarUrl != null
                                          ? ClipOval(child: Image.network(_avatarUrl!, fit: BoxFit.cover))
                                          : const Center(child: Icon(Icons.person, size: 40, color: Colors.white)),
                                ),
                                Positioned(
                                  bottom: 0, right: 0,
                                  child: Container(
                                    width: 28, height: 28,
                                    decoration: BoxDecoration(
                                      gradient: AppGradients.brand,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: AppColors.bg, width: 2),
                                    ),
                                    child: const Center(child: Icon(Icons.camera_alt, size: 14, color: Colors.white)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _SectionLabel('👤 Основное'),
                        const SizedBox(height: 12),
                        SportInput(controller: _nameCtrl, hint: 'Имя', active: true),
                        const SizedBox(height: 12),
                        SportInput(controller: _cityCtrl, hint: '📍 Город'),
                        const SizedBox(height: 20),
                        _SectionLabel('🏋️ Спорт'),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8, runSpacing: 8,
                          children: AppConstants.sports.map((s) {
                            final sel = _selectedSport == s;
                            return GestureDetector(
                              onTap: () => setState(() => _selectedSport = s),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                decoration: BoxDecoration(
                                  gradient: sel ? AppGradients.brand : null,
                                  color: sel ? null : AppColors.input,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: sel ? Colors.transparent : Colors.white.withValues(alpha: 0.1)),
                                ),
                                child: Text(s, style: GoogleFonts.inter(fontSize: 13, color: Colors.white,
                                  fontWeight: sel ? FontWeight.w600 : FontWeight.w400)),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Text('Уровень:', style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary)),
                            const SizedBox(width: 10),
                            ...AppConstants.skillLevels.map((l) {
                              final sel = _selectedLevel == l;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: GestureDetector(
                                  onTap: () => setState(() => _selectedLevel = l),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      gradient: sel ? AppGradients.brand : null,
                                      color: sel ? null : AppColors.input,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(l, style: GoogleFonts.inter(fontSize: 12, color: Colors.white)),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _SectionLabel('📅 Активные дни'),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(7, (i) => GestureDetector(
                            onTap: () => setState(() => _activeDays[i] = !_activeDays[i]),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 38, height: 38,
                              decoration: BoxDecoration(
                                gradient: _activeDays[i] ? AppGradients.brand : null,
                                color: _activeDays[i] ? null : AppColors.input,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(AppConstants.weekDays[i],
                                  style: GoogleFonts.inter(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w500)),
                              ),
                            ),
                          )),
                        ),
                        const SizedBox(height: 20),
                        _SectionLabel('✍️ О себе'),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.input,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                          ),
                          child: TextField(
                            controller: _bioCtrl,
                            maxLines: 4,
                            style: GoogleFonts.inter(fontSize: 14, color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Расскажи о себе…',
                              hintStyle: GoogleFonts.inter(color: AppColors.textHint),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.all(14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        GradientButton(
                          text: 'Сохранить',
                          isLoading: _isSaving,
                          onTap: _save,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
    style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary));
}
