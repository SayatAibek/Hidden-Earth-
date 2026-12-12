import 'dart:async';

import 'package:flutter/material.dart';

/// Keeps the original 500 ms debounce and server-side destination search.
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
    final colors = Theme.of(context).colorScheme;
    final roundBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(32),
      borderSide: BorderSide(color: colors.outline, width: 1.4),
    );

    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search city or country',
        filled: true,
        fillColor: colors.surface,
        border: roundBorder,
        enabledBorder: roundBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        prefixIcon: Icon(Icons.search, color: colors.primary),
        suffixIcon: IconButton(
          tooltip: 'Search destination',
          icon: Icon(Icons.arrow_forward, color: colors.primary),
          onPressed: () => _submit(_controller.text),
        ),
      ),
      onChanged: _scheduleSearch,
      onSubmitted: _submit,
    );
  }
}
