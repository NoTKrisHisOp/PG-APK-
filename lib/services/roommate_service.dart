import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/roommate_model.dart';
import '../utils/hive_boxes.dart';

class RoommateService extends ChangeNotifier {
  static final RoommateService _instance = RoommateService._internal();
  factory RoommateService() => _instance;
  RoommateService._internal();

  List<RoommateModel> _roommates = [];
  List<RoommateModel> get roommates => _roommates;

  List<RoommateModel> get activeRoommates => 
      _roommates.where((r) => r.isActive).toList();

  List<RoommateModel> get inactiveRoommates => 
      _roommates.where((r) => !r.isActive).toList();

  List<String> get activeRoommateNames => 
      _roommates.where((r) => r.isActive).map((r) => r.name).toList();

  void initialize() {
    _loadRoommates();
    _initializeDefaultRoommates();
    // Listen to changes in the roommate box
    HiveBoxes.roommateBoxInstance.listenable().addListener(_loadRoommates);
  }

  void _loadRoommates() {
    final roommateBox = HiveBoxes.roommateBoxInstance;
    _roommates = roommateBox.values.toList();
    _roommates.sort((a, b) => a.name.compareTo(b.name));
    notifyListeners();
  }

  Future<void> _initializeDefaultRoommates() async {
    final roommateBox = HiveBoxes.roommateBoxInstance;
    if (roommateBox.isEmpty) {
      final defaultRoommate = RoommateModel(
        id: 'you',
        name: 'You',
        isActive: true,
        createdAt: DateTime.now(),
      );
      
      await roommateBox.add(defaultRoommate);
      _loadRoommates();
    }
  }

  Future<void> addRoommate(String name, [DateTime? joinDate]) async {
    if (name.trim().isEmpty) return;
    
    final roommateBox = HiveBoxes.roommateBoxInstance;
    final newRoommate = RoommateModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      isActive: true,
      createdAt: DateTime.now(),
      joinedDate: joinDate ?? DateTime.now(),
    );
    
    await roommateBox.add(newRoommate);
    _loadRoommates();
  }

  Future<void> updateRoommate(RoommateModel roommate, String newName) async {
    if (newName.trim().isEmpty) return;
    
    final updatedRoommate = roommate.copyWith(name: newName.trim());
    await updatedRoommate.save();
    _loadRoommates();
  }

  Future<void> deleteRoommate(RoommateModel roommate) async {
    if (roommate.name == 'You') return; // Can't delete "You"
    
    await roommate.delete();
    _loadRoommates();
  }

  Future<void> toggleRoommateStatus(RoommateModel roommate) async {
    final updatedRoommate = roommate.copyWith(isActive: !roommate.isActive);
    await updatedRoommate.save();
    _loadRoommates();
  }

  @override
  void dispose() {
    HiveBoxes.roommateBoxInstance.listenable().removeListener(_loadRoommates);
    super.dispose();
  }
}
