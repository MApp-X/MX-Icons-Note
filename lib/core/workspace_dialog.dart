import 'package:flutter/material.dart';
import 'workspace_service.dart';

class WorkspaceDialog {
  static Future<void> checkAndShowDialog(BuildContext context) async {
    bool isSelected = await WorkspaceService.isPathSelected();

    if (!isSelected && context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: const Text('Select Workspace'),
            content: const Text(
              'Please select a directory on your computer to save your icons, decks, and database.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  String? selectedPath =
                      await WorkspaceService.selectDirectory();
                  if (selectedPath != null && dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }
                },
                child: const Text('Browse Folder'),
              ),
            ],
          );
        },
      );
    }
  }
}
