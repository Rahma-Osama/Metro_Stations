import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:stations/widgets/selection_station.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:stations/widgets/metor_lines.dart';
import 'package:stations/widgets/logic.dart';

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
  final TextEditingController addressController = TextEditingController();

  String result = "";
  String nearestStation = "";

  late final List<Station> allStations;

  @override
  void initState() {
    super.initState();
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
        child: SingleChildScrollView(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: SelectionStation(
                      hint: "Start Station",
                      items: stationNames,
                      selectedValue: stationNames.contains(startController.text)
                          ? startController.text
                          : null,
                      onSelected: (value) {
                        setState(() => startController.text = value);
                      },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.location_pin),
                    onPressed: () async {
                      if (startController.text.isEmpty) {
                        Get.snackbar('Error', 'Please select a start station');
                        return;
                      }
                      final station = allStations.firstWhere(
                        (s) => s.name == startController.text,
                        orElse: () => allStations.first,
                      );
                      final uri = Uri.parse(
                        'https://www.google.com/maps/search/?api=1&query=${station.lat},${station.lng}',
                      );
                      await launchUrl(uri);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // End Station
              SelectionStation(
                hint: "End Station",
                items: stationNames,
                selectedValue: stationNames.contains(endController.text)
                    ? endController.text
                    : null,
                onSelected: (value) {
                  setState(() => endController.text = value);
                },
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
                child: const Text("Find the Route"),
              ),
              const SizedBox(height: 20),
              Text(
                result,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: getNearestStation,
                child: const Text("Nearest Station"),
              ),
              const SizedBox(height: 10),
              Text(
                nearestStation,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: addressController,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        labelText: "Address",
                        hintText: "Enter destination address",
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                    await  getNearestStationFromAddress();
                    },
                    child: const Text("station"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  
  Future<void> getNearestStationFromAddress() async {
  if (addressController.text.isEmpty) {
    Get.snackbar('Error', 'Please enter an address');
    return;
  }

  try {
    List<Location> locations = await locationFromAddress(addressController.text);
    final double lat = locations.first.latitude;
    final double lng = locations.first.longitude;

    // البحث عن أقرب محطة
    Station nearest = allStations.first;
    double minDistance = Geolocator.distanceBetween(lat, lng, nearest.lat, nearest.lng);

    for (final station in allStations) {
      final distance = Geolocator.distanceBetween(lat, lng, station.lat, station.lng);
      if (distance < minDistance) {
        minDistance = distance;
        nearest = station;
      }
    }

    // تحديث End Station TextField فورًا
    setState(() {
      endController.text = nearest.name;
      nearestStation =
          "Nearest Station: ${nearest.name} (${(minDistance / 1000).toStringAsFixed(2)} km)";
    });

    // عرض النتيجة في Snackbar
    Get.snackbar(
      'Arrival Station',
      'Nearest station to the address is ${nearest.name}',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
    );

    // فتح الموقع في Google Maps (اختياري)
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=${nearest.lat},${nearest.lng}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  } catch (e) {
    Get.snackbar('Error', 'Could not find this address');
  }
}


  Future<void> getNearestStation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.snackbar('Error', 'Location services are disabled.');
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Get.snackbar('Error', 'Location permissions are denied');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      Get.snackbar('Error', 'Location permissions are permanently denied.');
      return;
    }

    final position = await Geolocator.getCurrentPosition();

    Station nearest = allStations.first;
    double minDistance = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      nearest.lat,
      nearest.lng,
    );

    for (final station in allStations) {
      final distance = Geolocator.distanceBetween(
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
      startController.text = nearest.name;
      nearestStation =
          "Nearest Station: ${nearest.name} (${(minDistance / 1000).toStringAsFixed(2)} km)";
    });

    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${nearest.lat},${nearest.lng}',
    );
    await launchUrl(uri);
  }
}
