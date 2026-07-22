import 'home_controller.dart';

class DeckStatsModel {
  final int totalIcons;
  final int totalDecks;

  DeckStatsModel({required this.totalIcons, required this.totalDecks});
}

class DeckStatsController {
  static Future<DeckStatsModel> fetchDeckStats() async {
    try {
      final List<IconModel> allIcons = await HomeController.fetchAllIcons();

      final Set<String> uniqueDecks = {};

      for (var icon in allIcons) {
        if (icon.deckName.trim().isNotEmpty) {
          uniqueDecks.add(icon.deckName.trim());
        }
      }

      return DeckStatsModel(
        totalIcons: allIcons.length,
        totalDecks: uniqueDecks.length,
      );
    } catch (e) {
      return DeckStatsModel(totalIcons: 0, totalDecks: 0);
    }
  }
}
