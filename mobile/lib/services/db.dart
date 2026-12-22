import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models.dart';

// La base SQLite du téléphone : l'historique des scans.
class ScanDb {
  static Database? _db;

  // Prévient les écrans qu'il faut recharger la liste.
  static final changements = ValueNotifier<int>(0);

  static Future<Database> _ouvrir() async {
    _db ??= await openDatabase(
      join(await getDatabasesPath(), 'securechain.db'),
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE scans('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'code TEXT UNIQUE, nom TEXT, statut TEXT, date TEXT, note TEXT)',
        );
      },
    );
    return _db!;
  }

  // Ajoute le scan, ou met à jour la ligne si le code a déjà été scanné.
  static Future<void> enregistrer(
    String code,
    String nom,
    String statut,
  ) async {
    final db = await _ouvrir();
    final date = DateTime.now().toString().substring(0, 16);
    final modifiees = await db.update(
      'scans',
      {'nom': nom, 'statut': statut, 'date': date},
      where: 'code = ?',
      whereArgs: [code],
    );
    if (modifiees == 0) {
      await db.insert('scans', {
        'code': code,
        'nom': nom,
        'statut': statut,
        'date': date,
        'note': '',
      });
    }
    changements.value++;
  }

  static Future<List<Scan>> tous() async {
    final db = await _ouvrir();
    final lignes = await db.query('scans', orderBy: 'date DESC');
    return lignes.map((l) => Scan.fromMap(l)).toList();
  }

  static Future<void> modifierNote(int id, String note) async {
    final db = await _ouvrir();
    await db.update('scans', {'note': note}, where: 'id = ?', whereArgs: [id]);
    changements.value++;
  }

  static Future<void> supprimer(int id) async {
    final db = await _ouvrir();
    await db.delete('scans', where: 'id = ?', whereArgs: [id]);
    changements.value++;
  }
}