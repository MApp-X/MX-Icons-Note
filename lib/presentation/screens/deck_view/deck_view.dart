import 'package:flutter/material.dart';
import 'utils/deck_jsons.dart';
import 'components/meta_data.dart';
import 'components/icons_view.dart';

class DeckViewScreen extends StatefulWidget {
  final String deckName;

  const DeckViewScreen({super.key, required this.deckName});

  @override
  State<DeckViewScreen> createState() => _DeckViewScreenState();
}

class _DeckViewScreenState extends State<DeckViewScreen> {
  late Future<Map<String, dynamic>?> _deckDataFuture;

  @override
  void initState() {
    super.initState();
    _deckDataFuture = DeckJsons.fetchDeckDataByName(widget.deckName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.deckName,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF18181B),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF18181B)),
          onPressed: () => Navigator.pop(context),
        ),
        shape: const Border(
          bottom: BorderSide(color: Color(0xFFF4F4F5), width: 1),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _deckDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF2563EB)),
            );
          }

          if (snapshot.hasError || snapshot.data == null) {
            return const Center(
              child: Text(
                'Failed to load deck data.',
                style: TextStyle(color: Color(0xFFEF4444), fontSize: 14),
              ),
            );
          }

          final deckData = snapshot.data!;
          final String name = deckData['deck_name'] ?? widget.deckName;
          final String description = deckData['description'] ?? '';
          final List<dynamic>? tags = deckData['tags'];
          final List<dynamic> iconsList = deckData['icons'] ?? [];

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DeckMetaData(name: name, description: description, tags: tags),
                IconsView(icons: iconsList),
              ],
            ),
          );
        },
      ),
    );
  }
}
