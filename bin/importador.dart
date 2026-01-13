import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as p;

void main() async {
  sqfliteFfiInit();
  var dbFactory = databaseFactoryFfi;
  final dbPath = p.join(Directory.current.path, 'inventario.db');

  // Si ya existe la DB con el error, la borramos para empezar de cero
  final dbFile = File(dbPath);
  if (await dbFile.exists()) await dbFile.delete();

  final db = await dbFactory.openDatabase(dbPath);

  await db.execute(
    'CREATE TABLE IF NOT EXISTS modelos (codigo TEXT PRIMARY KEY)',
  );

  final file = File('codigos_modelos.csv');
  if (!await file.exists()) {
    print("Error: No encuentro el archivo codigos_modelos.csv");
    return;
  }

  // Leemos el contenido completo
  final content = await file.readAsString();

  // USAMOS REGEX: Esto separará por comas, espacios o saltos de línea
  // Así no importa cómo venga el CSV, capturará cada código individual.
  final RegExp regExp = RegExp(r'[a-zA-Z0-9]{3}');
  final Iterable<Match> matches = regExp.allMatches(content);

  final List<String> codigos = matches
      .map((m) => m.group(0)!.toUpperCase())
      .toList();

  print("Se detectaron ${codigos.length} códigos individuales.");

  print("Importando datos a SQLite...");
  await db.transaction((txn) async {
    for (var codigo in codigos) {
      await txn.insert('modelos', {
        'codigo': codigo,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  });

  final count =
      (await db.rawQuery('SELECT COUNT(*) FROM modelos')).first.values.first
          as int;
  print(
    "¡Hecho! Base de datos 'inventario.db' lista con $count registros reales.",
  );
  await db.close();
}
