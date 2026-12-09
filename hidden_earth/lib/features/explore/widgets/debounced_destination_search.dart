import 'dart:async';

import 'package:flutter/material.dart';

class DebouncedDestinationSearch extends StatefulWidget {
  const DebouncedDestinationSearch({super.key, required this.onSearch});

  final Future<void> Function(String) onSearch;

  @override
  State<DebouncedDestinationSearch> createState() =>
      _DebouncedDestinationSearchState();
}

class _DebouncedDestinationSearchState
    extends State<DebouncedDestinationSearch> {
  final _controller = TextEditingController();
  Timer? _debounce;

  void _scheduleSearch(String value) {
    _debounce?.cancel();

    final query = value.trim();

    if (query.length < 3) return;

    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      widget.onSearch(query);
    });
  }

  void _submit(String value) {
    _debounce?.cancel();

    final query = value.trim();

    if (query.length < 3) return;

    widget.onSearch(query);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        labelText: 'Search city or country',
        hintText: 'Kyoto, Almaty, Paris...',
        prefixIcon: const Icon(Icons.search),
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          tooltip: 'Search destination',
          icon: const Icon(Icons.arrow_forward),
          onPressed: () => _submit(_controller.text),
        ),
      ),
      onChanged: _scheduleSearch,
      onSubmitted: _submit,
    );
  }
}
