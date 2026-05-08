import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/upload_service.dart';
import '../cubit/events_feed_cubit.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _contentCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  String? _selectedSport;
  File? _imageFile;
  bool _saving = false;

  @override
  void dispose() {
    _contentCtrl.dispose();
    _locationCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  bool get _canSubmit => _contentCtrl.text.trim().isNotEmpty;

  Future<void> _pickImage() async {
    final file = await UploadService.pickImage();
    if (file != null) setState(() => _imageFile = file);
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() => _saving = true);
    final cubit = context.read<EventsFeedCubit>();
    final navigator = Navigator.of(context);
    try {
      String? imageUrl;
      if (_imageFile != null) {
        imageUrl = await UploadService.uploadFile(_imageFile!, 'events');
      }
      await cubit.createEvent(
        content: _contentCtrl.text.trim(),
        sport: _selectedSport,
        location: _locationCtrl.text.trim().isEmpty ? null : _locationCtrl.text.trim(),
        eventTime: _timeCtrl.text.trim().isEmpty ? null : _timeCtrl.text.trim(),
        imageUrl: imageUrl,
      );
      if (mounted) navigator.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.close, color: Colors.white),
        ),
        title: Text('Новое событие',
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: _canSubmit && !_saving ? _submit : null,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: _canSubmit ? AppGradients.brand : null,
                  color: _canSubmit ? null : AppColors.input,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: _saving
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text('Опубликовать',
                        style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Content field
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(shape: BoxShape.circle, gradient: AppGradients.brand),
                  child: const Center(child: Icon(Icons.person, size: 20, color: Colors.white)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _contentCtrl,
                    maxLines: 5,
                    minLines: 3,
                    autofocus: true,
                    onChanged: (_) => setState(() {}),
                    style: GoogleFonts.inter(fontSize: 15, color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Расскажи о событии…',
                      hintStyle: GoogleFonts.inter(color: AppColors.textHint, fontSize: 15),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
            Container(height: 1, color: AppColors.divider, margin: const EdgeInsets.symmetric(vertical: 16)),
            // Photo picker
            if (_imageFile != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(_imageFile!, height: 180, width: double.infinity, fit: BoxFit.cover),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => setState(() => _imageFile = null),
                child: Text('Удалить фото',
                  style: GoogleFonts.inter(fontSize: 13, color: Colors.redAccent)),
              ),
              const SizedBox(height: 16),
            ] else ...[
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.input,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.photo_outlined, color: AppColors.textHint, size: 20),
                      const SizedBox(width: 8),
                      Text('Добавить фото',
                        style: GoogleFonts.inter(fontSize: 14, color: AppColors.textHint)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            // Sport selector
            Text('Вид спорта',
              style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: AppConstants.sports.map((s) {
                final sel = _selectedSport == s;
                return GestureDetector(
                  onTap: () => setState(() => _selectedSport = sel ? null : s),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: sel ? AppGradients.brand : null,
                      color: sel ? null : AppColors.input,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: sel ? Colors.transparent : Colors.white.withValues(alpha: 0.08)),
                    ),
                    child: Text(s, style: GoogleFonts.inter(fontSize: 13, color: Colors.white)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            // Location
            _FieldRow(
              icon: Icons.location_on_outlined,
              child: TextField(
                controller: _locationCtrl,
                style: GoogleFonts.inter(fontSize: 14, color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Место проведения',
                  hintStyle: GoogleFonts.inter(color: AppColors.textHint),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Time
            _FieldRow(
              icon: Icons.access_time_rounded,
              child: TextField(
                controller: _timeCtrl,
                style: GoogleFonts.inter(fontSize: 14, color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Время (напр. Сб 15:00)',
                  hintStyle: GoogleFonts.inter(color: AppColors.textHint),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  final IconData icon;
  final Widget child;
  const _FieldRow({required this.icon, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.input,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
    ),
    child: Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textHint),
        const SizedBox(width: 10),
        Expanded(child: child),
      ],
    ),
  );
}
