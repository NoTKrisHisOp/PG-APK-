import 'package:hive/hive.dart';

part 'roommate_model.g.dart';

@HiveType(typeId: 7)
class RoommateModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  bool isActive;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  DateTime? joinedDate;

  RoommateModel({
    required this.id,
    required this.name,
    required this.isActive,
    required this.createdAt,
    this.joinedDate,
  });

  factory RoommateModel.fromJson(Map<String, dynamic> json) {
    return RoommateModel(
      id: json['id'],
      name: json['name'],
      isActive: json['isActive'],
      createdAt: DateTime.parse(json['createdAt']),
      joinedDate: json['joinedDate'] != null ? DateTime.parse(json['joinedDate']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'joinedDate': joinedDate?.toIso8601String(),
    };
  }

  RoommateModel copyWith({
    String? id,
    String? name,
    bool? isActive,
    DateTime? createdAt,
    DateTime? joinedDate,
  }) {
    return RoommateModel(
      id: id ?? this.id,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      joinedDate: joinedDate ?? this.joinedDate,
    );
  }
}
