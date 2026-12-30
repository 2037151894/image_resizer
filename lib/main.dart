import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() => runApp(const ImageResizerApp());

class ImageResizerApp extends StatelessWidget {
  const ImageResizerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '图片分辨率调整',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
