import 'package:flutter/material.dart';
import '../../../core/workspace_service.dart';
import '../../controllers/deck_controller.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  bool _isUpdated = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pop(context, _isUpdated);
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF18181B)),
            onPressed: () => Navigator.pop(context, _isUpdated),
          ),
          title: const Text(
            'Settings',
            style: TextStyle(
              color: Color(0xFF18181B),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 20.0,
              ),
              children: [
                // ১. Update Root Folder Card
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE4E4E7)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: const Icon(
                        Icons.folder_open,
                        color: Color(0xFF2563EB),
                        size: 24,
                      ),
                      title: const Text(
                        'Update Selected Folder / Root Folder',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF18181B),
                        ),
                      ),
                      subtitle: const Text(
                        'Change the main directory for your icons',
                        style: TextStyle(color: Color(0xFF71717A)),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: Color(0xFF71717A),
                      ),
                      onTap: () async {
                        final newPath =
                            await WorkspaceService.updateDirectory();

                        if (newPath != null && context.mounted) {
                          _isUpdated = true;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Root folder updated to: $newPath'),
                              backgroundColor: const Color(0xFF2563EB),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ২. Delete All Data Card
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFEE2E2)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: const Icon(
                        Icons.delete_forever_outlined,
                        color: Color(0xFFDC2626),
                        size: 24,
                      ),
                      title: const Text(
                        'Delete All Decks & Data',
                        style: TextStyle(
                          color: Color(0xFFDC2626),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'Clear all saved data permanently',
                        style: TextStyle(color: Color(0xFF71717A)),
                      ),
                      onTap: () {
                        _showDeleteConfirmationDialog(context);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Are you sure?',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'This action will permanently delete all your icons and saved data. This cannot be undone.\n\n'
            '⚠️ Note: Please make sure the workspace folder or any of its files (like data.db) are not open in File Explorer or any other software, otherwise deletion will fail.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Color(0xFF71717A)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                Navigator.pop(dialogContext);

                bool success = await DeckController.clearWorkspaceData();

                if (success && context.mounted) {
                  _isUpdated = true;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('All data & decks deleted successfully.'),
                      backgroundColor: Color(0xFFDC2626),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: const Text(
                'Delete All',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
