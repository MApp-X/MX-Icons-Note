import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../core/workspace_service.dart';

class IconActionController {
  static Database? _db;

  static Future<Database?> _getDatabase() async {
    if (_db != null && _db!.isOpen) return _db;

    final workspacePath = await WorkspaceService.getWorkspacePath();
    if (workspacePath == null || workspacePath.isEmpty) {
      return null;
    }

    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final dbPath = p.join(workspacePath, 'data.db');
    if (!await File(dbPath).exists()) {
      return null;
    }

    _db = await databaseFactory.openDatabase(dbPath);
    return _db;
  }

  static Future<bool> deleteIconRecord(int id) async {
    try {
      final db = await _getDatabase();
      if (db == null) return false;

      final List<Map<String, dynamic>> maps = await db.query(
        'icons',
        columns: ['file_path'],
        where: 'id = ?',
        whereArgs: [id],
      );

      if (maps.isNotEmpty) {
        final String? filePath = maps.first['file_path'] as String?;

        if (filePath != null && filePath.isNotEmpty) {
          final file = File(filePath);
          if (await file.exists()) {
            await file.delete();
          }
        }
      }

      int rowsDeleted = await db.delete(
        'icons',
        where: 'id = ?',
        whereArgs: [id],
      );

      return rowsDeleted > 0;
    } catch (e) {
      print("Error deleting icon record: $e");
      return false;
    }
  }

  static Future<bool> updateSvgContent(int id, String newSvgContent) async {
    try {
      final db = await _getDatabase();
      if (db == null) return false;

      final List<Map<String, dynamic>> maps = await db.query(
        'icons',
        columns: ['file_path'],
        where: 'id = ?',
        whereArgs: [id],
      );

      if (maps.isEmpty) {
        return false;
      }

      final String? filePath = maps.first['file_path'] as String?;

      if (filePath == null || filePath.isEmpty) {
        return false;
      }

      final file = File(filePath);

      await file.writeAsString(newSvgContent);
      return true;
    } catch (e) {
      print("Error updating SVG content: $e");
      return false;
    }
  }
}
