import 'package:hive/hive.dart';

part 'bill_model.g.dart';

@HiveType(typeId: 1)
class BillModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  double amount;

  @HiveField(3)
  String paidBy;

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  List<String> roommates;

  @HiveField(6)
  String? notes;

  @HiveField(7)
  Map<String, bool> roommatePayments;

  BillModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.paidBy,
    required this.date,
    required this.roommates,
    this.notes,
    Map<String, bool>? roommatePayments,
  }) : roommatePayments = roommatePayments ?? {};

  double get splitAmount {
    return roommates.isNotEmpty ? amount / roommates.length : amount;
  }

  bool get isFullyPaid {
    return roommates.every((roommate) => roommatePayments[roommate] == true);
  }

  List<String> get paidRoommates {
    return roommates.where((roommate) => roommatePayments[roommate] == true).toList();
  }

  List<String> get unpaidRoommates {
    return roommates.where((roommate) => roommatePayments[roommate] != true).toList();
  }

  void markRoommatePaid(String roommateName) {
    roommatePayments[roommateName] = true;
  }

  void markRoommateUnpaid(String roommateName) {
    roommatePayments[roommateName] = false;
  }

  factory BillModel.fromJson(Map<String, dynamic> json) {
    return BillModel(
      id: json['id'],
      title: json['title'],
      amount: json['amount'].toDouble(),
      paidBy: json['paidBy'],
      date: DateTime.parse(json['date']),
      roommates: List<String>.from(json['roommates']),
      notes: json['notes'],
      roommatePayments: json['roommatePayments'] != null 
          ? Map<String, bool>.from(json['roommatePayments'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'paidBy': paidBy,
      'date': date.toIso8601String(),
      'roommates': roommates,
      'notes': notes,
      'roommatePayments': roommatePayments,
    };
  }

  BillModel copyWith({
    String? id,
    String? title,
    double? amount,
    String? paidBy,
    DateTime? date,
    List<String>? roommates,
    String? notes,
    Map<String, bool>? roommatePayments,
  }) {
    return BillModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      paidBy: paidBy ?? this.paidBy,
      date: date ?? this.date,
      roommates: roommates ?? this.roommates,
      notes: notes ?? this.notes,
      roommatePayments: roommatePayments ?? this.roommatePayments,
    );
  }
}
