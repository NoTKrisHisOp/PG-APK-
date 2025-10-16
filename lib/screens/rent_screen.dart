import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../utils/hive_boxes.dart';
import '../models/rent_model.dart';
import '../services/roommate_service.dart';

class RentScreen extends StatefulWidget {
  const RentScreen({super.key});

  @override
  State<RentScreen> createState() => _RentScreenState();
}

class _RentScreenState extends State<RentScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rent Tracker'),
      ),
      body: Column(
        children: [
          _buildSummaryCard(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                setState(() {});
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _getRentEntries().length,
                itemBuilder: (context, index) {
                  final rent = _getRentEntries()[index];
                  return _buildRentCard(rent);
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddRentDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  List<RentModel> _getRentEntries() {
    final rentBox = HiveBoxes.rentBoxInstance;
    final rents = rentBox.values.toList();
    rents.sort((a, b) => b.monthYear.compareTo(a.monthYear));
    return rents;
  }

  Widget _buildSummaryCard() {
    return Consumer<RoommateService>(
      builder: (context, roommateService, child) {
        final rents = _getRentEntries();
        final currentMonth = DateTime.now();
        final currentMonthRent = rents.where((rent) {
          return rent.monthYear.year == currentMonth.year &&
                 rent.monthYear.month == currentMonth.month;
        }).toList();

        final totalRent = currentMonthRent.isNotEmpty ? currentMonthRent.first.amount : 0.0;
        final isPaid = currentMonthRent.isNotEmpty && currentMonthRent.first.isPaid;
        final roommates = roommateService.activeRoommateNames;
        final rentPerPerson = roommates.isNotEmpty ? totalRent / roommates.length : 0.0;

        // Get current month bills
        final billBox = HiveBoxes.billBoxInstance;
        final currentMonthBills = billBox.values.where((bill) {
          return bill.date.year == currentMonth.year &&
                 bill.date.month == currentMonth.month;
        }).toList();

        final totalBills = currentMonthBills.fold<double>(0.0, (sum, bill) => sum + bill.amount);
        final billsPerPerson = roommates.isNotEmpty ? totalBills / roommates.length : 0.0;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This Month Summary',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rent Status',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      isPaid ? 'Paid' : 'Unpaid',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isPaid ? Colors.green : Colors.red,
                      ),
                    ),
                    Text(
                      '₹${totalRent.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Rent per Person',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      '₹${rentPerPerson.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Bills per Person',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      '₹${billsPerPerson.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Monthly Cost per Person:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.8),
                  ),
                ),
                Text(
                  '₹${(rentPerPerson + billsPerPerson).toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ],
            ),
            if (isPaid && currentMonthRent.isNotEmpty && currentMonthRent.first.paidBy != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.green[700], size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Rent paid by ${currentMonthRent.first.paidBy}. Each person owes ₹${rentPerPerson.toStringAsFixed(0)} to ${currentMonthRent.first.paidBy}.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
      },
    );
  }

  Widget _buildRentCard(RentModel rent) {
    final isCurrentMonth = _isCurrentMonth(rent.monthYear);
    
    return Consumer<RoommateService>(
      builder: (context, roommateService, child) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: rent.isFullyPaid ? Colors.green : Colors.orange,
              child: Icon(
                rent.isFullyPaid ? Icons.check : Icons.pending,
                color: Colors.white,
              ),
            ),
            title: Text(
              DateFormat('MMMM yyyy').format(rent.monthYear),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isCurrentMonth ? Theme.of(context).primaryColor : null,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Amount: ₹${rent.amount.toStringAsFixed(0)}'),
                if (rent.paidBy != null)
                  Text('Paid by: ${rent.paidBy}'),
                Text(
                  'Split: ₹${rent.splitAmount.toStringAsFixed(0)} per person',
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (rent.notes != null && rent.notes!.isNotEmpty)
                  Text(
                    'Notes: ${rent.notes}',
                    style: const TextStyle(fontSize: 12),
                  ),
                const SizedBox(height: 8),
                _buildPaymentStatus(rent),
              ],
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _showEditRentDialog(rent);
                } else if (value == 'delete') {
                  _showDeleteDialog(rent);
                } else if (value == 'payment') {
                  _showPaymentDialog(rent, roommateService);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'payment',
                  child: Row(
                    children: [
                      Icon(Icons.payment, size: 20),
                      SizedBox(width: 8),
                      Text('Manage Payments'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red, size: 20),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Person-wise Contributions:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Total: ₹${rent.totalActualPayments.toStringAsFixed(0)}/${rent.amount.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: rent.totalActualPayments >= rent.amount ? Colors.green : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...rent.roommates.map((roommate) {
                      return _buildPersonContributionCard(rent, roommate);
                    }).toList(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentStatus(RentModel rent) {
    final paidCount = rent.paidRoommates.length;
    final totalCount = rent.roommates.length;
    
    return Row(
      children: [
        Icon(
          rent.isFullyPaid ? Icons.check_circle : Icons.pending,
          color: rent.isFullyPaid ? Colors.green : Colors.orange,
          size: 16,
        ),
        const SizedBox(width: 4),
        Text(
          '$paidCount/$totalCount paid',
          style: TextStyle(
            color: rent.isFullyPaid ? Colors.green : Colors.orange,
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildPersonContributionCard(RentModel rent, String roommate) {
    return _PersonContributionCard(
      rent: rent,
      roommate: roommate,
      onPaymentUpdate: (amount) => _updatePersonPayment(rent, roommate, amount),
    );
  }

  void _updatePersonPayment(RentModel rent, String roommate, double amount) {
    // Update the original rent object's roommateActualPayments
    rent.roommateActualPayments[roommate] = amount;
    rent.save();
    setState(() {});
  }

  bool _isCurrentMonth(DateTime monthYear) {
    final now = DateTime.now();
    return monthYear.year == now.year && monthYear.month == now.month;
  }

  void _showPaymentDialog(RentModel rent, RoommateService roommateService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Manage Payments - ${DateFormat('MMMM yyyy').format(rent.monthYear)}'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Total Amount: ₹${rent.amount.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                'Per Person: ₹${rent.splitAmount.toStringAsFixed(0)}',
                style: TextStyle(color: Theme.of(context).primaryColor),
              ),
              const SizedBox(height: 16),
              ...rent.roommates.map((roommate) {
                final isPaid = rent.roommatePayments[roommate] == true;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isPaid ? Colors.green : Colors.red,
                      child: Icon(
                        isPaid ? Icons.check : Icons.pending,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(roommate),
                    trailing: Text(
                      '₹${rent.splitAmount.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onTap: () {
                      _toggleRoommatePayment(rent, roommate);
                    },
                  ),
                );
              }).toList(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _toggleRoommatePayment(RentModel rent, String roommate) {
    final updatedPayments = Map<String, bool>.from(rent.roommatePayments);
    updatedPayments[roommate] = !(updatedPayments[roommate] ?? false);
    
    final updatedRent = rent.copyWith(
      roommatePayments: updatedPayments,
      isPaid: updatedPayments.values.every((isPaid) => isPaid),
    );
    updatedRent.save();
    setState(() {});
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updatedPayments[roommate]! 
              ? '$roommate marked as paid' 
              : '$roommate marked as unpaid',
        ),
      ),
    );
  }

  void _showAddRentDialog() {
    _showRentDialog();
  }

  void _showEditRentDialog(RentModel rent) {
    _showRentDialog(rent: rent);
  }

  void _showRentDialog({RentModel? rent}) {
    final amountController = TextEditingController(
      text: rent?.amount.toString() ?? '',
    );
    final notesController = TextEditingController(
      text: rent?.notes ?? '',
    );
    
    DateTime selectedMonth = rent?.monthYear ?? DateTime.now();
    DateTime selectedPaymentDate = rent?.paymentDate ?? DateTime.now();
    String? selectedPaidBy = rent?.paidBy;
    List<String> selectedRoommates = [];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(rent == null ? 'Add Rent' : 'Edit Rent'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Rent Amount',
                    prefixText: '₹',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Month'),
                  subtitle: Text(DateFormat('MMMM yyyy').format(selectedMonth)),
                  trailing: const Icon(Icons.calendar_month),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedMonth,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setDialogState(() {
                        selectedMonth = DateTime(picked.year, picked.month);
                      });
                    }
                  },
                ),
                ListTile(
                  title: const Text('Payment Date'),
                  subtitle: Text(DateFormat('dd MMM yyyy').format(selectedPaymentDate)),
                  trailing: const Icon(Icons.calendar_month),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedPaymentDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setDialogState(() {
                        selectedPaymentDate = picked;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                Consumer<RoommateService>(
                  builder: (context, roommateService, child) {
                    final roommates = roommateService.activeRoommateNames;
                    
                    return DropdownButtonFormField<String?>(
                      value: selectedPaidBy,
                      decoration: const InputDecoration(
                        labelText: 'Paid By (Optional)',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Not specified'),
                        ),
                        ...roommates.map((roommate) {
                          return DropdownMenuItem<String?>(
                            value: roommate,
                            child: Text(roommate),
                          );
                        }).toList(),
                      ],
                      onChanged: (value) {
                        setDialogState(() {
                          selectedPaidBy = value;
                        });
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),
                Consumer<RoommateService>(
                  builder: (context, roommateService, child) {
                    final roommates = roommateService.activeRoommateNames;
                    
                    // Initialize selectedRoommates if not already set
                    if (selectedRoommates.isEmpty) {
                      selectedRoommates = List.from(rent?.roommates ?? roommates);
                    }
                    
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Roommates (Select who should pay):',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: roommates.map((roommate) {
                            final isSelected = selectedRoommates.contains(roommate);
                            return FilterChip(
                              label: Text(roommate),
                              selected: isSelected,
                              onSelected: (selected) {
                                setDialogState(() {
                                  if (selected) {
                                    selectedRoommates.add(roommate);
                                  } else {
                                    selectedRoommates.remove(roommate);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final amount = double.tryParse(amountController.text);
                if (amount != null && amount > 0) {
                  _saveRent(
                    rent: rent,
                    amount: amount,
                    monthYear: selectedMonth,
                    paymentDate: selectedPaymentDate,
                    notes: notesController.text.trim(),
                    paidBy: selectedPaidBy,
                    roommates: selectedRoommates,
                  );
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a valid amount')),
                  );
                }
              },
              child: Text(rent == null ? 'Add' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveRent({
    RentModel? rent,
    required double amount,
    required DateTime monthYear,
    required DateTime paymentDate,
    required String notes,
    String? paidBy,
    required List<String> roommates,
  }) {
    final rentBox = HiveBoxes.rentBoxInstance;
    
    if (rent == null) {
      // Add new rent
      final roommatePayments = <String, bool>{};
      final roommateActualPayments = <String, double>{};
      for (final roommate in roommates) {
        roommatePayments[roommate] = false; // Initially all unpaid
        roommateActualPayments[roommate] = 0.0; // Initially no payments
      }
      
      final newRent = RentModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        amount: amount,
        isPaid: false,
        paymentDate: paymentDate,
        monthYear: monthYear,
        notes: notes.isEmpty ? null : notes,
        paidBy: paidBy,
        roommates: roommates,
        roommatePayments: roommatePayments,
        roommateActualPayments: roommateActualPayments,
      );
      rentBox.add(newRent);
    } else {
      // Update existing rent - preserve existing payments for existing roommates
      final updatedRoommatePayments = <String, bool>{};
      final updatedRoommateActualPayments = <String, double>{};
      for (final roommate in roommates) {
        updatedRoommatePayments[roommate] = rent.roommatePayments[roommate] ?? false;
        updatedRoommateActualPayments[roommate] = rent.roommateActualPayments[roommate] ?? 0.0;
      }
      
      rent.copyWith(
        amount: amount,
        monthYear: monthYear,
        paymentDate: paymentDate,
        notes: notes.isEmpty ? null : notes,
        paidBy: paidBy,
        roommates: roommates,
        roommatePayments: updatedRoommatePayments,
        roommateActualPayments: updatedRoommateActualPayments,
      );
      rent.save();
    }
    
    setState(() {});
    
    // Schedule notification reminders for rent
    // final notificationService = NotificationService();
    // notificationService.scheduleRentReminders();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(rent == null ? 'Rent added successfully' : 'Rent updated successfully'),
      ),
    );
  }


  void _showDeleteDialog(RentModel rent) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Rent'),
        content: Text(
          'Are you sure you want to delete rent for ${DateFormat('MMMM yyyy').format(rent.monthYear)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              rent.delete();
              Navigator.pop(context);
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Rent deleted successfully')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _PersonContributionCard extends StatefulWidget {
  final RentModel rent;
  final String roommate;
  final Function(double) onPaymentUpdate;

  const _PersonContributionCard({
    required this.rent,
    required this.roommate,
    required this.onPaymentUpdate,
  });

  @override
  State<_PersonContributionCard> createState() => _PersonContributionCardState();
}

class _PersonContributionCardState extends State<_PersonContributionCard> {
  late TextEditingController _controller;
  double _currentAmount = 0.0;

  @override
  void initState() {
    super.initState();
    _currentAmount = widget.rent.getActualPaymentFor(widget.roommate);
    _controller = TextEditingController(
      text: _currentAmount > 0 ? _currentAmount.toStringAsFixed(0) : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final actualPayment = widget.rent.getActualPaymentFor(widget.roommate);
    final status = widget.rent.getPaymentStatusFor(widget.roommate);
    final isFullyPaid = actualPayment >= widget.rent.splitAmount;
    
    // Update controller if the amount changed externally
    if (actualPayment != _currentAmount) {
      _currentAmount = actualPayment;
      _controller.text = actualPayment > 0 ? actualPayment.toStringAsFixed(0) : '';
    }
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: isFullyPaid ? Colors.green : Colors.orange,
                  child: Icon(
                    isFullyPaid ? Icons.check : Icons.person,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.roommate,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Share: ₹${widget.rent.splitAmount.toStringAsFixed(0)}',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isFullyPaid ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: isFullyPaid ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Amount Paid',
                      hintText: '0',
                      prefixText: '₹',
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onChanged: (value) {
                      final amount = double.tryParse(value) ?? 0.0;
                      _currentAmount = amount;
                      widget.onPaymentUpdate(amount);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    _controller.text = widget.rent.splitAmount.toStringAsFixed(0);
                    _currentAmount = widget.rent.splitAmount;
                    widget.onPaymentUpdate(widget.rent.splitAmount);
                  },
                  icon: const Icon(Icons.check_circle),
                  color: Colors.green,
                  tooltip: 'Mark as fully paid',
                ),
                IconButton(
                  onPressed: () {
                    _controller.clear();
                    _currentAmount = 0.0;
                    widget.onPaymentUpdate(0.0);
                  },
                  icon: const Icon(Icons.clear),
                  color: Colors.red,
                  tooltip: 'Clear payment',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
