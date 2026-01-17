import 'package:stations/widgets/metor_lines.dart';

String? getLineOfStation(String station) {
    if (line1.contains(station)) return "Line1";
    if (line2.contains(station)) return "Line2";
    if (line3.contains(station)) return "Line3";
    return null;
  }

  bool isSameStation(String start, String end) {
    return start.trim().toLowerCase() == end.trim().toLowerCase();
  }

  String? getTransferStation(String lineA, String lineB) {
    if ((lineA == "Line1" && lineB == "Line2") || (lineA == "Line2" && lineB == "Line1")) return "Sadat";
    if ((lineA == "Line2" && lineB == "Line3") || (lineA == "Line3" && lineB == "Line2")) return "Attaba";
    if ((lineA == "Line1" && lineB == "Line3") || (lineA == "Line3" && lineB == "Line1")) return "Nasser";
    return null;
  }

  int calculateStations(List<String> line, String start, String end) {
    final startIndex = line.indexOf(start);
    final endIndex = line.indexOf(end);
    return (startIndex - endIndex).abs();
  }

  int calculatePrice(int stations) {
    if (stations <= 9) return 6;
    if (stations <= 16) return 8;
    if (stations <= 23) return 12;
    return 15;
  }

  int calculateExpectedTime({required int stationsCount, required bool hasTransfer}) {
    int time = stationsCount * 2; // 2 minutes per station
    if (hasTransfer) time += 5; // 5 minutes for transfer
    return time;
  }

  String getFullRoute(String start, String end) {
    if (start.isEmpty || end.isEmpty) return "Please select both Start and End stations";
    if (isSameStation(start, end)) return "Start and End stations cannot be the same";

    final startLine = getLineOfStation(start);
    final endLine = getLineOfStation(end);

    if (startLine == null || endLine == null) return "Invalid station name";

    final startList = startLine == "Line1" ? line1 : startLine == "Line2" ? line2 : line3;
    final endList = endLine == "Line1" ? line1 : endLine == "Line2" ? line2 : line3;

    int stations;
    String route;
    bool hasTransfer = startLine != endLine;

    if (!hasTransfer) {
      stations = calculateStations(startList, start, end);
      route = "Take $startLine directly";
    } else {
      final transfer = getTransferStation(startLine, endLine);
      if (transfer == null) return "No transfer station found between $startLine and $endLine";

      stations = calculateStations(startList, start, transfer) + calculateStations(endList, transfer, end);
      route = "Take $startLine → transfer at $transfer → Take $endLine";
    }

    final price = calculatePrice(stations);
    final expectedTime = calculateExpectedTime(stationsCount: stations, hasTransfer: hasTransfer);

    return """
$route
Stations Count: $stations
Expected Time: $expectedTime minutes
Ticket Price: $price EGP
""";
  }