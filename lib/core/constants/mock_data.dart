import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class UserModel {
  final String id;
  final String name;
  final String sport;
  final String sportEmoji;
  final String level;
  final String city;
  final bool isOnline;
  final int trainings;
  final int partners;
  final double rating;
  final String bio;
  final List<int> activeDays; // 0=Mon .. 6=Sun
  final String schedule;
  final String avatarEmoji;

  const UserModel({
    required this.id,
    required this.name,
    required this.sport,
    required this.sportEmoji,
    required this.level,
    required this.city,
    this.isOnline = false,
    this.trainings = 0,
    this.partners = 0,
    this.rating = 4.5,
    this.bio = '',
    this.activeDays = const [],
    this.schedule = '',
    this.avatarEmoji = '💪',
  });

  Color get levelColor {
    switch (level) {
      case 'Начинающий': return AppColors.beginner;
      case 'Средний': return AppColors.intermediate;
      case 'Про': return AppColors.pro;
      default: return AppColors.textSecondary;
    }
  }
}

class EventModel {
  final String id;
  final String title;
  final String sport;
  final String sportEmoji;
  final String time;
  final String location;
  final int current;
  final int max;
  final String organizer;
  final Color accentColor;

  const EventModel({
    required this.id,
    required this.title,
    required this.sport,
    required this.sportEmoji,
    required this.time,
    required this.location,
    required this.current,
    required this.max,
    required this.organizer,
    required this.accentColor,
  });
}

class MessageModel {
  final String id;
  final String text;
  final bool isMe;
  final String time;

  const MessageModel({
    required this.id,
    required this.text,
    required this.isMe,
    required this.time,
  });
}

// ─── Mock data ─────────────────────────────────────────────────────────────────
final List<UserModel> mockUsers = [
  const UserModel(
    id: '1',
    name: 'Дмитрий К.',
    sport: 'Зал',
    sportEmoji: '🏋️',
    level: 'Средний',
    city: 'Астана',
    avatarEmoji: '💪',
    activeDays: [0, 1, 3, 4],
    schedule: '18:00 — 20:00',
    bio: 'Тренируюсь 3 года в зале, ищу партнёра для совместных тренировок.',
    trainings: 38,
    partners: 7,
    rating: 4.7,
    isOnline: true,
  ),
  const UserModel(
    id: '2',
    name: 'Айжан М.',
    sport: 'Бег',
    sportEmoji: '🏃',
    level: 'Начинающий',
    city: 'Астана',
    avatarEmoji: '🏃',
    activeDays: [1, 3, 5, 6],
    schedule: '07:00 — 08:30',
    bio: 'Бегаю по утрам в Ботаническом саду. Ищу компанию для пробежек.',
    trainings: 21,
    partners: 4,
    rating: 4.9,
    isOnline: false,
  ),
  const UserModel(
    id: '3',
    name: 'Серик Б.',
    sport: 'Футбол',
    sportEmoji: '⚽',
    level: 'Про',
    city: 'Астана',
    avatarEmoji: '⚽',
    activeDays: [0, 2, 4, 5],
    schedule: '18:00 — 21:00',
    bio: 'Играю в футбол 5 лет. Ищу напарника для тренировок по вечерам в Есиле. Готов к матчам и совместным тренировкам в любую погоду ⚡',
    trainings: 47,
    partners: 12,
    rating: 4.9,
    isOnline: true,
  ),
  const UserModel(
    id: '4',
    name: 'Камила Т.',
    sport: 'Теннис',
    sportEmoji: '🎾',
    level: 'Средний',
    city: 'Астана',
    avatarEmoji: '🎾',
    activeDays: [2, 5, 6],
    schedule: '10:00 — 12:00',
    bio: 'Играю в теннис 2 года. Ищу партнёра для парных игр на выходных.',
    trainings: 30,
    partners: 5,
    rating: 4.8,
    isOnline: false,
  ),
];

final List<EventModel> mockEvents = [
  EventModel(
    id: '1',
    title: 'Футбол у «Астана Арены»',
    sport: 'Футбол',
    sportEmoji: '⚽',
    time: 'Сегодня, 18:30',
    location: 'Астана Арена, Есиль',
    current: 7,
    max: 10,
    organizer: 'by Серик Б.',
    accentColor: AppColors.beginner,
  ),
  EventModel(
    id: '2',
    title: 'Утренняя пробежка в парке',
    sport: 'Бег',
    sportEmoji: '🏃',
    time: 'Завтра, 07:00',
    location: 'Парк Боровое',
    current: 4,
    max: 8,
    organizer: 'by Айжан М.',
    accentColor: AppColors.textAccent,
  ),
  EventModel(
    id: '3',
    title: 'Тренировка в зале',
    sport: 'Зал',
    sportEmoji: '🏋️',
    time: 'Сб, 12:00',
    location: 'FitLife, Байконур',
    current: 2,
    max: 4,
    organizer: 'by Дмитрий К.',
    accentColor: AppColors.pro,
  ),
  EventModel(
    id: '4',
    title: 'Теннис (парный матч)',
    sport: 'Теннис',
    sportEmoji: '🎾',
    time: 'Вс, 10:00',
    location: 'Корты, Сарыарка',
    current: 2,
    max: 4,
    organizer: 'by Камила Т.',
    accentColor: AppColors.pink,
  ),
];

final List<MessageModel> mockMessages = [
  const MessageModel(id: '1', text: 'Привет! Видел твой профиль — тоже в футбол играю ⚽', isMe: false, time: '18:02'),
  const MessageModel(id: '2', text: 'Круто! В каком районе тренируешься?', isMe: true, time: '18:04'),
  const MessageModel(id: '3', text: 'В Есиле, у стадиона «Астана Арена». По вечерам примерно в 18:30 🕡', isMe: false, time: '18:05'),
  const MessageModel(id: '4', text: 'Отлично, я тоже в той стороне! Можем завтра сыграть?', isMe: true, time: '18:07'),
  const MessageModel(id: '5', text: 'Давай! Завтра в 18:30 — подходит? 🔥', isMe: false, time: '18:08'),
  const MessageModel(id: '6', text: 'Договорились! Буду 💪', isMe: true, time: '18:09'),
];
