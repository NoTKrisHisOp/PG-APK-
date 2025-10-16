import 'package:hive/hive.dart';

part 'maintenance_model.g.dart';

@HiveType(typeId: 4)
class MaintenanceModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  bool isFixed;

  @HiveField(4)
  DateTime reportedDate;

  @HiveField(5)
  DateTime? fixedDate;

  @HiveField(6)
  String reportedBy;

  @HiveField(7)
  String? fixedBy;

  @HiveField(8)
  MaintenancePriority priority;

  @HiveField(9)
  String? notes;

  MaintenanceModel({
    required this.id,
    required this.title,
    required this.description,
    required this.isFixed,
    required this.reportedDate,
    this.fixedDate,
    required this.reportedBy,
    this.fixedBy,
    required this.priority,
    this.notes,
  });

  factory MaintenanceModel.fromJson(Map<String, dynamic> json) {
    return MaintenanceModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      isFixed: json['isFixed'],
      reportedDate: DateTime.parse(json['reportedDate']),
      fixedDate: json['fixedDate'] != null 
          ? DateTime.parse(json['fixedDate']) 
          : null,
      reportedBy: json['reportedBy'],
      fixedBy: json['fixedBy'],
      priority: MaintenancePriority.values.firstWhere(
        (e) => e.toString() == json['priority'],
        orElse: () => MaintenancePriority.medium,
      ),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isFixed': isFixed,
      'reportedDate': reportedDate.toIso8601String(),
      'fixedDate': fixedDate?.toIso8601String(),
      'reportedBy': reportedBy,
      'fixedBy': fixedBy,
      'priority': priority.toString(),
      'notes': notes,
    };
  }

  MaintenanceModel copyWith({
    String? id,
    String? title,
    String? description,
    bool? isFixed,
    DateTime? reportedDate,
    DateTime? fixedDate,
    String? reportedBy,
    String? fixedBy,
    MaintenancePriority? priority,
    String? notes,
  }) {
    return MaintenanceModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isFixed: isFixed ?? this.isFixed,
      reportedDate: reportedDate ?? this.reportedDate,
      fixedDate: fixedDate ?? this.fixedDate,
      reportedBy: reportedBy ?? this.reportedBy,
      fixedBy: fixedBy ?? this.fixedBy,
      priority: priority ?? this.priority,
      notes: notes ?? this.notes,
    );
  }
}

@HiveType(typeId: 5)
enum MaintenancePriority {
  @HiveField(0)
  low,
  @HiveField(1)
  medium,
  @HiveField(2)
  high,
  @HiveField(3)
  urgent,
}
