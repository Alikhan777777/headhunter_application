import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Handles all SharedPreferences-backed persistence for the app.
class PersistenceService {
  static const _keyApplicationIds = 'applied_job_ids';
  static const _keyMeetings = 'scheduled_meetings';
  static const _keyFavorites = 'favorite_candidate_ids';
  static const _keySearchHistory = 'job_search_history';
  static const _keyCandidateSearchHistory = 'candidate_search_history';
  static const _keyDismissedCandidates = 'dismissed_candidate_ids';
  static const _keyUserRole = 'cached_user_role';
  static const _keyUserProfile = 'cached_user_profile';
  static const int maxHistoryLength = 15;

  // ─── User profile cache (primary fallback when Firestore is unavailable) ───

  static Future<void> saveUserProfile({
    required String uid,
    required String email,
    required String displayName,
    required String roleKey,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyUserProfile,
      jsonEncode({
        'uid': uid,
        'email': email,
        'displayName': displayName,
        'role': roleKey,
      }),
    );
    await prefs.setString(_keyUserRole, roleKey);
  }

  static Future<Map<String, String>?> loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyUserProfile);
    if (raw == null) return null;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return {
      'uid': (map['uid'] ?? '') as String,
      'email': (map['email'] ?? '') as String,
      'displayName': (map['displayName'] ?? '') as String,
      'role': (map['role'] ?? '') as String,
    };
  }

  static Future<void> saveUserRole(String roleKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserRole, roleKey);
  }

  static Future<String?> loadUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserRole);
  }

  static Future<void> clearUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserProfile);
    await prefs.remove(_keyUserRole);
  }

  // ─── Applications ──────────────────────────────────────────────────────────

  static Future<List<String>> loadApplicationIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyApplicationIds);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<String>();
  }

  static Future<void> saveApplicationIds(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyApplicationIds, jsonEncode(ids));
  }

  // ─── Meetings ──────────────────────────────────────────────────────────────

  static Future<Map<String, DateTime>> loadMeetings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyMeetings);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k, DateTime.parse(v as String)));
  }

  static Future<void> saveMeetings(Map<String, DateTime> meetings) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = meetings.map((k, v) => MapEntry(k, v.toIso8601String()));
    await prefs.setString(_keyMeetings, jsonEncode(encoded));
  }

  // ─── Favorites ─────────────────────────────────────────────────────────────

  static Future<List<String>> loadFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyFavorites);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<String>();
  }

  static Future<void> saveFavoriteIds(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFavorites, jsonEncode(ids));
  }

  // ─── Search History ────────────────────────────────────────────────────────

  static Future<List<String>> loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keySearchHistory);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<String>();
  }

  static Future<void> addSearchHistory(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final history = await loadSearchHistory();
    // Move to front if already exists, otherwise prepend
    history.remove(trimmed);
    history.insert(0, trimmed);
    final limited = history.take(maxHistoryLength).toList();
    await prefs.setString(_keySearchHistory, jsonEncode(limited));
  }

  static Future<void> removeSearchHistoryItem(String query) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await loadSearchHistory();
    history.remove(query);
    await prefs.setString(_keySearchHistory, jsonEncode(history));
  }

  static Future<void> clearSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySearchHistory, jsonEncode(<String>[]));
  }

  // ─── Recruiter: dismissed candidates ───────────────────────────────────────

  static Future<Set<String>> loadDismissedCandidateIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyDismissedCandidates);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<String>().toSet();
  }

  static Future<void> dismissCandidate(String candidateId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = await loadDismissedCandidateIds();
    ids.add(candidateId);
    await prefs.setString(_keyDismissedCandidates, jsonEncode(ids.toList()));
  }

  static Future<void> restoreDismissedCandidate(String candidateId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = await loadDismissedCandidateIds();
    ids.remove(candidateId);
    await prefs.setString(_keyDismissedCandidates, jsonEncode(ids.toList()));
  }

  // ─── Recruiter: candidate search history ───────────────────────────────────

  static Future<List<String>> loadCandidateSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyCandidateSearchHistory);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<String>();
  }

  static Future<void> addCandidateSearchHistory(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final history = await loadCandidateSearchHistory();
    history.remove(trimmed);
    history.insert(0, trimmed);
    await prefs.setString(
      _keyCandidateSearchHistory,
      jsonEncode(history.take(maxHistoryLength).toList()),
    );
  }

  static Future<void> removeCandidateSearchHistoryItem(String query) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await loadCandidateSearchHistory();
    history.remove(query);
    await prefs.setString(_keyCandidateSearchHistory, jsonEncode(history));
  }

  static Future<void> clearCandidateSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCandidateSearchHistory, jsonEncode(<String>[]));
  }
}
