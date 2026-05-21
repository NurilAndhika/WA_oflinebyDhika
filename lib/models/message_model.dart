import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'message_model.g.dart';

@HiveType(typeId: 0)
class MessageModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String senderId;

  @HiveField(2)
  final String senderName;

  @HiveField(3)
  final String content;

  @HiveField(4)
  final DateTime timestamp;

  @HiveField(5)
  final bool isMe;

  @HiveField(6)
  final String? type; // 'text', 'image'

  @HiveField(7)
  final bool isGlobal;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.timestamp,
    required this.isMe,
    this.type = 'text',
    this.isGlobal = false,
  });

  factory MessageModel.text({
    required String senderId,
    required String senderName,
    required String content,
    required bool isMe,
    bool isGlobal = false,
  }) {
    return MessageModel(
      id: const Uuid().v4(),
      senderId: senderId,
      senderName: senderName,
      content: content,
      timestamp: DateTime.now(),
      isMe: isMe,
      isGlobal: isGlobal,
    );
  }
}
