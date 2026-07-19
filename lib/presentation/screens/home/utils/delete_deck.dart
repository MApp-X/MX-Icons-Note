import 'dart:io';
import 'package:path_provider/path_provider.dart';

class DeleteDeck {
  static Future<void> remove(String deckName) async {
    try {
      final directory = await getApplicationDocumentsDirectory();

      final sanitizedName = deckName
          .replaceAll(RegExp(r'[^\w\s-]'), '')
          .replaceAll(' ', '_')
          .toLowerCase();

      final file = File('${directory.path}/deck_$sanitizedName.json');

      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print("Error deleting deck JSON from storage: $e");
      rethrow;
    }
  }
}
