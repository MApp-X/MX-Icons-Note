import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class NameChecker {
  static Future<bool> isDeckNameExists(String targetName) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final List<FileSystemEntity> files = directory.listSync();

      for (var file in files) {
        if (file is File &&
            file.path.endsWith('.json') &&
            file.path.contains('deck_')) {
          final String content = await file.readAsString();
          final Map<String, dynamic> json = jsonDecode(content);

          if (json['deck_name'].toString().trim().toLowerCase() ==
              targetName.trim().toLowerCase()) {
            return true; // নাম অলরেডি আছে
          }
        }
      }
      return false; // নাম নেই, ব্যবহার করা যাবে
    } catch (e) {
      print("Error checking deck name: $e");
      return false;
    }
  }
}
