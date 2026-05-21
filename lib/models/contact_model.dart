import 'package:hive/hive.dart';

part 'contact_model.g.dart';

@HiveType(typeId: 1)
class ContactModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String phoneNumber;

  @HiveField(3)
  final String? avatarUrl;

  @HiveField(4)
  final bool isOnline;

  ContactModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.avatarUrl,
    this.isOnline = false,
  });
}
