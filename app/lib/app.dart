import 'package:bubble_trouble/home_page.dart';
import 'package:material_ui/material_ui.dart';

/// Root widget for the Bubble Trouble application.
class BubbleTroubleApp extends StatelessWidget {
  const BubbleTroubleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bubble Trouble',
      home: const HomePage(),
    );
  }
}
