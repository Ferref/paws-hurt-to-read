import 'package:flutter/material.dart';

const EdgeInsets _searchPadding = EdgeInsets.fromLTRB(16, 8, 16, 8);

class SearchBarWidget extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const SearchBarWidget({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: _searchPadding,
      child: TextField(
        onChanged: onChanged,
        decoration: const InputDecoration(
          hintText: 'Search books...',
          prefixIcon: Icon(Icons.search),
        ),
      ),
    );
  }
}
