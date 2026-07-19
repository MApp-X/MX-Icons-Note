import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class StorageHelper {
  static Future<File> _getDeckFile(String deckName) async {
    final directory = await getApplicationDocumentsDirectory();
    final sanitizedName = deckName
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(' ', '_')
        .toLowerCase();
    return File('${directory.path}/deck_$sanitizedName.json');
  }

  static Future<void> saveDeckPermanently(Map<String, dynamic> deckJson) async {
    try {
      final file = await _getDeckFile(deckJson['deck_name']);
      final String jsonString = jsonEncode(deckJson);
      await file.writeAsString(jsonString);
    } catch (e) {
      print("Error saving deck JSON to storage: $e");
      rethrow;
    }
  }
}
