import 'dart:async';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:uuid/uuid.dart';
import '../models/biz_card.dart';
import '../services/database_service.dart';
import '../services/local_database_service.dart';

class CardProvider extends ChangeNotifier {
  final DatabaseService _cloudDb = DatabaseService();
  final LocalDatabaseService _localDb = LocalDatabaseService();
  final _uuid = const Uuid();
  final _auth = FirebaseAuth.instance;
  final _googleSignIn = GoogleSignIn();

  StreamSubscription<List<BizCard>>? _cardsSub;

  List<BizCard> _cards = [];
  bool _isLoading = false;
  String? _error;
  User? _currentUser;

  List<BizCard> get cards => List.unmodifiable(_cards);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;
  User? get currentUser => _currentUser;

  CardProvider() {
    // React to sign-in / sign-out automatically
    _auth.authStateChanges().listen((user) {
      final wasAuthenticated = _currentUser != null;
      _currentUser = user;
      notifyListeners();
      if (wasAuthenticated != (_currentUser != null)) {
        listenToCards(); // switch data source
      }
    });
  }

  // ── Card stream ──────────────────────────────────────────────────────────────

  void listenToCards() {
    _cardsSub?.cancel();
    final stream =
        isAuthenticated ? _cloudDb.cardsStream() : _localDb.cardsStream();
    _cardsSub = stream.listen(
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

  // ── CRUD ──────────────────────────────────────────────────────────────────────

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
      final saved = isAuthenticated
          ? await _cloudDb.saveCard(
              card: cardWithId,
              frontImageFile: frontImageFile,
              backImageFile: backImageFile,
            )
          : await _localDb.saveCard(
              card: cardWithId,
              frontImageFile: frontImageFile,
              backImageFile: backImageFile,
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
      isAuthenticated
          ? await _cloudDb.updateCard(card)
          : await _localDb.updateCard(card);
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
      isAuthenticated
          ? await _cloudDb.deleteCard(card)
          : await _localDb.deleteCard(card);
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  // ── Auth ──────────────────────────────────────────────────────────────────────

  Future<bool> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return false;
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await _auth.signInWithCredential(credential);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  @override
  void dispose() {
    _cardsSub?.cancel();
    _localDb.dispose();
    super.dispose();
  }
}

