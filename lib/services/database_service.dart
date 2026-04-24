import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/biz_card.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> get _cardsCollection {
    final uid = _userId;
    if (uid == null) throw Exception('User not authenticated.');
    return _db.collection('users').doc(uid).collection('cards');
  }

  /// Uploads a single image to Firebase Storage and returns its download URL.
  Future<String> _uploadImage(File imageFile, String cardId, String side) async {
    final uid = _userId;
    if (uid == null) throw Exception('User not authenticated.');
    final ref = _storage.ref('users/$uid/cards/$cardId/$side.jpg');
    final uploadTask = await ref.putFile(
      imageFile,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return await uploadTask.ref.getDownloadURL();
  }

  /// Uploads front (and optionally back) images to Storage, then saves the BizCard to Firestore.
  Future<BizCard> saveCard({
    required BizCard card,
    required File frontImageFile,
    File? backImageFile,
  }) async {
    final frontUrl = await _uploadImage(frontImageFile, card.id, 'front');
    final backUrl =
        backImageFile != null ? await _uploadImage(backImageFile, card.id, 'back') : '';

    final updatedCard = card.copyWith(
      frontImageUrl: frontUrl,
      backImageUrl: backUrl,
    );

    await _cardsCollection.doc(updatedCard.id).set(updatedCard.toMap());
    return updatedCard;
  }

  /// Updates an existing card in Firestore (no new image uploads).
  Future<void> updateCard(BizCard card) async {
    await _cardsCollection.doc(card.id).update(card.toMap());
  }

  /// Deletes a card and its associated Storage images.
  Future<void> deleteCard(BizCard card) async {
    final uid = _userId;
    await _cardsCollection.doc(card.id).delete();

    if (uid != null) {
      try {
        await _storage.ref('users/$uid/cards/${card.id}/front.jpg').delete();
        await _storage.ref('users/$uid/cards/${card.id}/back.jpg').delete();
      } catch (_) {
        // Ignore errors if images don't exist
      }
    }
  }

  /// Returns a real-time stream of the user's card collection.
  Stream<List<BizCard>> cardsStream() {
    return _cardsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => BizCard.fromMap(doc.data())).toList());
  }

  /// Fetches all cards once (for backup / export purposes).
  Future<List<BizCard>> fetchAllCards() async {
    final snapshot = await _cardsCollection
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => BizCard.fromMap(doc.data())).toList();
  }
}
