import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../controllers/deck_stats_controller.dart';
import '../../../controllers/home_controller.dart';
import '../../create_deck/create_deck.dart';
import 'icon_detail_dialog.dart';
import 'icon_manage_dialog.dart';

class DeckContainer extends StatefulWidget {
  const DeckContainer({super.key});

  @override
  State<DeckContainer> createState() => _DeckContainerState();
}

class _DeckContainerState extends State<DeckContainer> {
  late Future<List<IconModel>> _iconsFuture;
  late Future<DeckStatsModel> _statsFuture;

  // Search & Filter Variables
  final TextEditingController _searchController = TextEditingController();
  List<IconModel> _allIcons = [];
  List<IconModel> _filteredIcons = [];

  // Selected Deck Filter ('All Decks' default)
  String _selectedDeck = 'All Decks';
  List<String> _availableDecks = ['All Decks'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadData() {
    setState(() {
      _statsFuture = DeckStatsController.fetchDeckStats();
      _iconsFuture = HomeController.fetchAllIcons().then((icons) {
        _allIcons = icons;

        // Populate unique decks list dynamically
        final Set<String> deckSet = {'All Decks'};
        for (var icon in icons) {
          if (icon.deckName.trim().isNotEmpty) {
            deckSet.add(icon.deckName.trim());
          }
        }
        _availableDecks = deckSet.toList();

        // If currently selected deck no longer exists, reset to 'All Decks'
        if (!_availableDecks.contains(_selectedDeck)) {
          _selectedDeck = 'All Decks';
        }

        _applyCombinedFilter();
        return icons;
      });
    });
  }

  /// Search + Deck Filter Combined Logic
  void _applyCombinedFilter() {
    final searchLower = _searchController.text.trim().toLowerCase();

    setState(() {
      _filteredIcons = _allIcons.where((icon) {
        // 1. Deck Filter Check
        final matchesDeck =
            (_selectedDeck == 'All Decks') ||
            (icon.deckName.trim().toLowerCase() == _selectedDeck.toLowerCase());

        // 2. Search Text Check
        final matchesSearch =
            searchLower.isEmpty ||
            icon.iconName.toLowerCase().contains(searchLower) ||
            icon.deckName.toLowerCase().contains(searchLower);

        return matchesDeck && matchesSearch;
      }).toList();
    });
  }

  void _showIconDetailPopup(BuildContext context, int iconId) {
    showDialog(
      context: context,
      builder: (context) => IconDetailDialog(iconId: iconId),
    );
  }

  void _showEditDeletePopup(BuildContext context, IconModel icon) {
    showDialog(
      context: context,
      builder: (context) => IconManageDialog(icon: icon, onSuccess: _loadData),
    );
  }

  Widget _buildStatChip(String label, String count, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE4E4E7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF71717A)),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF71717A),
            ),
          ),
          Text(
            count,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF18181B),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Top Section: Stats, Search Bar & New Deck Button
        Container(
          padding: const EdgeInsets.all(24.0),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Color(0xFFF4F4F5), width: 1),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. Left Side: Total Decks & Total Icons Count
              FutureBuilder<DeckStatsModel>(
                future: _statsFuture,
                builder: (context, snapshot) {
                  final stats = snapshot.data;
                  final totalDecks = stats?.totalDecks.toString() ?? '0';
                  final totalIcons = stats?.totalIcons.toString() ?? '0';

                  return Row(
                    children: [
                      _buildStatChip(
                        'Total Decks',
                        totalDecks,
                        Icons.style_outlined,
                      ),
                      const SizedBox(width: 12),
                      _buildStatChip(
                        'Total Icons',
                        totalIcons,
                        Icons.grid_view_rounded,
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(width: 24),

              // 2. Middle Side: Search Bar
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => _applyCombinedFilter(),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF18181B),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search icons or decks...',
                      hintStyle: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFFA1A1AA),
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        size: 18,
                        color: Color(0xFF71717A),
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.clear,
                                size: 16,
                                color: Color(0xFF71717A),
                              ),
                              onPressed: () {
                                _searchController.clear();
                                _applyCombinedFilter();
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: const Color(0xFFF4F4F5),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 0,
                        horizontal: 12,
                      ),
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
                        borderSide: const BorderSide(
                          color: Color(0xFF2563EB),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 24),

              // 3. Right Side: New Deck Button
              ElevatedButton.icon(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CreateDeck()),
                  );

                  if (result == true) {
                    _loadData();
                  }
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text(
                  'New Deck',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),

        // NEW FILTER BAR ROW: Filter By Deck Selection
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          decoration: const BoxDecoration(
            color: Color(0xFFFAFAFA),
            border: Border(
              bottom: BorderSide(color: Color(0xFFE4E4E7), width: 1),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.filter_list_rounded,
                size: 18,
                color: Color(0xFF71717A),
              ),
              const SizedBox(width: 8),
              const Text(
                'Filter Deck:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF71717A),
                ),
              ),
              const SizedBox(width: 12),

              // Deck Filter Dropdown
              Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE4E4E7)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedDeck,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: Color(0xFF71717A),
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF18181B),
                    ),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedDeck = newValue;
                          _applyCombinedFilter();
                        });
                      }
                    },
                    items: _availableDecks.map<DropdownMenuItem<String>>((
                      String value,
                    ) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Icons List Section (Filtered Grid)
        Expanded(
          child: FutureBuilder<List<IconModel>>(
            future: _iconsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF2563EB)),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: SelectableText(
                    'Error loading icons: ${snapshot.error}',
                  ),
                );
              }

              if (_allIcons.isEmpty) {
                return const Center(
                  child: SelectableText(
                    'No icons found in workspace.',
                    style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 14),
                  ),
                );
              }

              if (_filteredIcons.isEmpty) {
                return const Center(
                  child: SelectableText(
                    'No matching icons found.',
                    style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 14),
                  ),
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.all(24),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 140,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.9,
                ),
                itemCount: _filteredIcons.length,
                itemBuilder: (context, index) {
                  final icon = _filteredIcons[index];
                  return GestureDetector(
                    onTap: () => _showIconDetailPopup(context, icon.id),
                    onSecondaryTapUp: (_) =>
                        _showEditDeletePopup(context, icon),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE4E4E7)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: icon.svgContent.isNotEmpty
                                    ? SvgPicture.string(
                                        icon.svgContent,
                                        fit: BoxFit.contain,
                                      )
                                    : const Icon(
                                        Icons.broken_image,
                                        color: Colors.grey,
                                      ),
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              decoration: const BoxDecoration(
                                color: Color(0xFFFAFAFA),
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(12),
                                  bottomRight: Radius.circular(12),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    icon.iconName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF18181B),
                                    ),
                                  ),
                                  Text(
                                    icon.deckName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFFA1A1AA),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
