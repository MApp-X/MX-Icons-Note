import 'package:flutter/material.dart';

class AboutDeveloperScreen extends StatelessWidget {
  const AboutDeveloperScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'About Developer',
          style: TextStyle(
            color: Color(0xFF18181B),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Color(0xFF18181B),
            size: 18,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(color: Color(0xFFE4E4E7), height: 1),
        ),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Developer Information',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF18181B),
              ),
            ),
            SizedBox(height: 16),

            Text(
              'Hello! I am MD Saiful Alom Siam, the Founder and CEO of Motion Mind. This application is part of my exclusive app collection known as MApp X (Motion Mind App Experiment).\n\n'
              'I built this application out of pure personal necessity—specifically to track icons and easily monitor which icons are available across different versions. Currently, I use this tool myself to manage and streamline the MX Icons Ecosystem.\n\n'
              'This project is entirely open-source under the MIT License, meaning anyone is free to download the app, explore the repository, and utilize the source code for their own projects.\n\n'
              'Please note that this is still an active experiment, and there are many exciting features and updates planned for the future. Thank you for checking out my work, and stay tuned!',
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF52525B),
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
