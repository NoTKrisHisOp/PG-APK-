import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/chore_model.dart';
import '../utils/hive_boxes.dart';

class SyncService extends ChangeNotifier {
  static const String settingsGroupIdKey = 'group_id';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _choresSubscription;

  String? get groupId {
    final settings = HiveBoxes.settingsBoxInstance;
    return settings.get(settingsGroupIdKey) as String?;
  }

  Future<void> setGroupId(String newGroupId) async {
    final settings = HiveBoxes.settingsBoxInstance;
    await settings.put(settingsGroupIdKey, newGroupId);
    // Ensure group exists and register membership
    await _ensureGroupAndMembership(newGroupId);
    await _restartSubscriptions();
    notifyListeners();
  }

  Future<void> ensureSignedIn() async {
    if (_auth.currentUser == null) {
      await _auth.signInAnonymously();
    }
  }

  Future<void> initialize() async {
    await ensureSignedIn();
    await _restartSubscriptions();
  }

  CollectionReference<Map<String, dynamic>> _choresCollection(String gid) {
    return _db.collection('groups').doc(gid).collection('chores');
  }

  Future<void> _restartSubscriptions() async {
    await _choresSubscription?.cancel();
    final gid = groupId;
    if (gid == null || gid.isEmpty) {
      return;
    }
    await _ensureGroupAndMembership(gid);
    _choresSubscription = _choresCollection(gid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(_onRemoteChoresChanged);
  }

  Future<void> _ensureGroupAndMembership(String gid) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    final groupRef = _db.collection('groups').doc(gid);
    final groupSnap = await groupRef.get();
    if (!groupSnap.exists) {
      await groupRef.set({
        'createdAt': DateTime.now().toIso8601String(),
        'createdBy': uid,
      }, SetOptions(merge: true));
    }
    final memberRef = groupRef.collection('members').doc(uid);
    final memberSnap = await memberRef.get();
    if (!memberSnap.exists) {
      await memberRef.set({
        'joinedAt': DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));
    }
  }

  void _onRemoteChoresChanged(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final choreBox = HiveBoxes.choreBoxInstance;
    final Map<String, ChoreModel> byId = {
      for (final chore in choreBox.values) chore.id: chore,
    };

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final model = ChoreModel.fromJson({
        ...data,
        'id': doc.id,
      });

      final existing = byId[model.id];
      if (existing == null) {
        choreBox.add(model);
      } else {
        existing
          ..title = model.title
          ..description = model.description
          ..isCompleted = model.isCompleted
          ..createdAt = model.createdAt
          ..completedAt = model.completedAt
          ..assignedTo = model.assignedTo
          ..frequency = model.frequency
          ..save();
      }
    }
    notifyListeners();
  }

  Future<void> upsertChore(ChoreModel chore) async {
    final gid = groupId;
    if (gid == null || gid.isEmpty) return;
    await _choresCollection(gid).doc(chore.id).set(chore.toJson(), SetOptions(merge: true));
  }

  Future<void> deleteChore(String choreId) async {
    final gid = groupId;
    if (gid == null || gid.isEmpty) return;
    await _choresCollection(gid).doc(choreId).delete();
  }

  @override
  void dispose() {
    _choresSubscription?.cancel();
    super.dispose();
  }
}


