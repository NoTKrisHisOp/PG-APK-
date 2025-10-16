import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../utils/hive_boxes.dart';
import '../models/bill_model.dart';
import '../models/roommate_model.dart';
import '../services/roommate_service.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  String _selectedRoommate = 'You';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final roommateService = Provider.of<RoommateService>(context, listen: false);
      if (roommateService.activeRoommateNames.isNotEmpty) {
        setState(() {
          _selectedRoommate = roommateService.activeRoommateNames.first;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bills Manager'),
        actions: [
          IconButton(
            icon: const Icon(Icons.people),
            onPressed: _showRoommatesDialog,
          ),
        ],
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
                itemCount: _getBills().length,
                itemBuilder: (context, index) {
                  final bill = _getBills()[index];
                  return _buildBillCard(bill);
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddBillDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  List<BillModel> _getBills() {
    final billBox = HiveBoxes.billBoxInstance;
    final bills = billBox.values.toList();
    bills.sort((a, b) => b.date.compareTo(a.date));
    return bills;
  }

  Widget _buildSummaryCard() {
    return Consumer<RoommateService>(
      builder: (context, roommateService, child) {
        final bills = _getBills();
        final currentMonth = DateTime.now();
        final currentMonthBills = bills.where((bill) {
          return bill.date.year == currentMonth.year &&
                 bill.date.month == currentMonth.month;
        }).toList();

        final totalAmount = currentMonthBills.fold<double>(
          0.0, 
          (sum, bill) => sum + bill.amount,
        );

        final yourShare = currentMonthBills.fold<double>(
          0.0, 
          (sum, bill) => sum + bill.splitAmount,
        );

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
                      'Total Bills',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      '₹${totalAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Your Share',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      '₹${yourShare.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
      },
    );
  }

  Widget _buildBillCard(BillModel bill) {
    return Consumer<RoommateService>(
      builder: (context, roommateService, child) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: bill.isFullyPaid ? Colors.green : Colors.orange,
              child: Icon(
                bill.isFullyPaid ? Icons.check : Icons.pending,
                color: Colors.white,
              ),
            ),
            title: Text(
              bill.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Amount: ₹${bill.amount.toStringAsFixed(0)}'),
                Text('Paid by: ${bill.paidBy}'),
                Text('Date: ${DateFormat('dd MMM yyyy').format(bill.date)}'),
                Text(
                  'Split: ₹${bill.splitAmount.toStringAsFixed(0)} per person',
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (bill.notes != null && bill.notes!.isNotEmpty)
                  Text(
                    'Notes: ${bill.notes}',
                    style: const TextStyle(fontSize: 12),
                  ),
                const SizedBox(height: 8),
                _buildPaymentStatus(bill),
              ],
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _showBillDialog(bill: bill);
                } else if (value == 'delete') {
                  _showDeleteDialog(bill);
                } else if (value == 'payment') {
                  _showPaymentDialog(bill, roommateService);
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
                const Text(
                  'Payment Status:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...bill.roommates.map((roommate) {
                  final isPaid = bill.roommatePayments[roommate] == true;
                  return ListTile(
                    dense: true,
                    leading: Icon(
                      isPaid ? Icons.check_circle : Icons.pending,
                      color: isPaid ? Colors.green : Colors.red,
                    ),
                    title: Text(roommate),
                    subtitle: Text(
                      isPaid ? 'Paid ₹${bill.splitAmount.toStringAsFixed(0)}' : 'Pending ₹${bill.splitAmount.toStringAsFixed(0)}',
                    ),
                    trailing: TextButton(
                      onPressed: () {
                        if (isPaid) {
                          bill.markRoommateUnpaid(roommate);
                        } else {
                          bill.markRoommatePaid(roommate);
                        }
                        bill.save();
                        setState(() {});
                      },
                      child: Text(isPaid ? 'Mark Unpaid' : 'Mark Paid'),
                    ),
                  );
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

  Widget _buildPaymentStatus(BillModel bill) {
    final paidCount = bill.paidRoommates.length;
    final totalCount = bill.roommates.length;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bill.isFullyPaid ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: bill.isFullyPaid ? Colors.green : Colors.orange,
          width: 1,
        ),
      ),
      child: Text(
        bill.isFullyPaid 
            ? '✅ Fully Paid ($paidCount/$totalCount)'
            : '⏳ Partially Paid ($paidCount/$totalCount)',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: bill.isFullyPaid ? Colors.green[700] : Colors.orange[700],
        ),
      ),
    );
  }

  void _showPaymentDialog(BillModel bill, RoommateService roommateService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Manage Payments - ${bill.title}'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Total Amount: ₹${bill.amount.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                'Per Person: ₹${bill.splitAmount.toStringAsFixed(0)}',
                style: TextStyle(color: Theme.of(context).primaryColor),
              ),
              const SizedBox(height: 16),
              ...bill.roommates.map((roommate) {
                final isPaid = bill.roommatePayments[roommate] == true;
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
                    subtitle: Text(
                      isPaid ? 'Paid ₹${bill.splitAmount.toStringAsFixed(0)}' : 'Pending ₹${bill.splitAmount.toStringAsFixed(0)}',
                    ),
                    trailing: ElevatedButton(
                      onPressed: () {
                        if (isPaid) {
                          bill.markRoommateUnpaid(roommate);
                        } else {
                          bill.markRoommatePaid(roommate);
                        }
                        bill.save();
                        Navigator.pop(context);
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isPaid 
                                  ? '${roommate} marked as unpaid'
                                  : '${roommate} marked as paid',
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isPaid ? Colors.red : Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(isPaid ? 'Mark Unpaid' : 'Mark Paid'),
                    ),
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

  void _showAddBillDialog() {
    _showBillDialog();
  }

  void _showBillDialog({BillModel? bill}) {
    final titleController = TextEditingController(
      text: bill?.title ?? '',
    );
    final amountController = TextEditingController(
      text: bill?.amount.toString() ?? '',
    );
    final notesController = TextEditingController(
      text: bill?.notes ?? '',
    );
    
    String selectedPaidBy = bill?.paidBy ?? _selectedRoommate;
    DateTime selectedDate = bill?.date ?? DateTime.now();
    List<String> selectedRoommates = List.from(bill?.roommates ?? []);

    showDialog(
      context: context,
      builder: (context) => Consumer<RoommateService>(
        builder: (context, roommateService, child) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: Text(bill == null ? 'Add Bill' : 'Edit Bill'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'Bill Title',
                          hintText: 'e.g., Electricity, Water, Groceries',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Amount',
                          prefixText: '₹',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedPaidBy,
                        decoration: const InputDecoration(
                          labelText: 'Paid By',
                          border: OutlineInputBorder(),
                        ),
                        items: roommateService.activeRoommateNames.map((roommate) {
                          return DropdownMenuItem(
                            value: roommate,
                            child: Text(roommate),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedPaidBy = value!;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      ListTile(
                        title: const Text('Date'),
                        subtitle: Text(DateFormat('dd MMM yyyy').format(selectedDate)),
                        trailing: const Icon(Icons.calendar_month),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setDialogState(() {
                              selectedDate = picked;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      ExpansionTile(
                        title: const Text('Split Among Roommates'),
                        subtitle: Text('${selectedRoommates.length} selected'),
                        children: [
                          ...roommateService.activeRoommateNames.map((roommate) {
                            return CheckboxListTile(
                              title: Text(roommate),
                              value: selectedRoommates.contains(roommate),
                              onChanged: (value) {
                                setDialogState(() {
                                  if (value == true) {
                                    selectedRoommates.add(roommate);
                                  } else {
                                    selectedRoommates.remove(roommate);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ],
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
                      if (amount != null && amount > 0 && selectedRoommates.isNotEmpty) {
                        _saveBill(
                          bill: bill,
                          title: titleController.text.trim(),
                          amount: amount,
                          paidBy: selectedPaidBy,
                          date: selectedDate,
                          roommates: selectedRoommates,
                          notes: notesController.text.trim(),
                        );
                        Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please enter valid amount and select at least one roommate'),
                          ),
                        );
                      }
                    },
                    child: Text(bill == null ? 'Add' : 'Update'),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  void _saveBill({
    BillModel? bill,
    required String title,
    required double amount,
    required String paidBy,
    required DateTime date,
    required List<String> roommates,
    required String notes,
  }) {
    final billBox = HiveBoxes.billBoxInstance;
    
    if (bill == null) {
      // Add new bill
      final roommatePayments = <String, bool>{};
      for (final roommate in roommates) {
        roommatePayments[roommate] = false; // Initially all unpaid
      }
      
      final newBill = BillModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        amount: amount,
        paidBy: paidBy,
        date: date,
        roommates: roommates,
        notes: notes.isEmpty ? null : notes,
        roommatePayments: roommatePayments,
      );
      billBox.add(newBill);
    } else {
      // Update existing bill - preserve existing payments for existing roommates
      final updatedRoommatePayments = <String, bool>{};
      for (final roommate in roommates) {
        updatedRoommatePayments[roommate] = bill.roommatePayments[roommate] ?? false;
      }
      
      bill.copyWith(
        title: title,
        amount: amount,
        paidBy: paidBy,
        date: date,
        roommates: roommates,
        notes: notes.isEmpty ? null : notes,
        roommatePayments: updatedRoommatePayments,
      );
      bill.save();
    }
    
    setState(() {});
    
    // Schedule notification reminders for the bill
    // final notificationService = NotificationService();
    // notificationService.scheduleBillReminders();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(bill == null ? 'Bill added successfully' : 'Bill updated successfully'),
      ),
    );
  }

  void _showDeleteDialog(BillModel bill) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Bill'),
        content: Text('Are you sure you want to delete "${bill.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              bill.delete();
              Navigator.pop(context);
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Bill deleted successfully')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showRoommatesDialog() {
    showDialog(
      context: context,
      builder: (context) => Consumer<RoommateService>(
        builder: (context, roommateService, child) {
          return AlertDialog(
            title: const Text('Manage Roommates'),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildAddRoommateSection(roommateService),
                  const SizedBox(height: 16),
                  _buildRoommatesList(roommateService),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAddRoommateSection(RoommateService roommateService) {
    final nameController = TextEditingController();
    
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Add New Roommate',
              hintText: 'Enter name',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                roommateService.addRoommate(value.trim());
                nameController.clear();
              }
            },
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: () {
            final name = nameController.text.trim();
            if (name.isNotEmpty) {
              roommateService.addRoommate(name);
              nameController.clear();
            }
          },
          icon: const Icon(Icons.add),
          style: IconButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildRoommatesList(RoommateService roommateService) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: roommateService.roommates.length,
      itemBuilder: (context, index) {
        final roommate = roommateService.roommates[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: roommate.isActive 
                  ? Theme.of(context).primaryColor 
                  : Colors.grey,
              child: Text(
                roommate.name[0].toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              roommate.name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: roommate.isActive ? null : Colors.grey,
              ),
            ),
            subtitle: Text(
              roommate.isActive ? 'Active' : 'Inactive',
              style: TextStyle(
                color: roommate.isActive ? Colors.green : Colors.red,
                fontSize: 12,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (roommate.name != 'You') ...[
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20),
                    onPressed: () => _showEditRoommateDialog(roommate, roommateService),
                    tooltip: 'Edit name',
                  ),
                  IconButton(
                    icon: Icon(
                      roommate.isActive ? Icons.pause : Icons.play_arrow,
                      size: 20,
                    ),
                    onPressed: () => roommateService.toggleRoommateStatus(roommate),
                    tooltip: roommate.isActive ? 'Deactivate' : 'Activate',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                    onPressed: () => _showDeleteRoommateDialog(roommate, roommateService),
                    tooltip: 'Delete',
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditRoommateDialog(RoommateModel roommate, RoommateService roommateService) {
    final nameController = TextEditingController(text: roommate.name);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Roommate'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Roommate Name',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newName = nameController.text.trim();
              if (newName.isNotEmpty && newName != roommate.name) {
                roommateService.updateRoommate(roommate, newName);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Roommate name updated')),
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showDeleteRoommateDialog(RoommateModel roommate, RoommateService roommateService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Roommate'),
        content: Text('Are you sure you want to delete "${roommate.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              roommateService.deleteRoommate(roommate);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${roommate.name} deleted')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
