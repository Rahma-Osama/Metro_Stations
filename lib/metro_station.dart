import 'package:flutter/material.dart';
import 'package:stations/widgets/logic.dart';
import 'package:stations/widgets/metor_lines.dart';
import 'package:stations/widgets/selection_station.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

// تعريف محطة مع إحداثيات
class Station {
  final String name;
  final double lat;
  final double lng;

  Station(this.name, this.lat, this.lng);
}

class MetroStation extends StatefulWidget {
  const MetroStation({super.key});

  @override
  State<MetroStation> createState() => _MetroStationState();
}

class _MetroStationState extends State<MetroStation> {
  final TextEditingController startController = TextEditingController();
  final TextEditingController endController = TextEditingController();

  String result = "";
  String nearestStation = "";

  // دمج كل المحطات في قائمة واحدة
  late final List<Station> allStations;

  @override
  void initState() {
    super.initState();
    // مثال: لازم تعدلي الإحداثيات حسب المحطات الحقيقية
    allStations = [
      ...line1.map((name) => Station(name, 30.0444, 31.2357)),
      ...line2.map((name) => Station(name, 30.0500, 31.2333)),
      ...line3.map((name) => Station(name, 30.0600, 31.2200)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final stationNames = allStations.map((s) => s.name).toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Metro Route Planner")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SelectionStation(
              hint: "Start Station",
              items: stationNames,
              onSelected: (value) => startController.text = value,
            ),
            const SizedBox(height: 10),
            SelectionStation(
              hint: "End Station",
              items: stationNames,
              onSelected: (value) => endController.text = value,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  result = getFullRoute(
                    startController.text,
                    endController.text,
                  );
                });
              },
              child: const Text("Calculate Route"),
            ),
            const SizedBox(height: 20),
            Text(
              result,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await getNearestStation();
              },
              child: const Text("Nearest Station"),
            ),
            const SizedBox(height: 10),
            Text(
              nearestStation,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  // دالة لإيجاد أقرب محطة
  Future<void> getNearestStation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.snackbar('Error', 'Location services are disabled.');
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Get.snackbar('Error', 'Location permissions are denied');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      Get.snackbar(
        'Error',
        'Location permissions are permanently denied, we cannot request permissions.',
      );
      return;
    }

    final position = await Geolocator.getCurrentPosition();

    // إيجاد أقرب محطة
    Station nearest = allStations.first;
    double minDistance = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      nearest.lat,
      nearest.lng,
    );

    for (final station in allStations) {
      double distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        station.lat,
        station.lng,
      );
      if (distance < minDistance) {
        minDistance = distance;
        nearest = station;
      }
    }

    setState(() {
      nearestStation =
          "Nearest Station: ${nearest.name} (${minDistance/1000} )";
    });

  
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${nearest.lat},${nearest.lng}',
    );
    launchUrl(uri);
  }
}
