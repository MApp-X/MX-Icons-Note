import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'core/workspace_dialog.dart';
import 'presentation/screens/home/home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await windowManager.ensureInitialized();

  WindowOptions windowOptions = const WindowOptions(
    size: Size(1080, 720),
    minimumSize: Size(900, 600),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.normal,
  );

  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.setTitle('MX Icons & Note');
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MX Icons & Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, fontFamily: 'Inter'),
      home: const WorkspaceCheckWrapper(),
    );
  }
}

class WorkspaceCheckWrapper extends StatefulWidget {
  const WorkspaceCheckWrapper({super.key});

  @override
  State<WorkspaceCheckWrapper> createState() => _WorkspaceCheckWrapperState();
}

class _WorkspaceCheckWrapperState extends State<WorkspaceCheckWrapper> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WorkspaceDialog.checkAndShowDialog(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const HomeScreen();
  }
}
