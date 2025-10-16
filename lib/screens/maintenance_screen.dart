import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../utils/hive_boxes.dart';
import '../models/maintenance_model.dart';
import '../services/roommate_service.dart';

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

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  String _selectedRoommate = 'You';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance Log'),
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
                itemCount: _getMaintenanceIssues().length,
                itemBuilder: (context, index) {
                  final issue = _getMaintenanceIssues()[index];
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
                        child: _buildMaintenanceCard(issue),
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
          onPressed: () => _showAddMaintenanceDialog(),
          icon: const Icon(Icons.add),
          label: const Text('Report Issue'),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  List<MaintenanceModel> _getMaintenanceIssues() {
    final maintenanceBox = HiveBoxes.maintenanceBoxInstance;
    final issues = maintenanceBox.values.toList();
    issues.sort((a, b) => b.reportedDate.compareTo(a.reportedDate));
    return issues;
  }

  Widget _buildSummaryCard() {
    final issues = _getMaintenanceIssues();
    final totalIssues = issues.length;
    final openIssues = issues.where((issue) => !issue.isFixed).length;
    final fixedIssues = totalIssues - openIssues;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Maintenance Summary',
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
                      'Total Issues',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                      ),
                    ),
                    AnimatedCounter(
                      value: totalIssues,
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
                      'Fixed',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                      ),
                    ),
                    AnimatedCounter(
                      value: fixedIssues,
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
                      'Open',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                      ),
                    ),
                    AnimatedCounter(
                      value: openIssues,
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

  Widget _buildMaintenanceCard(MaintenanceModel issue) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: issue.isFixed ? 2 : 8,
        shadowColor: issue.isFixed ? Colors.green.withOpacity(0.3) : _getPriorityColor(issue.priority).withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: issue.isFixed 
                ? LinearGradient(
                    colors: [Colors.green.shade50, Colors.white],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : LinearGradient(
                    colors: [Colors.white, _getPriorityColor(issue.priority).withOpacity(0.05)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
          ),
          child: ListTile(
            leading: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.elasticOut,
              child: CircleAvatar(
                backgroundColor: issue.isFixed ? Colors.green : _getPriorityColor(issue.priority),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Icon(
                    issue.isFixed ? Icons.check : Icons.build,
                    color: Colors.white,
                    key: ValueKey(issue.isFixed),
                  ),
                ),
              ),
            ),
            title: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: issue.isFixed ? Colors.green.shade700 : null,
                decoration: issue.isFixed ? TextDecoration.lineThrough : null,
              ),
              child: Text(issue.title),
            ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(issue.description),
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
                  'Reported by: ${issue.reportedBy}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(issue.priority).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    issue.priority.name.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: _getPriorityColor(issue.priority),
                    ),
                  ),
                ),
              ],
            ),
            Text(
              'Reported: ${DateFormat('dd MMM yyyy').format(issue.reportedDate)}',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
              ),
            ),
            if (issue.isFixed && issue.fixedDate != null)
              Text(
                'Fixed: ${DateFormat('dd MMM yyyy').format(issue.fixedDate!)}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.green[700],
                ),
              ),
            if (issue.fixedBy != null)
              Text(
                'Fixed by: ${issue.fixedBy}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.green[700],
                ),
              ),
            if (issue.notes != null && issue.notes!.isNotEmpty)
              Text(
                'Notes: ${issue.notes}',
                style: const TextStyle(fontSize: 12),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                issue.isFixed ? Icons.undo : Icons.check,
                color: issue.isFixed ? Colors.orange : Colors.green,
              ),
              onPressed: () => _toggleMaintenanceStatus(issue),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _showEditMaintenanceDialog(issue);
                } else if (value == 'delete') {
                  _showDeleteDialog(issue);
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

  Color _getPriorityColor(MaintenancePriority priority) {
    switch (priority) {
      case MaintenancePriority.low:
        return Colors.green;
      case MaintenancePriority.medium:
        return Colors.orange;
      case MaintenancePriority.high:
        return Colors.red;
      case MaintenancePriority.urgent:
        return Colors.purple;
    }
  }

  void _showAddMaintenanceDialog() {
    _showMaintenanceDialog();
  }

  void _showEditMaintenanceDialog(MaintenanceModel issue) {
    _showMaintenanceDialog(issue: issue);
  }

  void _showMaintenanceDialog({MaintenanceModel? issue}) {
    final titleController = TextEditingController(
      text: issue?.title ?? '',
    );
    final descriptionController = TextEditingController(
      text: issue?.description ?? '',
    );
    final notesController = TextEditingController(
      text: issue?.notes ?? '',
    );
    
    String selectedRoommate = issue?.reportedBy ?? _selectedRoommate;
    MaintenancePriority selectedPriority = issue?.priority ?? MaintenancePriority.medium;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(issue == null ? 'Report Issue' : 'Edit Issue'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Issue Title',
                    hintText: 'e.g., Leaking Tap, Broken Fan',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Describe the issue in detail...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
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
                        labelText: 'Reported By',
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
                DropdownButtonFormField<MaintenancePriority>(
                  value: selectedPriority,
                  decoration: const InputDecoration(
                    labelText: 'Priority',
                    border: OutlineInputBorder(),
                  ),
                  items: MaintenancePriority.values.map((priority) {
                    return DropdownMenuItem(
                      value: priority,
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: _getPriorityColor(priority),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(priority.name.toUpperCase()),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedPriority = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Additional Notes (Optional)',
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
                final title = titleController.text.trim();
                final description = descriptionController.text.trim();
                if (title.isNotEmpty && description.isNotEmpty) {
                  _saveMaintenance(
                    issue: issue,
                    title: title,
                    description: description,
                    reportedBy: selectedRoommate,
                    priority: selectedPriority,
                    notes: notesController.text.trim(),
                  );
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill in all required fields')),
                  );
                }
              },
              child: Text(issue == null ? 'Report' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveMaintenance({
    MaintenanceModel? issue,
    required String title,
    required String description,
    required String reportedBy,
    required MaintenancePriority priority,
    required String notes,
  }) {
    final maintenanceBox = HiveBoxes.maintenanceBoxInstance;
    
    if (issue == null) {
      // Add new maintenance issue
      final newIssue = MaintenanceModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: description,
        isFixed: false,
        reportedDate: DateTime.now(),
        reportedBy: reportedBy,
        priority: priority,
        notes: notes.isEmpty ? null : notes,
      );
      maintenanceBox.add(newIssue);
    } else {
      // Update existing issue
      issue.copyWith(
        title: title,
        description: description,
        reportedBy: reportedBy,
        priority: priority,
        notes: notes.isEmpty ? null : notes,
      );
      issue.save();
    }
    
    setState(() {});
    
    // Schedule notification reminders for maintenance
    // final notificationService = NotificationService();
    // notificationService.scheduleMaintenanceReminders();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(issue == null ? 'Issue reported successfully' : 'Issue updated successfully'),
      ),
    );
  }

  void _toggleMaintenanceStatus(MaintenanceModel issue) {
    final roommateService = Provider.of<RoommateService>(context, listen: false);
    final currentUser = roommateService.activeRoommateNames.isNotEmpty 
        ? roommateService.activeRoommateNames.first 
        : 'You';
        
    final updatedIssue = issue.copyWith(
      isFixed: !issue.isFixed,
      fixedDate: issue.isFixed ? null : DateTime.now(),
      fixedBy: issue.isFixed ? null : currentUser,
    );
    issue.save();
    setState(() {});
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updatedIssue.isFixed 
              ? 'Issue marked as fixed' 
              : 'Issue marked as open',
        ),
      ),
    );
  }

  void _showDeleteDialog(MaintenanceModel issue) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Issue'),
        content: Text('Are you sure you want to delete "${issue.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              issue.delete();
              Navigator.pop(context);
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Issue deleted successfully')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

}
