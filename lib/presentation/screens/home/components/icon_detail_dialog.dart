import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path/path.dart' as p;
import '../../../controllers/icon_detail_controller.dart';

class IconDetailDialog extends StatelessWidget {
  final int iconId;

  const IconDetailDialog({super.key, required this.iconId});

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            title,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFFA1A1AA),
            ),
          ),
          const SizedBox(height: 2),
          SelectableText(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF18181B),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadSvgFile(
    BuildContext context,
    String svgContent,
    String iconName,
  ) async {
    try {
      final sanitizedName = iconName.trim().toLowerCase().replaceAll(
        RegExp(r'[^a-z0-9_-]'),
        '_',
      );
      final fileName = '$sanitizedName.svg';

      String? downloadDirPath;
      if (Platform.isWindows) {
        final userProfile = Platform.environment['USERPROFILE'];
        if (userProfile != null) {
          downloadDirPath = p.join(userProfile, 'Downloads');
        }
      } else if (Platform.isMacOS || Platform.isLinux) {
        final home = Platform.environment['HOME'];
        if (home != null) {
          downloadDirPath = p.join(home, 'Downloads');
        }
      }

      if (downloadDirPath == null) {
        throw Exception('Download folder path not found.');
      }

      final file = File(p.join(downloadDirPath, fileName));
      await file.writeAsString(svgContent);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$fileName saved to Downloads!'),
            duration: const Duration(seconds: 3),
            backgroundColor: const Color(0xFF10B981),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to download SVG: $e'),
            duration: const Duration(seconds: 3),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 650,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SelectableText(
                  'Icon Details',
                  style: TextStyle(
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
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFE4E4E7)),
            const SizedBox(height: 20),

            // Content
            FutureBuilder<IconDetailModel?>(
              future: IconDetailController.fetchIconDetailById(iconId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 250,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  );
                }

                if (snapshot.hasError || snapshot.data == null) {
                  return const SizedBox(
                    height: 250,
                    child: Center(
                      child: SelectableText(
                        'Failed to load details.',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }

                final detail = snapshot.data!;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Side: Preview & Action Buttons
                    Expanded(
                      flex: 1,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: 200,
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4F4F5),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFE4E4E7),
                              ),
                            ),
                            child: detail.svgContent.isNotEmpty
                                ? SvgPicture.string(
                                    detail.svgContent,
                                    fit: BoxFit.contain,
                                  )
                                : const Center(
                                    child: Icon(
                                      Icons.broken_image,
                                      size: 48,
                                      color: Colors.grey,
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 12),

                          // Copy SVG Code Button
                          OutlinedButton.icon(
                            onPressed: detail.svgContent.isNotEmpty
                                ? () {
                                    Clipboard.setData(
                                      ClipboardData(text: detail.svgContent),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'SVG content copied to clipboard!',
                                        ),
                                        duration: Duration(seconds: 2),
                                        backgroundColor: Color(0xFF10B981),
                                      ),
                                    );
                                  }
                                : null,
                            icon: const Icon(Icons.copy_rounded, size: 16),
                            label: const Text('Copy SVG Code'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF2563EB),
                              side: const BorderSide(color: Color(0xFF2563EB)),
                              minimumSize: const Size(double.infinity, 40),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Download SVG Button
                          ElevatedButton.icon(
                            onPressed: detail.svgContent.isNotEmpty
                                ? () => _downloadSvgFile(
                                    context,
                                    detail.svgContent,
                                    detail.iconName,
                                  )
                                : null,
                            icon: const Icon(Icons.download_rounded, size: 16),
                            label: const Text('Download SVG'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              minimumSize: const Size(double.infinity, 40),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),

                    // Right Side: Details Information
                    Expanded(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildInfoRow('Icon Name', detail.iconName),
                          _buildInfoRow('Deck Name', detail.deckName),
                          _buildInfoRow('ID', '#${detail.id}'),
                          _buildInfoRow(
                            'File Size',
                            '${(detail.fileSize / 1024).toStringAsFixed(2)} KB (${detail.fileSize} Bytes)',
                          ),
                          _buildInfoRow(
                            'Description',
                            (detail.description != null &&
                                    detail.description!.isNotEmpty)
                                ? detail.description!
                                : 'N/A',
                          ),
                          _buildInfoRow(
                            'Tags',
                            (detail.tags != null && detail.tags!.isNotEmpty)
                                ? detail.tags!
                                : 'N/A',
                          ),
                          _buildInfoRow('File Path', detail.filePath),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
