import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../core/workspace_service.dart';

class IconDetailModel {
  final int id;
  final String iconName;
  final String deckName;
  final String filePath;
  final int fileSize;
  final String svgContent;
  final String? description;
  final String? tags;

  IconDetailModel({
    required this.id,
    required this.iconName,
    required this.deckName,
    required this.filePath,
    required this.fileSize,
    required this.svgContent,
    this.description,
    this.tags,
  });

  factory IconDetailModel.fromMap(Map<String, dynamic> map, String svgContent) {
    return IconDetailModel(
      id: map['id'] as int,
      iconName: map['icon_name'] as String,
      deckName: map['deck_name'] as String,
      filePath: map['file_path'] as String,
      fileSize: map['file_size'] as int,
      svgContent: svgContent,
      description: map['description'] as String?,
      tags: map['tags'] as String?,
    );
  }
}

class IconDetailController {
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

  static Future<IconDetailModel?> fetchIconDetailById(int id) async {
    try {
      final db = await _getDatabase();
      if (db == null) return null;

      final List<Map<String, dynamic>> maps = await db.query(
        'icons',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (maps.isNotEmpty) {
        final row = maps.first;
        String path = row['file_path'] as String;
        String svgContent = '';

        final file = File(path);
        if (await file.exists()) {
          svgContent = await file.readAsString();
        }

        return IconDetailModel.fromMap(row, svgContent);
      }
    } catch (e) {
      print("Error fetching icon detail by id: $e");
    }
    return null;
  }
}
