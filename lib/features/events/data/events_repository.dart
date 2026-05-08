import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/models/event_post.dart';

class EventsRepository {
  final _client = Supabase.instance.client;

  String get _userId => _client.auth.currentUser!.id;

  Future<List<EventPost>> getFeed() async {
    final posts = await _client
        .from('events')
        .select()
        .order('created_at', ascending: false);

    final likes = await _client
        .from('event_likes')
        .select('event_id')
        .eq('user_id', _userId);

    final likedIds = Set<String>.from(likes.map((l) => l['event_id']));

    return posts
        .map((p) => EventPost.fromMap(p, isLiked: likedIds.contains(p['id'])))
        .toList();
  }

  Future<void> createEvent({
    required String content,
    String? sport,
    String? location,
    String? eventTime,
    String? imageUrl,
  }) async {
    final profile = await _client
        .from('profiles')
        .select('name')
        .eq('id', _userId)
        .maybeSingle();

    final authorName = profile?['name'] ?? 'Аноним';

    await _client.from('events').insert({
      'author_id': _userId,
      'author_name': authorName,
      'content': content,
      'sport': sport,
      'location': location,
      'event_time': eventTime,
      'image_url': imageUrl,
    });
  }

  Future<void> toggleLike(String eventId, bool isLiked) async {
    if (isLiked) {
      await _client
          .from('event_likes')
          .delete()
          .eq('event_id', eventId)
          .eq('user_id', _userId);
      await _client.rpc('decrement_likes', params: {'event_id': eventId});
    } else {
      await _client.from('event_likes').insert({
        'event_id': eventId,
        'user_id': _userId,
      });
      await _client.rpc('increment_likes', params: {'event_id': eventId});
    }
  }

  Future<List<EventComment>> getComments(String eventId) async {
    final data = await _client
        .from('event_comments')
        .select()
        .eq('event_id', eventId)
        .order('created_at', ascending: true);

    return data.map((c) => EventComment.fromMap(c)).toList();
  }

  Future<void> addComment(String eventId, String content) async {
    final profile = await _client
        .from('profiles')
        .select('name')
        .eq('id', _userId)
        .maybeSingle();

    final authorName = profile?['name'] ?? 'Аноним';

    await _client.from('event_comments').insert({
      'event_id': eventId,
      'author_id': _userId,
      'author_name': authorName,
      'content': content,
    });

    await _client.rpc('increment_comments', params: {'event_id': eventId});
  }
}
