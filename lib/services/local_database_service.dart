import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/biz_card.dart';

/// SQLite-backed card storage for unauthenticated (guest) users.
/// Images are persisted in the app's documents directory.
class LocalDatabaseService {
  static Database? _db;

  final StreamController<List<BizCard>> _streamController =
      StreamController<List<BizCard>>.broadcast();

  // ── Database setup ──────────────────────────────────────────────────────────

  Future<Database> get _database async {
    _db ??= await _openDatabase();
    return _db!;
  }

  Future<Database> _openDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'biz_wallet.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE cards (
            id           TEXT PRIMARY KEY,
            frontPath    TEXT NOT NULL DEFAULT '',
            backPath     TEXT NOT NULL DEFAULT '',
            businessName TEXT NOT NULL DEFAULT '',
            ownerName    TEXT NOT NULL DEFAULT '',
            jobTitle     TEXT NOT NULL DEFAULT '',
            phones       TEXT NOT NULL DEFAULT '[]',
            emails       TEXT NOT NULL DEFAULT '[]',
            address      TEXT NOT NULL DEFAULT '',
            website      TEXT NOT NULL DEFAULT '',
            customNote   TEXT NOT NULL DEFAULT '',
            createdAt    INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  // ── Image helpers ────────────────────────────────────────────────────────────

  /// Copies [imageFile] to a permanent location and returns the new path.
  Future<String> _persistImage(File imageFile, String cardId, String side) async {
    final appDir = await getApplicationDocumentsDirectory();
    final cardDir = Directory(p.join(appDir.path, 'cards', cardId));
    await cardDir.create(recursive: true);
    final dest = p.join(cardDir.path, '$side.jpg');
    await imageFile.copy(dest);
    return dest;
  }

  // ── CRUD ──────────────────────────────────────────────────────────────────────

  Future<BizCard> saveCard({
    required BizCard card,
    required File frontImageFile,
    File? backImageFile,
  }) async {
    final frontPath = await _persistImage(frontImageFile, card.id, 'front');
    final backPath = backImageFile != null
        ? await _persistImage(backImageFile, card.id, 'back')
        : '';

    final saved = card.copyWith(frontImageUrl: frontPath, backImageUrl: backPath);
    final db = await _database;
    await db.insert('cards', _toRow(saved), conflictAlgorithm: ConflictAlgorithm.replace);
    _pushUpdate();
    return saved;
  }

  Future<void> updateCard(BizCard card) async {
    final db = await _database;
    await db.update('cards', _toRow(card), where: 'id = ?', whereArgs: [card.id]);
    _pushUpdate();
  }

  Future<void> deleteCard(BizCard card) async {
    final db = await _database;
    await db.delete('cards', where: 'id = ?', whereArgs: [card.id]);
    for (final path in [card.frontImageUrl, card.backImageUrl]) {
      if (path.isNotEmpty) {
        try {
          await File(path).delete();
        } catch (_) {}
      }
    }
    _pushUpdate();
  }

  Future<List<BizCard>> fetchAllCards() async {
    final db = await _database;
    final rows = await db.query('cards', orderBy: 'createdAt DESC');
    return rows.map(_fromRow).toList();
  }

  /// Returns a broadcast stream that emits the card list immediately and on
  /// every write (save / update / delete).
  Stream<List<BizCard>> cardsStream() {
    _pushUpdate();
    return _streamController.stream;
  }

  void _pushUpdate() {
    fetchAllCards().then((cards) {
      if (!_streamController.isClosed) _streamController.add(cards);
    });
  }

  void dispose() => _streamController.close();

  // ── Row serialisation ────────────────────────────────────────────────────────

  Map<String, dynamic> _toRow(BizCard c) => {
        'id': c.id,
        'frontPath': c.frontImageUrl,
        'backPath': c.backImageUrl,
        'businessName': c.businessName,
        'ownerName': c.ownerName,
        'jobTitle': c.jobTitle,
        'phones': jsonEncode(c.phones),
        'emails': jsonEncode(c.emails),
        'address': c.address,
        'website': c.website,
        'customNote': c.customNote,
        'createdAt': c.createdAt.millisecondsSinceEpoch,
      };

  BizCard _fromRow(Map<String, dynamic> r) => BizCard(
        id: r['id'] as String,
        frontImageUrl: r['frontPath'] as String? ?? '',
        backImageUrl: r['backPath'] as String? ?? '',
        businessName: r['businessName'] as String? ?? '',
        ownerName: r['ownerName'] as String? ?? '',
        jobTitle: r['jobTitle'] as String? ?? '',
        phones: List<String>.from(
            jsonDecode(r['phones'] as String? ?? '[]') as List),
        emails: List<String>.from(
            jsonDecode(r['emails'] as String? ?? '[]') as List),
        address: r['address'] as String? ?? '',
        website: r['website'] as String? ?? '',
        customNote: r['customNote'] as String? ?? '',
        createdAt:
            DateTime.fromMillisecondsSinceEpoch(r['createdAt'] as int),
      );
}
