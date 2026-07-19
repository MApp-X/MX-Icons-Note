import 'package:flutter/material.dart';
import 'components/sidebar.dart';
import 'components/top_bar.dart';
import 'components/deck_container.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<DeckContainerState> _deckContainerKey =
      GlobalKey<DeckContainerState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: Column(
              children: [
                TopBar(deckContainerKey: _deckContainerKey),
                Expanded(child: DeckContainer(key: _deckContainerKey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
