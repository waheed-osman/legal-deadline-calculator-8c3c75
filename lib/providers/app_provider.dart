import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/deadline_model.dart';

class AppProvider with ChangeNotifier {
  static const String _storageKey = 'saved_deadlines_list_v1';

  List<DeadlineItem> _savedDeadlines = [];
  bool _isLoading = false;

  List<DeadlineItem> get savedDeadlines => _savedDeadlines;
  bool get isLoading => _isLoading;

  AppProvider() {
    loadDeadlines();
  }

  Future<void> loadDeadlines() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonString = prefs.getString(_storageKey);
      if (jsonString != null) {
        final List<dynamic> decoded = jsonDecode(jsonString);
        _savedDeadlines = decoded
            .map((item) => DeadlineItem.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      _savedDeadlines = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveDeadline(DeadlineItem item) async {
    _savedDeadlines.insert(0, item);
    notifyListeners();
    await _persist();
  }

  Future<void> deleteDeadline(String id) async {
    _savedDeadlines.removeWhere((item) => item.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String encoded = jsonEncode(_savedDeadlines.map((e) => e.toJson()).toList());
      await prefs.setString(_storageKey, encoded);
    } catch (_) {
      // Handle or ignore persistence error
    }
  }
}
