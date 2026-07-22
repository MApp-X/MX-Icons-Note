import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../core/workspace_service.dart';
import 'home_controller.dart';

class DeckController {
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

    _db = await databaseFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE icons (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              icon_name TEXT NOT NULL,
              deck_name TEXT NOT NULL,
              deck_description TEXT,
              deck_tag TEXT,
              file_path TEXT NOT NULL,
              file_size INTEGER NOT NULL,
              created_at TEXT NOT NULL,
              last_update TEXT NOT NULL
            )
          ''');
        },
      ),
    );

    return _db;
  }

  static Future<bool> saveDeckWithIcons({
    required String deckName,
    required String description,
    required String tags,
    required List<PlatformFile> svgFiles,
  }) async {
    try {
      final db = await _getDatabase();
      final workspacePath = await WorkspaceService.getWorkspacePath();

      if (db == null || workspacePath == null || workspacePath.isEmpty) {
        return false;
      }

      final String deckFolderPath = p.join(workspacePath, deckName);
      final Directory deckDir = Directory(deckFolderPath);
      if (!await deckDir.exists()) {
        await deckDir.create(recursive: true);
      }

      final String currentTime = DateTime.now().toIso8601String();
      final Batch batch = db.batch();

      for (var file in svgFiles) {
        if (file.path == null && file.bytes == null) continue;

        String iconName = p.basenameWithoutExtension(file.name);
        String targetFilePath = p.join(deckFolderPath, file.name);

        if (file.path != null) {
          final File sourceFile = File(file.path!);
          await sourceFile.copy(targetFilePath);
        } else if (file.bytes != null) {
          final File targetFile = File(targetFilePath);
          await targetFile.writeAsBytes(file.bytes!);
        }

        int fileSize = file.size;

        batch.insert('icons', {
          'icon_name': iconName,
          'deck_name': deckName,
          'deck_description': description,
          'deck_tag': tags,
          'file_path': targetFilePath,
          'file_size': fileSize,
          'created_at': currentTime,
          'last_update': currentTime,
        });
      }

      await batch.commit(noResult: true);
      return true;
    } catch (e) {
      print("Error saving deck and files: $e");
      return false;
    }
  }

  static Future<bool> clearWorkspaceData() async {
    try {
      if (_db != null && _db!.isOpen) {
        await _db!.close();
      }
      _db = null;

      await HomeController.resetDatabase();

      final workspacePath = await WorkspaceService.getWorkspacePath();
      if (workspacePath == null || workspacePath.isEmpty) {
        return false;
      }

      final Directory workspaceDir = Directory(workspacePath);

      if (await workspaceDir.exists()) {
        final List<FileSystemEntity> entities = workspaceDir.listSync();
        for (var entity in entities) {
          if (await entity.exists()) {
            await entity.delete(recursive: true);
          }
        }
      }

      return true;
    } catch (e) {
      print("Error clearing workspace data: $e");
      return false;
    }
  }
}
