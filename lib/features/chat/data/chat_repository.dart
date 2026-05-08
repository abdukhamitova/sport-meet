import 'package:supabase_flutter/supabase_flutter.dart';

class ChatRepository {
  final _client = Supabase.instance.client;

  String get _userId => _client.auth.currentUser!.id;

  Future<List<Map<String, dynamic>>> getMessages(String otherUserId) async {
    final data = await _client
        .from('messages')
        .select()
        .or('and(sender_id.eq.$_userId,receiver_id.eq.$otherUserId),and(sender_id.eq.$otherUserId,receiver_id.eq.$_userId)')
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> sendMessage(String receiverId, String content) async {
    await _client.from('messages').insert({
      'sender_id': _userId,
      'receiver_id': receiverId,
      'content': content,
    });
  }

  RealtimeChannel subscribeToMessages(String otherUserId, void Function(Map<String, dynamic>) onMessage) {
    return _client
        .channel('messages:$_userId:$otherUserId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          callback: (payload) {
            final row = payload.newRecord;
            final isFromOther =
                row['sender_id'] == otherUserId && row['receiver_id'] == _userId;
            if (isFromOther) onMessage(row);
          },
        )
        .subscribe();
  }

  Future<List<Map<String, dynamic>>> getConversations() async {
    final sent = await _client
        .from('messages')
        .select('receiver_id, content, created_at')
        .eq('sender_id', _userId)
        .order('created_at', ascending: false);

    final received = await _client
        .from('messages')
        .select('sender_id, content, created_at')
        .eq('receiver_id', _userId)
        .order('created_at', ascending: false);

    final Map<String, Map<String, dynamic>> convMap = {};

    for (final m in sent) {
      final id = m['receiver_id'] as String;
      if (!convMap.containsKey(id)) {
        convMap[id] = {'other_user_id': id, 'last_message': m['content'], 'created_at': m['created_at']};
      }
    }
    for (final m in received) {
      final id = m['sender_id'] as String;
      if (!convMap.containsKey(id)) {
        convMap[id] = {'other_user_id': id, 'last_message': m['content'], 'created_at': m['created_at']};
      }
    }

    final conversations = convMap.values.toList();

    // Load profiles for each conversation
    for (final conv in conversations) {
      final profile = await _client
          .from('profiles')
          .select('name, avatar_emoji')
          .eq('id', conv['other_user_id'])
          .maybeSingle();
      conv['name'] = profile?['name'] ?? 'Неизвестный';
      conv['avatar_emoji'] = profile?['avatar_emoji'] ?? '💪';
    }

    conversations.sort((a, b) => (b['created_at'] as String).compareTo(a['created_at'] as String));
    return conversations;
  }
}
