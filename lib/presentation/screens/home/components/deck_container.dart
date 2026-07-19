import 'package:flutter/material.dart';
import '../utils/find_deck.dart';
import '../utils/delete_deck.dart';
import '../../deck_view/deck_view.dart';

class DeckContainer extends StatefulWidget {
  const DeckContainer({super.key});

  @override
  State<DeckContainer> createState() => DeckContainerState();
}

class DeckContainerState extends State<DeckContainer> {
  late Future<List<String>> _decksFuture;

  @override
  void initState() {
    super.initState();
    _decksFuture = FindDeck.fetchSavedDeckNames();
  }

  void refreshDecks() {
    if (mounted) {
      setState(() {
        _decksFuture = FindDeck.fetchSavedDeckNames();
      });
    }
  }

  void _showContextMenu(
    BuildContext context,
    Offset globalPosition,
    String deckName,
  ) async {
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    final relativePosition = RelativeRect.fromRect(
      Rect.fromLTWH(globalPosition.dx, globalPosition.dy, 0, 0),
      Offset.zero & overlay.size,
    );

    final String? selected = await showMenu<String>(
      context: context,
      position: relativePosition,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      color: Colors.white,
      items: [
        const PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
              SizedBox(width: 8),
              Text(
                'Delete',
                style: TextStyle(color: Colors.redAccent, fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );

    if (selected == 'delete') {
      _handleDeleteDeck(deckName);
    }
  }

  void _handleDeleteDeck(String deckName) async {
    try {
      await DeleteDeck.remove(deckName);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$deckName deleted successfully!')),
        );
        refreshDecks();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to delete deck: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<String>>(
      future: _decksFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF2563EB)),
          );
        }

        if (snapshot.hasError ||
            snapshot.data == null ||
            snapshot.data!.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.folder_open, size: 48, color: Color(0xFFA1A1AA)),
                SizedBox(height: 12),
                Text(
                  'No decks found. Create your first icon deck!',
                  style: TextStyle(fontSize: 14, color: Color(0xFF71717A)),
                ),
              ],
            ),
          );
        }

        final decks = snapshot.data!;

        return GridView.builder(
          padding: const EdgeInsets.all(24),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.3,
          ),
          itemCount: decks.length,
          itemBuilder: (context, index) {
            return GestureDetector(
              onSecondaryTapDown: (details) {
                _showContextMenu(context, details.globalPosition, decks[index]);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAFA),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE4E4E7)),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DeckViewScreen(deckName: decks[index]),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.style_outlined,
                              color: Color(0xFF2563EB),
                              size: 20,
                            ),
                          ),
                          Text(
                            decks[index],
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF18181B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
