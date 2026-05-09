import 'package:flutter/material.dart';

class AppConstants {
  static const String supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
  static const String supabaseAnonKey = 'YOUR_ANON_KEY';

  static const List<String> feedFilters = ['Все', 'Зал', 'Бег', 'Футбол', 'Теннис', 'Велосипед'];
  static const List<String> eventFilters = ['Все', 'Сегодня', 'Зал', 'Бег', 'Футбол'];
  static const List<String> sports = ['Зал', 'Бег', 'Футбол', 'Теннис', 'Велосипед'];
  static const List<String> skillLevels = ['Начинающий', 'Средний', 'Про'];
  static const List<String> weekDays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

  static const Map<String, IconData> sportIcons = {
    'Зал': Icons.fitness_center,
    'Бег': Icons.directions_run,
    'Футбол': Icons.sports_soccer,
    'Теннис': Icons.sports_tennis,
    'Велосипед': Icons.directions_bike,
  };

  static IconData sportIcon(String? sport) =>
      sportIcons[sport] ?? Icons.sports;
}
