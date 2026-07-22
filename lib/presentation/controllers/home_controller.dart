import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../core/workspace_service.dart';

class IconModel {
  final int id;
  final String iconName;
  final String deckName;
  final String filePath;
  final int fileSize;
  final String svgContent;

  IconModel({
    required this.id,
    required this.iconName,
    required this.deckName,
    required this.filePath,
    required this.fileSize,
    required this.svgContent,
  });

  factory IconModel.fromMap(Map<String, dynamic> map, String svgContent) {
    return IconModel(
      id: map['id'] as int,
      iconName: map['icon_name'] as String,
      deckName: map['deck_name'] as String,
      filePath: map['file_path'] as String,
      fileSize: map['file_size'] as int,
      svgContent: svgContent,
    );
  }
}

class HomeController {
  static Database? _db;
  static String? _currentWorkspacePath;

  static Future<void> resetDatabase() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
    }
    _db = null;
    _currentWorkspacePath = null;
  }

  static Future<Database?> _getDatabase() async {
    final workspacePath = await WorkspaceService.getWorkspacePath();
    if (workspacePath == null || workspacePath.isEmpty) {
      await resetDatabase();
      return null;
    }

    if (_currentWorkspacePath != workspacePath) {
      await resetDatabase();
      _currentWorkspacePath = workspacePath;
    }

    if (_db != null && _db!.isOpen) return _db;

    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final dbPath = p.join(workspacePath, 'data.db');
    if (!await File(dbPath).exists()) {
      return null;
    }

    _db = await databaseFactory.openDatabase(dbPath);
    return _db;
  }

  static Future<List<IconModel>> fetchAllIcons() async {
    List<IconModel> iconList = [];
    try {
      final db = await _getDatabase();
      if (db == null) return [];

      final List<Map<String, dynamic>> maps = await db.query(
        'icons',
        columns: ['id', 'icon_name', 'deck_name', 'file_path', 'file_size'],
      );

      for (var row in maps) {
        String path = row['file_path'] as String;
        String svgContent = '';

        final file = File(path);
        if (await file.exists()) {
          svgContent = await file.readAsString();
        }

        iconList.add(IconModel.fromMap(row, svgContent));
      }
    } catch (e) {
      print("Error fetching icons: $e");
    }
    return iconList;
  }
}
