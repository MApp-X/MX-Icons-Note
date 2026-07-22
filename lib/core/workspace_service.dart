import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WorkspaceService {
  static const String _pathKey = 'selected_workspace_path';

  static Future<String?> getWorkspacePath() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pathKey);
  }

  static Future<bool> isPathSelected() async {
    final path = await getWorkspacePath();
    return path != null && path.isNotEmpty;
  }

  static Future<String?> selectDirectory() async {
    String? selectedDirectory = await FilePicker.getDirectoryPath(
      dialogTitle: 'Select Workspace Directory',
    );

    if (selectedDirectory != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_pathKey, selectedDirectory);
      return selectedDirectory;
    }
    return null;
  }

  static Future<String?> updateDirectory() async {
    return await selectDirectory();
  }
}
