import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/bottom_nav.dart';
import '../../../../core/widgets/sport_filter_chip.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});
  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  String _selectedFilter = 'Все';
  String _selectedLevel = 'Все';
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    final currentUserId = Supabase.instance.client.auth.currentUser?.id;

    var query = Supabase.instance.client
        .from('profiles')
        .select()
        .neq('id', currentUserId ?? '');

    final data = await query.order('created_at', ascending: false);
    setState(() {
      _users = List<Map<String, dynamic>>.from(data);
      _isLoading = false;
    });
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _searchCtrl.text.toLowerCase();
    return _users.where((u) {
      final name = (u['name'] ?? '').toString().toLowerCase();
      final sport = (u['sport'] ?? '').toString().toLowerCase();
      final level = (u['level'] ?? '').toString();
      final matchesSport = _selectedFilter == 'Все' ||
          sport == _selectedFilter.toLowerCase();
      final matchesLevel = _selectedLevel == 'Все' || level == _selectedLevel;
      final matchesSearch = q.isEmpty || name.contains(q) || sport.contains(q);
      return matchesSport && matchesLevel && matchesSearch;
    }).toList();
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
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(decoration: const BoxDecoration(gradient: AppGradients.bgTop)),
          ),
          Positioned(
            right: -50, top: -40,
            child: Container(
              width: 200, height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gradStart.withValues(alpha: 0.15),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Найти партнёра',
                        style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text('Найди своего спортивного напарника',
                        style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary)),
                      const SizedBox(height: 16),
                      Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.input,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (_) => setState(() {}),
                          style: GoogleFonts.inter(color: Colors.white, fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'Поиск по имени или виду спорта…',
                            hintStyle: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 13),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: AppConstants.feedFilters.map((f) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: SportFilterChip(
                              label: f,
                              isSelected: _selectedFilter == f,
                              onTap: () => setState(() => _selectedFilter = f),
                            ),
                          )).toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: ['Все', ...AppConstants.skillLevels].map((l) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: SportFilterChip(
                              label: l,
                              isSelected: _selectedLevel == l,
                              onTap: () => setState(() => _selectedLevel = l),
                            ),
                          )).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _filtered.isEmpty
                          ? Center(
                              child: Text(
                                _users.isEmpty ? 'Пока нет пользователей' : 'Никого не найдено',
                                style: GoogleFonts.inter(fontSize: 15, color: AppColors.textSecondary),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _loadUsers,
                              color: AppColors.gradStart,
                              backgroundColor: AppColors.surface,
                              child: ListView.separated(
                                padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                                itemCount: _filtered.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 12),
                                itemBuilder: (ctx, i) {
                                  final u = _filtered[i];
                                  return _UserCard(
                                    user: u,
                                    levelColor: _levelColor(u['level']),
                                    onTap: () => ctx.push('/user/${u['id']}'),
                                  );
                                },
                              ),
                            ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: SportMeetBottomNav(
              currentIndex: 0,
              onTap: (i) {
                if (i == 1) context.go('/home/1');
                if (i == 2) context.go('/home/2');
                if (i == 3) context.go('/home/3');
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final Color levelColor;
  final VoidCallback onTap;
  const _UserCard({required this.user, required this.levelColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final name = user['name'] ?? 'Без имени';
    final sport = user['sport'] ?? '';
    final level = user['level'] ?? '';
    final avatarUrl = user['avatar_url'] as String?;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 88,
        decoration: BoxDecoration(
          color: AppColors.input,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            const SizedBox(width: 13),
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [levelColor.withValues(alpha: 0.8), AppColors.gradStart.withValues(alpha: 0.6)],
                ),
              ),
              child: avatarUrl != null
                  ? ClipOval(child: Image.network(avatarUrl, fit: BoxFit.cover, width: 60, height: 60))
                  : const Center(child: Icon(Icons.person, size: 26, color: Colors.white)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                    style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (sport.isNotEmpty) ...[
                        Icon(AppConstants.sportIcon(sport), size: 13, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                      ],
                      Text(sport.isNotEmpty ? sport : 'Спорт не указан',
                        style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary)),
                    ],
                  ),
                  if (level.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: levelColor.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Text(level,
                        style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: levelColor)),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Container(
                width: 64, height: 44,
                decoration: BoxDecoration(
                  gradient: AppGradients.brand,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text('Матч',
                    style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
