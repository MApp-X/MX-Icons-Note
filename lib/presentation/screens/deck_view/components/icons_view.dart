import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class IconsView extends StatelessWidget {
  final List<dynamic> icons;

  const IconsView({super.key, required this.icons});

  @override
  Widget build(BuildContext context) {
    if (icons.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'This deck has no icons.',
            style: TextStyle(color: Color(0xFF71717A), fontSize: 14),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 120,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.0,
      ),
      itemCount: icons.length,
      itemBuilder: (context, index) {
        final iconItem = icons[index] as Map<String, dynamic>;
        final String iconName = iconItem['icon_name'] ?? 'Unnamed';
        final String svgData = iconItem['svg_data'] ?? '';

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE4E4E7)),
          ),
          child: Tooltip(
            message: iconName,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: svgData.isNotEmpty
                        ? SvgPicture.string(
                            svgData,
                            placeholderBuilder: (context) => const Center(
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.image_not_supported,
                            color: Color(0xFFA1A1AA),
                          ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    iconName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF27272A),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
