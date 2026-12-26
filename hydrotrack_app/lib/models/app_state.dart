import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HydrationEntry {
  final String id;
  final int ml;
  final String label;
  final DateTime time;

  HydrationEntry({
    required this.id,
    required this.ml,
    required this.label,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'ml': ml,
    'label': label,
    'time': time.toIso8601String(),
  };

  factory HydrationEntry.fromJson(Map<String, dynamic> json) => HydrationEntry(
    id: json['id'] as String,
    ml: (json['ml'] as num).toInt(),
    label: json['label'] as String,
    time: DateTime.parse(json['time'] as String),
  );
}

class AppState extends ChangeNotifier {
  int dailyGoal = 2000;
  int points = 420;
  int currentStreak = 7;
  int longestStreak = 14;
  int reminderInterval = 90;
  int petStage = 1;
  int petReactionVersion = 0;
  int goalCelebrationVersion = 0;
  int evolutionVersion = 0;
  bool synced = true;
  String name = 'Maya Lin';
  String accessory = 'Bubble Cap';
  final Set<String> claimedRewards = {};
  final List<HydrationEntry> entries = [];

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    dailyGoal = prefs.getInt('dailyGoal') ?? 2000;
    points = prefs.getInt('points') ?? 420;
    currentStreak = prefs.getInt('currentStreak') ?? 7;
    longestStreak = prefs.getInt('longestStreak') ?? 14;
    reminderInterval = prefs.getInt('reminderInterval') ?? 90;
    petStage = prefs.getInt('petStage') ?? 1;
    name = prefs.getString('name') ?? 'Maya Lin';
    accessory = prefs.getString('accessory') ?? 'Bubble Cap';
    final entriesJson = prefs.getStringList('entries') ?? [];
    entries
      ..clear()
      ..addAll(
        entriesJson.map(
          (item) =>
              HydrationEntry.fromJson(jsonDecode(item) as Map<String, dynamic>),
        ),
      );
    if (entries.isEmpty) {
      final now = DateTime.now();
      entries.addAll([
        HydrationEntry(
          id: 'morning',
          ml: 250,
          label: 'Morning Glass',
          time: now.copyWith(hour: 8, minute: 15),
        ),
        HydrationEntry(
          id: 'lecture',
          ml: 500,
          label: 'Lecture Hall Bottle',
          time: now.copyWith(hour: 10, minute: 30),
        ),
        HydrationEntry(
          id: 'library',
          ml: 450,
          label: 'Library Refill',
          time: now.copyWith(hour: 13, minute: 20),
        ),
        HydrationEntry(
          id: 'afternoon',
          ml: 250,
          label: 'Afternoon Sip',
          time: now.copyWith(hour: 15, minute: 45),
        ),
      ]);
    }
    petStage = petStage > _stageFor(todayTotal)
        ? petStage
        : _stageFor(todayTotal);
    await _saveLocal();
    Connectivity().onConnectivityChanged.listen((result) {
      synced = !result.contains(ConnectivityResult.none);
      if (synced) syncToFirebase();
      notifyListeners();
    });
    listenToFirebase();
  }

  int get todayTotal {
    final today = DateTime.now();
    return entries
        .where(
          (entry) =>
              entry.time.year == today.year &&
              entry.time.month == today.month &&
              entry.time.day == today.day,
        )
        .fold(0, (total, entry) => total + entry.ml);
  }

  int _stageFor(int total) {
    final progress = total / dailyGoal;
    if (progress >= 1) return 3;
    if (progress >= .6) return 2;
    return 1;
  }

  void _updateEvolution() {
    final nextStage = _stageFor(todayTotal);
    if (nextStage > petStage) {
      petStage = nextStage;
      evolutionVersion++;
    }
  }

  Future<void> _saveLocal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('dailyGoal', dailyGoal);
    await prefs.setInt('points', points);
    await prefs.setInt('currentStreak', currentStreak);
    await prefs.setInt('longestStreak', longestStreak);
    await prefs.setInt('reminderInterval', reminderInterval);
    await prefs.setInt('petStage', petStage);
    await prefs.setString('name', name);
    await prefs.setString('accessory', accessory);
    await prefs.setStringList(
      'entries',
      entries.map((entry) => jsonEncode(entry.toJson())).toList(),
    );
  }

  Future<void> addEntry(int ml, String label) async {
    final previousTotal = todayTotal;
    entries.add(
      HydrationEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        ml: ml,
        label: label,
        time: DateTime.now(),
      ),
    );
    _updateEvolution();
    await _saveLocal();
    petReactionVersion++;
    if (previousTotal < dailyGoal && todayTotal >= dailyGoal) {
      final prefs = await SharedPreferences.getInstance();
      final today = DateTime.now();
      final dateKey = '${today.year}-${today.month}-${today.day}';
      if (prefs.getString('lastGoalCelebration') != dateKey) {
        goalCelebrationVersion++;
        await prefs.setString('lastGoalCelebration', dateKey);
      }
    }
    notifyListeners();
    await syncToFirebase();
  }

  Future<void> editEntry(String id, int ml) async {
    final index = entries.indexWhere((entry) => entry.id == id);
    if (index == -1) return;
    entries[index] = HydrationEntry(
      id: id,
      ml: ml,
      label: entries[index].label,
      time: entries[index].time,
    );
    _updateEvolution();
    await _saveLocal();
    notifyListeners();
    await syncToFirebase();
  }

  Future<void> deleteEntry(String id) async {
    entries.removeWhere((entry) => entry.id == id);
    _updateEvolution();
    await _saveLocal();
    notifyListeners();
    await syncToFirebase();
  }

  Future<void> setGoal(int goal) async {
    dailyGoal = goal;
    _updateEvolution();
    await _saveLocal();
    notifyListeners();
    await syncToFirebase();
  }

  Future<void> setReminderInterval(int minutes) async {
    reminderInterval = minutes;
    await _saveLocal();
    notifyListeners();
  }

  Future<void> claimReward(int cost, String reward) async {
    if (points < cost || claimedRewards.contains(reward)) return;
    points -= cost;
    claimedRewards.add(reward);
    accessory = reward;
    await _saveLocal();
    notifyListeners();
    await syncToFirebase();
  }

  Future<void> claimChallenge(int rewardPoints, String reward) async {
    if (claimedRewards.contains(reward)) return;
    points += rewardPoints;
    claimedRewards.add(reward);
    await _saveLocal();
    notifyListeners();
    await syncToFirebase();
  }

  void listenToFirebase() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen((doc) {
          if (!doc.exists) return;
          final data = doc.data();
          if (data == null) return;
          dailyGoal = (data['dailyGoal'] as num?)?.toInt() ?? dailyGoal;
          points = (data['points'] as num?)?.toInt() ?? points;
          currentStreak =
              (data['currentStreak'] as num?)?.toInt() ?? currentStreak;
          longestStreak =
              (data['longestStreak'] as num?)?.toInt() ?? longestStreak;
          final remoteStage = (data['petStage'] as num?)?.toInt() ?? petStage;
          if (remoteStage > petStage) petStage = remoteStage;
          accessory = data['accessory'] as String? ?? accessory;
          name = data['name'] as String? ?? name;
          notifyListeners();
        });
  }

  Future<void> syncToFirebase() async {
    if (Firebase.apps.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final result = await Connectivity().checkConnectivity();
    if (result.contains(ConnectivityResult.none)) {
      synced = false;
      notifyListeners();
      return;
    }
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'name': name,
        'email': user.email,
        'dailyGoal': dailyGoal,
        'points': points,
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'petStage': petStage,
        'accessory': accessory,
        'entries': entries.map((entry) => entry.toJson()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      synced = true;
    } catch (_) {
      synced = false;
    }
    notifyListeners();
  }
}
