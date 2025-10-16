import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/sync_service.dart';
import 'package:provider/provider.dart';
import '../utils/hive_boxes.dart';
import '../main.dart';
import '../services/roommate_service.dart';
import 'rent_screen.dart';
import 'bills_screen.dart';
import 'chores_screen.dart';
import 'maintenance_screen.dart';
import 'notes_screen.dart';
import 'room_management_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Siddu'),
        actions: [
          Consumer<SyncService>(
            builder: (context, sync, _) {
              final currentGroup = sync.groupId ?? '';
              return IconButton(
                tooltip: currentGroup.isEmpty ? 'Set PG Code' : 'PG: $currentGroup',
                icon: const Icon(Icons.group),
                onPressed: () async {
                  final controller = TextEditingController(text: currentGroup);
                  await showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Set PG Code'),
                      content: TextField(
                        controller: controller,
                        decoration: const InputDecoration(
                          labelText: 'Group ID',
                          hintText: 'e.g., your-flat-code',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            final newId = controller.text.trim();
                            await context.read<SyncService>().setGroupId(newId);
                            if (mounted) Navigator.pop(context);
                            setState(() {});
                          },
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          Consumer<ThemeNotifier>(
            builder: (context, themeNotifier, child) {
              return IconButton(
                icon: Icon(
                  themeNotifier.themeMode == ThemeMode.dark
                      ? Icons.light_mode
                      : Icons.dark_mode,
                ),
                onPressed: () => themeNotifier.toggleTheme(),
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'clear_data') {
                _showClearDataDialog();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'clear_data',
                child: Row(
                  children: [
                    Icon(Icons.delete_forever, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Clear All Data'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Dashboard',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildSummaryCards(),
              const SizedBox(height: 24),
              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildQuickActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildRentCard()),
            const SizedBox(width: 12),
            Expanded(child: _buildBillsCard()),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildChoresCard()),
            const SizedBox(width: 12),
            Expanded(child: _buildMaintenanceCard()),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildNotesCard()),
            const SizedBox(width: 12),
            Expanded(child: _buildRoomManagementCard()),
          ],
        ),
      ],
    );
  }

  Widget _buildRentCard() {
    final rentBox = HiveBoxes.rentBoxInstance;
    final currentMonth = DateTime.now();
    final currentMonthRent = rentBox.values.where((rent) {
      return rent.monthYear.year == currentMonth.year &&
             rent.monthYear.month == currentMonth.month;
    }).toList();

    final isPaid = currentMonthRent.isNotEmpty && currentMonthRent.first.isPaid;
    final amount = currentMonthRent.isNotEmpty ? currentMonthRent.first.amount : 0.0;

    return _buildSummaryCard(
      title: 'Rent Status',
      icon: Icons.home,
      color: isPaid ? Colors.green : Colors.red,
      subtitle: isPaid 
          ? 'Paid - ₹${amount.toStringAsFixed(0)}'
          : amount > 0 
              ? 'Unpaid - ₹${amount.toStringAsFixed(0)}'
              : 'No rent added',
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const RentScreen()),
      ),
    );
  }

  Widget _buildBillsCard() {
    final billBox = HiveBoxes.billBoxInstance;
    final currentMonth = DateTime.now();
    final currentMonthBills = billBox.values.where((bill) {
      return bill.date.year == currentMonth.year &&
             bill.date.month == currentMonth.month;
    }).toList();

    final totalAmount = currentMonthBills.fold<double>(
      0.0, 
      (sum, bill) => sum + bill.amount,
    );

    return _buildSummaryCard(
      title: 'Bills This Month',
      icon: Icons.receipt,
      color: Colors.blue,
      subtitle: '₹${totalAmount.toStringAsFixed(0)} total',
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const BillsScreen()),
      ),
    );
  }

  Widget _buildChoresCard() {
    final choreBox = HiveBoxes.choreBoxInstance;
    final totalChores = choreBox.length;
    final completedChores = choreBox.values.where((chore) => chore.isCompleted).length;
    final pendingChores = totalChores - completedChores;

    return _buildSummaryCard(
      title: 'Chores',
      icon: Icons.task_alt,
      color: pendingChores > 0 ? Colors.orange : Colors.green,
      subtitle: '$completedChores/$totalChores completed',
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ChoresScreen()),
      ),
    );
  }

  Widget _buildMaintenanceCard() {
    final maintenanceBox = HiveBoxes.maintenanceBoxInstance;
    final openIssues = maintenanceBox.values.where((issue) => !issue.isFixed).length;

    return _buildSummaryCard(
      title: 'Maintenance',
      icon: Icons.build,
      color: openIssues > 0 ? Colors.red : Colors.green,
      subtitle: '$openIssues open issues',
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const MaintenanceScreen()),
      ),
    );
  }

  Widget _buildNotesCard() {
    final noteBox = HiveBoxes.noteBoxInstance;
    final totalNotes = noteBox.length;
    final pinnedNotes = noteBox.values.where((note) => note.isPinned).length;

    return _buildSummaryCard(
      title: 'Notes & Reminders',
      icon: Icons.note,
      color: Colors.purple,
      subtitle: '$totalNotes notes ($pinnedNotes pinned)',
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const NotesScreen()),
      ),
    );
  }

  Widget _buildRoomManagementCard() {
    return Consumer<RoommateService>(
      builder: (context, roommateService, child) {
        final totalRoommates = roommateService.roommates.length;
        final activeRoommates = roommateService.activeRoommates.length;
        
        return _buildSummaryCard(
          title: 'Room Management',
          icon: Icons.people,
          color: Colors.indigo,
          subtitle: '$activeRoommates/$totalRoommates active',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RoomManagementScreen()),
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required IconData icon,
    required Color color,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildQuickActionCard(
          title: 'Add Rent',
          icon: Icons.home,
          color: Colors.blue,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RentScreen()),
          ),
        ),
        _buildQuickActionCard(
          title: 'Add Bill',
          icon: Icons.receipt,
          color: Colors.green,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const BillsScreen()),
          ),
        ),
        _buildQuickActionCard(
          title: 'Add Chore',
          icon: Icons.task_alt,
          color: Colors.orange,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ChoresScreen()),
          ),
        ),
        _buildQuickActionCard(
          title: 'Report Issue',
          icon: Icons.build,
          color: Colors.red,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const MaintenanceScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'This will permanently delete all your rent, bills, chores, maintenance issues, and notes. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              HiveBoxes.clearAllData();
              Navigator.pop(context);
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All data cleared')),
              );
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
