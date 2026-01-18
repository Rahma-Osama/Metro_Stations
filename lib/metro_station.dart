import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  List<Station> allStations = [];

  @override
  void initState() {
    super.initState();
    loadStations();
  }

  Future<void> loadStations() async {
    final data = await rootBundle.loadString('assets/data/stations.json');
    final List<dynamic> jsonList = jsonDecode(data);

    setState(() {
      allStations = jsonList.map((e) => Station(e['name'], e['lat'], e['lng'])).toList();
    });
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
              // Start Station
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

              // Nearest Station Button (simplified)
              ElevatedButton(
                onPressed: getNearestStation,
                child: const Text("Nearest Station"),
              ),
              const SizedBox(height: 20),

              // Address Input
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
                    onPressed: getNearestStationFromAddress,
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

  // Nearest Station from Address
  Future<void> getNearestStationFromAddress() async {
    print(addressController.text);
    if (addressController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter an address');
      return;
    }

    try {
      List<Location> locations = await locationFromAddress(addressController.text);
      print(locations.length);
      final double lat = locations.first.latitude;
      final double lng = locations.first.longitude;

      Station nearest = allStations.first;
      double minDistance = Geolocator.distanceBetween(lat, lng, nearest.lat, nearest.lng);

      for (final station in allStations) {
        final distance = Geolocator.distanceBetween(lat, lng, station.lat, station.lng);
        if (distance < minDistance) {
          minDistance = distance;
          nearest = station;
        }
      }

      setState(() {
        endController.text = nearest.name;
      });
    } catch (e) {
      Get.snackbar('Error', 'Could not find this address');
    }
  }

  // Nearest Station from device location
  Future<void> getNearestStation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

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
    });
  }
}
