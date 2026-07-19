import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class FindDeck {
  static Future<List<String>> fetchSavedDeckNames() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final List<FileSystemEntity> files = directory.listSync();
      List<String> deckNames = [];

      for (var file in files) {
        if (file is File &&
            file.path.endsWith('.json') &&
            file.path.contains('deck_')) {
          final String content = await file.readAsString();
          final Map<String, dynamic> json = jsonDecode(content);
          if (json.containsKey('deck_name')) {
            deckNames.add(json['deck_name']);
          }
        }
      }
      return deckNames;
    } catch (e) {
      print("Error fetching deck names: $e");
      return [];
    }
  }
}
