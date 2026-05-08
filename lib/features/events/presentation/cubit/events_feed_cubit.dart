import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/events_repository.dart';
import '../../domain/models/event_post.dart';

// ─── State ────────────────────────────────────────────────────────────────────

enum EventsFeedStatus { initial, loading, success, failure }

class EventsFeedState {
  final EventsFeedStatus status;
  final List<EventPost> posts;
  final String? error;

  const EventsFeedState({
    this.status = EventsFeedStatus.initial,
    this.posts = const [],
    this.error,
  });

  EventsFeedState copyWith({
    EventsFeedStatus? status,
    List<EventPost>? posts,
    String? error,
  }) {
    return EventsFeedState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      error: error ?? this.error,
    );
  }
}

// ─── Cubit ────────────────────────────────────────────────────────────────────

class EventsFeedCubit extends Cubit<EventsFeedState> {
  final EventsRepository _repository;

  EventsFeedCubit(this._repository) : super(const EventsFeedState());

  Future<void> loadFeed() async {
    emit(state.copyWith(status: EventsFeedStatus.loading));
    try {
      final posts = await _repository.getFeed();
      emit(state.copyWith(status: EventsFeedStatus.success, posts: posts));
    } catch (e) {
      emit(state.copyWith(status: EventsFeedStatus.failure, error: e.toString()));
    }
  }

  Future<void> toggleLike(String eventId) async {
    final post = state.posts.firstWhere((p) => p.id == eventId);

    final posts = state.posts.map((p) {
      if (p.id != eventId) return p;
      return p.copyWith(
        isLiked: !p.isLiked,
        likesCount: p.isLiked ? p.likesCount - 1 : p.likesCount + 1,
      );
    }).toList();

    emit(state.copyWith(posts: posts));

    try {
      await _repository.toggleLike(eventId, post.isLiked);
    } catch (_) {
      await loadFeed();
    }
  }

  Future<void> createEvent({
    required String content,
    String? sport,
    String? location,
    String? eventTime,
    String? imageUrl,
  }) async {
    await _repository.createEvent(
      content: content,
      sport: sport,
      location: location,
      eventTime: eventTime,
      imageUrl: imageUrl,
    );
    await loadFeed();
  }
}
