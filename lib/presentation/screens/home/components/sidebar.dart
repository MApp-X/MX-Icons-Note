import 'package:flutter/material.dart';
import '../../about_developer/about_developer.dart';
import '../../settings/settings.dart';

class Sidebar extends StatelessWidget {
  final Future<void> Function()? onRefresh;

  const Sidebar({super.key, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 256,
      padding: const EdgeInsets.all(20.0),
      decoration: const BoxDecoration(
        color: Color(0xFFF4F4F5),
        border: Border(right: BorderSide(color: Color(0xFFE4E4E7), width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Brand Title
          const SizedBox(height: 10),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFF18181B), Color(0xFF2563EB)],
            ).createShader(bounds),
            child: const Text(
              'MX Icons',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
                color: Colors.white,
              ),
            ),
          ),
          const Text(
            'Motion Mind Ecosystem',
            style: TextStyle(fontSize: 12, color: Color(0xFF71717A)),
          ),
          const SizedBox(height: 32),

          // Menu Items
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Your Icons
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE4E4E7)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.collections_outlined,
                        size: 20,
                        color: Color(0xFF18181B),
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Your Icons',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF18181B),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // About Developer
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AboutDeveloperScreen(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.person_outline,
                          size: 20,
                          color: Color(0xFF52525B),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'About Developer',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF52525B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                // Settings Button
                InkWell(
                  onTap: () async {
                    final isUpdated = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(builder: (context) => const Settings()),
                    );

                    if (isUpdated == true) {
                      await onRefresh?.call();
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.settings_outlined,
                          size: 20,
                          color: Color(0xFF52525B),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Settings',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF52525B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Footer
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFE4E4E7))),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 2),
                Text(
                  'MX Icons & Note ©️',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF27272A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
