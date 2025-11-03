enum MessageType { text, image, document, audio }

/// Message Status
enum MessageStatus { sending, sent, delivered, read }

/// Message Model
class MessageModel {
  final String id;
  final String content;
  final MessageType type;
  final String? filePath;
  final bool isSender;
  final DateTime timestamp;
  MessageStatus status;

  MessageModel({
    required this.id,
    required this.content,
    required this.type,
    this.filePath,
    required this.isSender,
    required this.timestamp,
    this.status = MessageStatus.sending,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'type': type.name,
      'filePath': filePath,
      'isSender': isSender,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Fixed version — ensures receiver messages show on LEFT
  static MessageModel fromJson(Map<String, dynamic> json,
      {bool incoming = true}) {
    return MessageModel(
      id: json['id'] ?? DateTime.now().toIso8601String(),
      content: json['content'] ?? '',
      type: MessageType.values.firstWhere(
        (e) => e.name == (json['type'] ?? 'text'),
        orElse: () => MessageType.text,
      ),
      filePath: json['filePath'],
      // 👇 Receiver messages will always have isSender=false
      isSender: !incoming,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      status: incoming ? MessageStatus.delivered : MessageStatus.sending,
    );
  }
}
