class EventPost {
  final String id;
  final String authorId;
  final String authorName;
  final String content;
  final String? sport;
  final String? location;
  final String? eventTime;
  final String? imageUrl;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;
  final DateTime createdAt;

  const EventPost({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.content,
    this.sport,
    this.location,
    this.eventTime,
    this.imageUrl,
    required this.likesCount,
    required this.commentsCount,
    required this.isLiked,
    required this.createdAt,
  });

  factory EventPost.fromMap(Map<String, dynamic> map, {bool isLiked = false}) {
    return EventPost(
      id: map['id'],
      authorId: map['author_id'],
      authorName: map['author_name'],
      content: map['content'],
      sport: map['sport'],
      location: map['location'],
      eventTime: map['event_time'],
      imageUrl: map['image_url'],
      likesCount: map['likes_count'] ?? 0,
      commentsCount: map['comments_count'] ?? 0,
      isLiked: isLiked,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  EventPost copyWith({int? likesCount, bool? isLiked, int? commentsCount}) {
    return EventPost(
      id: id,
      authorId: authorId,
      authorName: authorName,
      content: content,
      sport: sport,
      location: location,
      eventTime: eventTime,
      imageUrl: imageUrl,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLiked: isLiked ?? this.isLiked,
      createdAt: createdAt,
    );
  }
}

class EventComment {
  final String id;
  final String eventId;
  final String authorId;
  final String authorName;
  final String content;
  final DateTime createdAt;

  const EventComment({
    required this.id,
    required this.eventId,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.createdAt,
  });

  factory EventComment.fromMap(Map<String, dynamic> map) {
    return EventComment(
      id: map['id'],
      eventId: map['event_id'],
      authorId: map['author_id'],
      authorName: map['author_name'],
      content: map['content'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
