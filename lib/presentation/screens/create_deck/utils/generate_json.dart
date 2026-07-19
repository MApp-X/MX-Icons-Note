import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';

class JsonGenerator {
  static Future<Map<String, dynamic>> buildDeckJson({
    required String name,
    required String description,
    required String tagsString,
    required List<PlatformFile> svgFiles,
  }) async {
    List<String> tags = tagsString.isNotEmpty
        ? tagsString.split(',').map((tag) => tag.trim()).toList()
        : [];

    List<Map<String, dynamic>> iconsList = [];

    for (var file in svgFiles) {
      String svgContent = '';
      if (file.bytes != null) {
        svgContent = utf8.decode(file.bytes!);
      } else if (file.path != null) {
        final ioFile = File(file.path!);
        svgContent = await ioFile.readAsString();
      }

      iconsList.add({
        'icon_name': file.name.replaceAll('.svg', ''),
        'svg_data': svgContent,
      });
    }

    return {
      'deck_name': name,
      'description': description,
      'tags': tags,
      'total_icons': iconsList.length,
      'icons': iconsList,
    };
  }
}
