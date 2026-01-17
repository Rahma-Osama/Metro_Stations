import 'package:flutter/material.dart';
import 'package:get/get.dart';


class SelectionStation extends StatefulWidget {
  final String hint;
  final List<String> items;
  final void Function(String)? onSelected;

  const SelectionStation({super.key, required this.hint, required this.items, this.onSelected});

  @override
  State<SelectionStation> createState() => _SelectionStationState();
}

class _SelectionStationState extends State<SelectionStation> {
  late String selectedValue;

  @override
  void initState() {
    super.initState();
    selectedValue = widget.hint;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(selectedValue),
            PopupMenuButton<String>(
              icon: const Icon(Icons.arrow_drop_down),
              onSelected: (value) {
                setState(() { selectedValue = value; });
                widget.onSelected?.call(value);
              },
              itemBuilder: (_) => widget.items
                  .map((item) => PopupMenuItem(value: item, child: Text(item)))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}