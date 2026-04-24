import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/biz_card.dart';
import '../services/database_service.dart';

class CardProvider extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  final _uuid = const Uuid();

  List<BizCard> _cards = [];
  bool _isLoading = false;
  String? _error;

  List<BizCard> get cards => List.unmodifiable(_cards);
  bool get isLoading => _isLoading;
  String? get error => _error;

  void listenToCards() {
    _dbService.cardsStream().listen(
      (cards) {
        _cards = cards;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        notifyListeners();
      },
    );
  }

  Future<BizCard?> addCard({
    required BizCard draft,
    required File frontImageFile,
    File? backImageFile,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final cardWithId = draft.copyWith(
        id: _uuid.v4(),
        createdAt: DateTime.now(),
      );
      final saved = await _dbService.saveCard(
        card: cardWithId,
        frontImageFile: frontImageFile,
        backImageFile: backImageFile,  // null when card is front-only
      );
      _isLoading = false;
      notifyListeners();
      return saved;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> updateCard(BizCard card) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _dbService.updateCard(card);
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteCard(BizCard card) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _dbService.deleteCard(card);
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }
}
