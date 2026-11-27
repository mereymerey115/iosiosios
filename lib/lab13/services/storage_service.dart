import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/diary_entry.dart';

class StorageService {
  static const String diaryKey = 'lab13_diary_entries';

  Future<bool> saveEntries(List<DiaryEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();

    final jsonString = jsonEncode(
      entries.map((entry) => entry.toJson()).toList(),
    );

    return prefs.setString(diaryKey, jsonString);
  }

  Future<List<DiaryEntry>> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();

    final savedData = prefs.getString(diaryKey);

    if (savedData == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(savedData);

    return decoded.map((item) {
      return DiaryEntry.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }
}
