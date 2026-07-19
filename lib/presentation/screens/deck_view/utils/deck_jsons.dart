import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class DeckJsons {
  static Future<Map<String, dynamic>?> fetchDeckDataByName(
    String targetDeckName,
  ) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final List<FileSystemEntity> files = directory.listSync();

      for (var file in files) {
        if (file is File &&
            file.path.endsWith('.json') &&
            file.path.contains('deck_')) {
          final String content = await file.readAsString();
          final Map<String, dynamic> json = jsonDecode(content);

          if (json['deck_name'] == targetDeckName) {
            return json;
          }
        }
      }
      return null;
    } catch (e) {
      print("Error fetching deck data: $e");
      return null;
    }
  }
}
