import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/saved_place.dart';
import '../providers/collection_notifier.dart';

class EditSavedPlaceScreen extends StatefulWidget {
  const EditSavedPlaceScreen({super.key, required this.place});

  final SavedPlace place;

  @override
  State<EditSavedPlaceScreen> createState() => _EditSavedPlaceScreenState();
}

class _EditSavedPlaceScreenState extends State<EditSavedPlaceScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _countryController;
  late final TextEditingController _categoryController;
  late final TextEditingController _dateController;
  late final TextEditingController _budgetController;
  late final TextEditingController _notesController;

  late String _status;
  late int _rating;

  bool _saving = false;
  bool _allowPop = false;
  bool _confirmingExit = false;

  @override
  void initState() {
    super.initState();

    final place = widget.place;

    _nameController = TextEditingController(text: place.name);

    _countryController = TextEditingController(text: place.country);

    _categoryController = TextEditingController(text: place.category);

    _dateController = TextEditingController(text: place.visitDate);

    _budgetController = TextEditingController(
      text: place.budget == 0 ? '' : place.budget.toString(),
    );

    _notesController = TextEditingController(text: place.notes);

    _status = place.status;
    _rating = place.rating;

    _nameController.addListener(_onFormChanged);
    _countryController.addListener(_onFormChanged);
    _categoryController.addListener(_onFormChanged);
    _dateController.addListener(_onFormChanged);
    _budgetController.addListener(_onFormChanged);
    _notesController.addListener(_onFormChanged);
  }

  void _onFormChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  // Check whether the form has unsaved changes.
  bool get _isDirty {
    final original = widget.place;

    final budgetText = _budgetController.text.trim();

    final currentBudget = budgetText.isEmpty
        ? 0.0
        : double.tryParse(budgetText);

    return _nameController.text.trim() != original.name ||
        _countryController.text.trim() != original.country ||
        _categoryController.text.trim() != original.category ||
        _dateController.text.trim() != original.visitDate ||
        currentBudget != original.budget ||
        _notesController.text.trim() != original.notes ||
        _status != original.status ||
        _rating != original.rating;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _countryController.dispose();
    _categoryController.dispose();
    _dateController.dispose();
    _budgetController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  // Safely close the screen after Save or Discard.
  void _closeScreen(bool saved) {
    if (!mounted) return;

    setState(() {
      _allowPop = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Navigator.of(context).pop(saved);
    });
  }

  // Ask before discarding unsaved changes.
  Future<void> _tryLeave() async {
    if (_saving || _confirmingExit) return;

    if (!_isDirty) {
      _closeScreen(false);
      return;
    }

    _confirmingExit = true;

    try {
      final discard = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Discard changes?'),
            content: const Text(
              'You have unsaved changes. '
              'Do you want to leave without saving?',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(false);
                },
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(true);
                },
                child: const Text('Discard'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      if (discard == true) {
        _closeScreen(false);
      }
    } finally {
      _confirmingExit = false;
    }
  }

  // Choose visit date.
  Future<void> _chooseDate() async {
    final initial = DateTime.tryParse(_dateController.text) ?? DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (!mounted || date == null) return;

    _dateController.text =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  // Save changes to MockAPI.
  Future<void> _save() async {
    if (_saving) return;

    if (_formKey.currentState?.validate() != true) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _saving = true;
    });

    final original = widget.place;

    final updated = SavedPlace(
      id: original.id,
      placeId: original.placeId,
      name: _nameController.text.trim(),
      country: _countryController.text.trim(),
      category: _categoryController.text.trim(),
      visitDate: _dateController.text.trim(),
      budget: double.tryParse(_budgetController.text.trim()) ?? 0,
      status: _status,
      rating: _rating,
      notes: _notesController.text.trim(),
      imageUrl: original.imageUrl,
    );

    final notifier = context.read<CollectionNotifier>();

    final success = await notifier.updatePlace(updated);

    if (!mounted) return;

    if (success) {
      setState(() {
        _saving = false;
      });

      // Close without showing Discard dialog.
      _closeScreen(true);
    } else {
      setState(() {
        _saving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(notifier.error ?? 'Unable to save changes')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<bool>(
      canPop: _allowPop || (!_saving && !_isDirty),
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        await _tryLeave();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Edit Saved Place')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // Place name.
                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Place name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a place name';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Country.
                  TextFormField(
                    controller: _countryController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Country',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Category.
                  TextFormField(
                    controller: _categoryController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Travel status.
                  DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: const InputDecoration(
                      labelText: 'Travel status',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'wishlist',
                        child: Text('Wishlist'),
                      ),
                      DropdownMenuItem(
                        value: 'planned',
                        child: Text('Planned'),
                      ),
                      DropdownMenuItem(
                        value: 'visited',
                        child: Text('Visited'),
                      ),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() {
                                _status = value;
                              });
                            }
                          },
                  ),

                  const SizedBox(height: 16),

                  // Visit date.
                  TextFormField(
                    controller: _dateController,
                    readOnly: true,
                    onTap: _saving ? null : _chooseDate,
                    decoration: InputDecoration(
                      labelText: 'Visit date (optional)',
                      hintText: 'YYYY-MM-DD',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: _saving ? null : _chooseDate,
                        icon: const Icon(Icons.calendar_month),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Budget.
                  TextFormField(
                    controller: _budgetController,
                    textInputAction: TextInputAction.next,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Budget',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return null;
                      }

                      final budget = double.tryParse(value.trim());

                      if (budget == null || !budget.isFinite || budget < 0) {
                        return 'Enter a valid budget';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Rating.
                  DropdownButtonFormField<int>(
                    initialValue: _rating.clamp(0, 5),
                    decoration: const InputDecoration(
                      labelText: 'Rating',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (var rating = 0; rating <= 5; rating++)
                        DropdownMenuItem(
                          value: rating,
                          child: Text(
                            rating == 0 ? 'Not rated' : '$rating / 5',
                          ),
                        ),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() {
                                _rating = value;
                              });
                            }
                          },
                  ),

                  const SizedBox(height: 16),

                  // Personal notes.
                  TextFormField(
                    controller: _notesController,
                    maxLines: 4,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Personal notes',
                      hintText: 'Why do you want to visit this place?',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Save changes.
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(_saving ? 'Saving...' : 'Save Changes'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
