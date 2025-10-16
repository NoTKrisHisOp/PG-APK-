import 'package:hive_flutter/hive_flutter.dart';
import '../models/rent_model.dart';
import '../models/bill_model.dart';
import '../models/chore_model.dart';
import '../models/maintenance_model.dart';
import '../models/note_model.dart';
import '../models/roommate_model.dart';

class HiveBoxes {
  static const String rentBox = 'rent_box';
  static const String billBox = 'bill_box';
  static const String choreBox = 'chore_box';
  static const String maintenanceBox = 'maintenance_box';
  static const String noteBox = 'note_box';
  static const String roommateBox = 'roommate_box';
  static const String settingsBox = 'settings_box';

  static Future<void> initHive() async {
    await Hive.initFlutter();
    
    // Register adapters
    Hive.registerAdapter(RentModelAdapter());
    Hive.registerAdapter(BillModelAdapter());
    Hive.registerAdapter(ChoreModelAdapter());
    Hive.registerAdapter(ChoreFrequencyAdapter());
    Hive.registerAdapter(MaintenanceModelAdapter());
    Hive.registerAdapter(MaintenancePriorityAdapter());
    Hive.registerAdapter(NoteModelAdapter());
    Hive.registerAdapter(RoommateModelAdapter());

    // Open boxes
    await Hive.openBox<RentModel>(rentBox);
    await Hive.openBox<BillModel>(billBox);
    await Hive.openBox<ChoreModel>(choreBox);
    await Hive.openBox<MaintenanceModel>(maintenanceBox);
    await Hive.openBox<NoteModel>(noteBox);
    await Hive.openBox<RoommateModel>(roommateBox);
    await Hive.openBox(settingsBox);
  }

  static Box<RentModel> get rentBoxInstance => Hive.box<RentModel>(rentBox);
  static Box<BillModel> get billBoxInstance => Hive.box<BillModel>(billBox);
  static Box<ChoreModel> get choreBoxInstance => Hive.box<ChoreModel>(choreBox);
  static Box<MaintenanceModel> get maintenanceBoxInstance => Hive.box<MaintenanceModel>(maintenanceBox);
  static Box<NoteModel> get noteBoxInstance => Hive.box<NoteModel>(noteBox);
  static Box<RoommateModel> get roommateBoxInstance => Hive.box<RoommateModel>(roommateBox);
  static Box get settingsBoxInstance => Hive.box(settingsBox);

  static Future<void> clearAllData() async {
    await rentBoxInstance.clear();
    await billBoxInstance.clear();
    await choreBoxInstance.clear();
    await maintenanceBoxInstance.clear();
    await noteBoxInstance.clear();
    await roommateBoxInstance.clear();
  }
}
