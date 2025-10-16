import 'package:hive/hive.dart';

part 'rent_model.g.dart';

@HiveType(typeId: 0)
class RentModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  double amount;

  @HiveField(2)
  bool isPaid;

  @HiveField(3)
  DateTime paymentDate;

  @HiveField(4)
  DateTime monthYear;

  @HiveField(5)
  String? notes;

  @HiveField(6)
  String? paidBy;

  @HiveField(7)
  List<String> roommates;

  @HiveField(8)
  Map<String, bool> roommatePayments;

  @HiveField(9)
  Map<String, double> roommateActualPayments;

  RentModel({
    required this.id,
    required this.amount,
    required this.isPaid,
    required this.paymentDate,
    required this.monthYear,
    this.notes,
    this.paidBy,
    List<String>? roommates,
    Map<String, bool>? roommatePayments,
    Map<String, double>? roommateActualPayments,
  }) : roommates = roommates ?? [],
       roommatePayments = roommatePayments ?? {},
       roommateActualPayments = roommateActualPayments ?? {};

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

  double getActualPaymentFor(String roommate) {
    return roommateActualPayments[roommate] ?? 0.0;
  }

  double getRemainingAmountFor(String roommate) {
    final actualPayment = getActualPaymentFor(roommate);
    return splitAmount - actualPayment;
  }

  String getPaymentStatusFor(String roommate) {
    final actualPayment = getActualPaymentFor(roommate);
    final remaining = getRemainingAmountFor(roommate);
    
    if (actualPayment >= splitAmount) {
      return 'Paid';
    } else if (actualPayment > 0) {
      return 'Remaining ₹${remaining.toStringAsFixed(0)}';
    } else {
      return 'Unpaid';
    }
  }

  double get totalActualPayments {
    return roommateActualPayments.values.fold(0.0, (sum, amount) => sum + amount);
  }

  double get totalRemainingAmount {
    return amount - totalActualPayments;
  }

  factory RentModel.fromJson(Map<String, dynamic> json) {
    return RentModel(
      id: json['id'],
      amount: json['amount'].toDouble(),
      isPaid: json['isPaid'],
      paymentDate: DateTime.parse(json['paymentDate']),
      monthYear: DateTime.parse(json['monthYear']),
      notes: json['notes'],
      paidBy: json['paidBy'],
      roommates: List<String>.from(json['roommates'] ?? []),
      roommatePayments: Map<String, bool>.from(json['roommatePayments'] ?? {}),
      roommateActualPayments: Map<String, double>.from(json['roommateActualPayments'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'isPaid': isPaid,
      'paymentDate': paymentDate.toIso8601String(),
      'monthYear': monthYear.toIso8601String(),
      'notes': notes,
      'paidBy': paidBy,
      'roommates': roommates,
      'roommatePayments': roommatePayments,
      'roommateActualPayments': roommateActualPayments,
    };
  }

  RentModel copyWith({
    String? id,
    double? amount,
    bool? isPaid,
    DateTime? paymentDate,
    DateTime? monthYear,
    String? notes,
    String? paidBy,
    List<String>? roommates,
    Map<String, bool>? roommatePayments,
    Map<String, double>? roommateActualPayments,
  }) {
    return RentModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      isPaid: isPaid ?? this.isPaid,
      paymentDate: paymentDate ?? this.paymentDate,
      monthYear: monthYear ?? this.monthYear,
      notes: notes ?? this.notes,
      paidBy: paidBy ?? this.paidBy,
      roommates: roommates ?? this.roommates,
      roommatePayments: roommatePayments ?? this.roommatePayments,
      roommateActualPayments: roommateActualPayments ?? this.roommateActualPayments,
    );
  }
}
