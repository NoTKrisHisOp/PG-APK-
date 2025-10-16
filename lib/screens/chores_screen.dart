import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../utils/hive_boxes.dart';
import '../models/chore_model.dart';
import '../services/roommate_service.dart';
import 'package:provider/provider.dart';
import '../services/sync_service.dart';

class AnimatedCounter extends StatefulWidget {
  final int value;
  final Duration duration;
  final Curve curve;
  final TextStyle? style;

  const AnimatedCounter({
    Key? key,
    required this.value,
    required this.duration,
    this.curve = Curves.linear,
    this.style,
  }) : super(key: key);

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _currentValue = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _animation = Tween<double>(
      begin: 0,
      end: widget.value.toDouble(),
    ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));
    
    _animation.addListener(() {
      setState(() {
        _currentValue = _animation.value.round();
      });
    });
    
    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _animation = Tween<double>(
        begin: _currentValue.toDouble(),
        end: widget.value.toDouble(),
      ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      '$_currentValue',
      style: widget.style,
    );
  }
}

class ChoresScreen extends StatefulWidget {
  const ChoresScreen({super.key});

  @override
  State<ChoresScreen> createState() => _ChoresScreenState();
}

class _ChoresScreenState extends State<ChoresScreen> {
  String _selectedRoommate = 'You';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chores Manager'),
        actions: [
          IconButton(
            icon: const Icon(Icons.people),
            onPressed: () {
              Navigator.pushNamed(context, '/roommates');
            },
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
                itemCount: _getChores().length,
                itemBuilder: (context, index) {
                  final chore = _getChores()[index];
                  return AnimatedContainer(
                    duration: Duration(milliseconds: 300 + (index * 100)),
                    curve: Curves.easeOutBack,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(1.0, 0.0),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation,
                        curve: Interval(
                          index * 0.1,
                          1.0,
                          curve: Curves.easeOutBack,
                        ),
                      )),
                      child: FadeTransition(
                        opacity: Tween<double>(
                          begin: 0.0,
                          end: 1.0,
                        ).animate(CurvedAnimation(
                          parent: ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation,
                          curve: Interval(
                            index * 0.1,
                            1.0,
                            curve: Curves.easeOut,
                          ),
                        )),
                        child: _buildChoreCard(chore),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.elasticOut,
        child: FloatingActionButton.extended(
          onPressed: () => _showAddChoreDialog(),
          icon: const Icon(Icons.add),
          label: const Text('Add Chore'),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
        ),
      ),
      
    );
  }

  List<ChoreModel> _getChores() {
    final choreBox = HiveBoxes.choreBoxInstance;
    final chores = choreBox.values.toList();
    chores.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return chores;
  }

  Widget _buildSummaryCard() {
    final chores = _getChores();
    final totalChores = chores.length;
    final completedChores = chores.where((chore) => chore.isCompleted).length;
    final pendingChores = totalChores - completedChores;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chores Summary',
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
                      'Total Chores',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                      ),
                    ),
                    AnimatedCounter(
                      value: totalChores,
                      duration: const Duration(milliseconds: 1000),
                      curve: Curves.easeOutBack,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Completed',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                      ),
                    ),
                    AnimatedCounter(
                      value: completedChores,
                      duration: const Duration(milliseconds: 1200),
                      curve: Curves.easeOutBack,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Pending',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                      ),
                    ),
                    AnimatedCounter(
                      value: pendingChores,
                      duration: const Duration(milliseconds: 1400),
                      curve: Curves.easeOutBack,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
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
  }

  Widget _buildChoreCard(ChoreModel chore) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: chore.isCompleted ? 2 : 8,
        shadowColor: chore.isCompleted ? Colors.green.withOpacity(0.3) : Colors.orange.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: chore.isCompleted 
                ? LinearGradient(
                    colors: [Colors.green.shade50, Colors.white],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : LinearGradient(
                    colors: [Colors.white, Colors.orange.withOpacity(0.05)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
          ),
          child: ListTile(
        leading: CircleAvatar(
          backgroundColor: chore.isCompleted ? Colors.green : Colors.orange,
          child: Icon(
            chore.isCompleted ? Icons.check : Icons.pending,
            color: Colors.white,
          ),
        ),
        title: Text(
          chore.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: chore.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(chore.description),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.person,
                  size: 16,
                  color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                ),
                const SizedBox(width: 4),
                Text(
                  chore.assignedTo,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                  ),
                ),
                const SizedBox(width: 16),
                Icon(
                  _getFrequencyIcon(chore.frequency),
                  size: 16,
                  color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                ),
                const SizedBox(width: 4),
                Text(
                  chore.frequency.name.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                  ),
                ),
              ],
            ),
            if (chore.isCompleted && chore.completedAt != null)
              Text(
                'Completed: ${DateFormat('dd MMM yyyy').format(chore.completedAt!)}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.green[700],
                ),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                chore.isCompleted ? Icons.undo : Icons.check,
                color: chore.isCompleted ? Colors.orange : Colors.green,
              ),
              onPressed: () => _toggleChoreStatus(chore),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _showEditChoreDialog(chore);
                } else if (value == 'delete') {
                  _showDeleteDialog(chore);
                }
              },
              itemBuilder: (context) => [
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
          ],
        ),
          ),
        ),
      ),
    );
  }

  IconData _getFrequencyIcon(ChoreFrequency frequency) {
    switch (frequency) {
      case ChoreFrequency.daily:
        return Icons.today;
      case ChoreFrequency.weekly:
        return Icons.date_range;
      case ChoreFrequency.monthly:
        return Icons.calendar_month;
    }
  }

  void _showAddChoreDialog() {
    _showChoreDialog();
  }

  void _showEditChoreDialog(ChoreModel chore) {
    _showChoreDialog(chore: chore);
  }

  void _showChoreDialog({ChoreModel? chore}) {
    final titleController = TextEditingController(
      text: chore?.title ?? '',
    );
    final descriptionController = TextEditingController(
      text: chore?.description ?? '',
    );
    
    String selectedRoommate = chore?.assignedTo ?? _selectedRoommate;
    ChoreFrequency selectedFrequency = chore?.frequency ?? ChoreFrequency.daily;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(chore == null ? 'Add Chore' : 'Edit Chore'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Chore Title',
                    hintText: 'e.g., Clean Kitchen, Take Out Trash',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Additional details...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                Consumer<RoommateService>(
                  builder: (context, roommateService, child) {
                    final roommates = roommateService.activeRoommateNames;
                    if (!roommates.contains(selectedRoommate)) {
                      selectedRoommate = roommates.isNotEmpty ? roommates.first : 'You';
                    }
                    
                    return DropdownButtonFormField<String>(
                      value: selectedRoommate,
                      decoration: const InputDecoration(
                        labelText: 'Assigned To',
                        border: OutlineInputBorder(),
                      ),
                      items: roommates.map((roommate) {
                        return DropdownMenuItem(
                          value: roommate,
                          child: Text(roommate),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedRoommate = value!;
                        });
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<ChoreFrequency>(
                  value: selectedFrequency,
                  decoration: const InputDecoration(
                    labelText: 'Frequency',
                    border: OutlineInputBorder(),
                  ),
                  items: ChoreFrequency.values.map((frequency) {
                    return DropdownMenuItem(
                      value: frequency,
                      child: Text(frequency.name.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedFrequency = value!;
                    });
                  },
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
                final title = titleController.text.trim();
                final description = descriptionController.text.trim();
                if (title.isNotEmpty) {
                  _saveChore(
                    chore: chore,
                    title: title,
                    description: description,
                    assignedTo: selectedRoommate,
                    frequency: selectedFrequency,
                  );
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a title')),
                  );
                }
              },
              child: Text(chore == null ? 'Add' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveChore({
    ChoreModel? chore,
    required String title,
    required String description,
    required String assignedTo,
    required ChoreFrequency frequency,
  }) {
    final choreBox = HiveBoxes.choreBoxInstance;
    final sync = context.read<SyncService>();
    
    if (chore == null) {
      // Add new chore
      final newChore = ChoreModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: description,
        isCompleted: false,
        createdAt: DateTime.now(),
        assignedTo: assignedTo,
        frequency: frequency,
      );
      choreBox.add(newChore);
      sync.upsertChore(newChore);
    } else {
      // Update existing chore
      chore.copyWith(
        title: title,
        description: description,
        assignedTo: assignedTo,
        frequency: frequency,
      );
      chore.save();
      sync.upsertChore(chore);
    }
    
    setState(() {});
    
    // Schedule notification reminders for chores
    // final notificationService = NotificationService();
    // notificationService.scheduleChoreReminders();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(chore == null ? 'Chore added successfully' : 'Chore updated successfully'),
      ),
    );
  }

  void _toggleChoreStatus(ChoreModel chore) {
    final updatedChore = chore.copyWith(
      isCompleted: !chore.isCompleted,
      completedAt: chore.isCompleted ? null : DateTime.now(),
    );
    chore
      ..isCompleted = updatedChore.isCompleted
      ..completedAt = updatedChore.completedAt
      ..save();
    context.read<SyncService>().upsertChore(chore);
    setState(() {});
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updatedChore.isCompleted 
              ? 'Chore marked as completed' 
              : 'Chore marked as pending',
        ),
      ),
    );
  }

  void _showDeleteDialog(ChoreModel chore) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Chore'),
        content: Text('Are you sure you want to delete "${chore.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              chore.delete();
              context.read<SyncService>().deleteChore(chore.id);
              Navigator.pop(context);
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Chore deleted successfully')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

}
