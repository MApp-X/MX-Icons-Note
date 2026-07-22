import 'package:flutter/material.dart';
import '../../../controllers/home_controller.dart';
import '../../../controllers/icon_action_controller.dart';

class IconManageDialog extends StatefulWidget {
  final IconModel icon;
  final VoidCallback onSuccess;

  const IconManageDialog({
    super.key,
    required this.icon,
    required this.onSuccess,
  });

  @override
  State<IconManageDialog> createState() => _IconManageDialogState();
}

class _IconManageDialogState extends State<IconManageDialog> {
  late TextEditingController _svgController;

  @override
  void initState() {
    super.initState();
    _svgController = TextEditingController(text: widget.icon.svgContent);
  }

  @override
  void dispose() {
    _svgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Manage Icon (#${widget.icon.id})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF18181B),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Color(0xFF71717A)),
                  splashRadius: 20,
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFE4E4E7)),
            const SizedBox(height: 16),

            const Text(
              'SVG Content',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF71717A),
              ),
            ),
            const SizedBox(height: 8),

            // Text Field
            TextField(
              controller: _svgController,
              maxLines: 8,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              decoration: InputDecoration(
                hintText: 'Enter SVG Content here...',
                filled: true,
                fillColor: const Color(0xFFF4F4F5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE4E4E7)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE4E4E7)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF2563EB)),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Delete Button
                ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    await IconActionController.deleteIconRecord(widget.icon.id);
                    widget.onSuccess();
                  },
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Delete'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade600,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),

                // Update Button
                ElevatedButton.icon(
                  onPressed: () async {
                    final updatedContent = _svgController.text.trim();
                    Navigator.pop(context);
                    await IconActionController.updateSvgContent(
                      widget.icon.id,
                      updatedContent,
                    );
                    widget.onSuccess();
                  },
                  icon: const Icon(Icons.save, size: 18),
                  label: const Text('Update'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
