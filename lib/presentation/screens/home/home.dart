import 'package:flutter/material.dart';
import '../../controllers/home_controller.dart';
import 'components/sidebar.dart';
import 'components/deck_container.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Key _deckKey = UniqueKey();

  Future<void> _refreshHomeScreen() async {
    await HomeController.resetDatabase();

    if (mounted) {
      setState(() {
        _deckKey = UniqueKey();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          Sidebar(onRefresh: _refreshHomeScreen),
          Expanded(child: DeckContainer(key: _deckKey)),
        ],
      ),
    );
  }
}
