import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as p; // Necesitamos esto
import 'package:generador_codigos/motor_logica.dart';

void main() async {
  // 1. Inicializar FFI
  sqfliteFfiInit();
  var dbFactory = databaseFactoryFfi;

  // 2. FORZAR RUTA: Apuntar a la carpeta raíz del proyecto
  final String dbPath = p.join(Directory.current.path, 'inventario.db');
  
  // Verificación rápida para ayudarte a debugear
  if (!await File(dbPath).exists()) {
    print("ERROR: No se encuentra el archivo 'inventario.db' en ${Directory.current.path}");
    print("Asegúrate de haber ejecutado primero: dart run bin/importador.dart");
    return;
  }

  final db = await dbFactory.openDatabase(dbPath);
  final motor = MotorCodigos();

  print("=== GENERADOR DE CÓDIGOS DE MONTURAS ===");

  bool continuar = true;
  while (continuar) {
    // 3. Consultar códigos
    final List<Map<String, dynamic>> result = await db.query('modelos', columns: ['codigo']);
    Set<int> ocupados = result.map((m) => motor.codeToIndex(m['codigo'].toString())).toSet();

    String? sugerencia;
    for (int i = 0; i < 46656; i++) {
      if (!ocupados.contains(i)) {
        sugerencia = motor.indexToCode(i);
        break;
      }
    }

    print("\nSUGERENCIA: >>> $sugerencia <<<");
    print("Opciones: [Enter] Registrar y buscar otro | [n] No registrar y salir | [q] Salir");
    
    String? entrada = stdin.readLineSync()?.toLowerCase();

    if (entrada == 'q') {
      continuar = false;
    } else if (entrada == 'n') {
      print("Código no registrado.");
      continuar = false;
    } else {
      await db.insert('modelos', {'codigo': sugerencia});
      print("Código $sugerencia registrado con éxito.");
    }
  }

  await db.close();
}