import 'dart:async';

import 'package:flutter/widgets.dart';
import '../services/persistence_service.dart';

/// Manages user's saved candidates (favorites) with SharedPreferences persistence.
/// Exposes a broadcast [watchSavedCandidateIds] stream (Flutter Apprentice Ch.14 pattern).
class FavoritesManager extends ChangeNotifier {
  final List<String> _favoriteCandidateIds = [];
  bool _loaded = false;

  final StreamController<List<String>> _favoritesController =
      StreamController<List<String>>();

  late final Stream<List<String>> _favoritesStream;

  FavoritesManager() {
    _favoritesStream = _favoritesController.stream.asBroadcastStream(
      onListen: (subscription) {
        _favoritesController.sink
            .add(List.unmodifiable(_favoriteCandidateIds));
      },
    );
    _load();
  }

  /// Stream of saved candidate IDs (Ch.14 [MemoryRepository.watchAllRecipes] style).
  Stream<List<String>> watchSavedCandidateIds() => _favoritesStream;

  void _emitFavorites() {
    _favoritesController.add(List.unmodifiable(_favoriteCandidateIds));
    notifyListeners();
  }

  Future<void> _load() async {
    final ids = await PersistenceService.loadFavoriteIds();
    _favoriteCandidateIds.addAll(ids);
    _loaded = true;
    _emitFavorites();
  }

  bool get isLoaded => _loaded;

  List<String> get favoriteCandidateIds =>
      List.unmodifiable(_favoriteCandidateIds);

  /// Save a candidate to favorites
  void saveFavorite(String candidateId) {
    if (!_favoriteCandidateIds.contains(candidateId)) {
      _favoriteCandidateIds.add(candidateId);
      PersistenceService.saveFavoriteIds(_favoriteCandidateIds);
      _emitFavorites();
    }
  }

  /// Remove from favorites
  void removeFavorite(String candidateId) {
    _favoriteCandidateIds.remove(candidateId);
    PersistenceService.saveFavoriteIds(_favoriteCandidateIds);
    _emitFavorites();
  }

  @override
  void dispose() {
    _favoritesController.close();
    super.dispose();
  }

  /// Check if favorite
  bool isFavorite(String candidateId) {
    return _favoriteCandidateIds.contains(candidateId);
  }

  /// Get total favorites
  int get totalFavorites => _favoriteCandidateIds.length;
}