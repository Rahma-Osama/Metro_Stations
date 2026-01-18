import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SelectionStation extends StatefulWidget {
  final String hint;
  final List<String> items;
  final String? selectedValue;
  final void Function(String)? onSelected;

  const SelectionStation({
    super.key,
    required this.hint,
    required this.items,
    this.selectedValue,
    this.onSelected,
  });

  @override
  State<SelectionStation> createState() => _SelectionStationState();
}

class _SelectionStationState extends State<SelectionStation> {
  late String selectedValue;

  @override
  void initState() {
    super.initState();
    selectedValue = widget.selectedValue ?? widget.hint;
  }

  @override
  void didUpdateWidget(covariant SelectionStation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedValue != null && widget.selectedValue != selectedValue) {
      setState(() {
        selectedValue = widget.selectedValue!;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () async {
          final result = await showSearch<String>(
            context: context,
            delegate: StationSearchDelegate(widget.items),
          );
          if (result != null) {
            setState(() {
              selectedValue = result;
            });
            widget.onSelected?.call(result);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(selectedValue),
              const Icon(Icons.search),
            ],
          ),
        ),
      ),
    );
  }
}

// Delegate خاص بالبحث
class StationSearchDelegate extends SearchDelegate<String> {
  final List<String> stations;

  StationSearchDelegate(this.stations);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, ''), // خروج بدون اختيار
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = stations
        .where((station) => station.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (_, index) => ListTile(
        title: Text(results[index]),
        onTap: () => close(context, results[index]),
      ),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = stations
        .where((station) => station.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (_, index) => ListTile(
        title: Text(suggestions[index]),
        onTap: () => close(context, suggestions[index]),
      ),
    );
  }
}
