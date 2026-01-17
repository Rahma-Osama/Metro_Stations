import 'package:flutter/material.dart';
import 'package:stations/metro_station.dart';


class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MetroStation(),
    );
  }
}