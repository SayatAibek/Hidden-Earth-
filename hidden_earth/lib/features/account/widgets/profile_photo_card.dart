import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../repositories/profile_photo_store.dart';
import '../repositories/profile_photo_store_factory.dart';

class ProfilePhotoCard extends StatefulWidget {
  const ProfilePhotoCard({super.key, this.store});

  final ProfilePhotoStore? store;

  @override
  State<ProfilePhotoCard> createState() => _ProfilePhotoCardState();
}

class _ProfilePhotoCardState extends State<ProfilePhotoCard> {
  final ImagePicker _picker = ImagePicker();

  late final ProfilePhotoStore _store;

  Uint8List? _photo;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    _store = widget.store ?? createProfilePhotoStore();

    _loadPhoto();
  }

  Future<void> _loadPhoto() async {
    try {
      final photo = await _store.read();

      if (!mounted) return;

      setState(() {
        _photo = photo;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'Could not load your profile photo.';
      });
    }
  }

  Future<void> _choosePhoto(ImageSource source) async {
    if (_busy) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 75,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      await _store.write(bytes);

      if (!mounted) return;

      setState(() {
        _photo = bytes;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'Could not take or save the photo.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<void> _removePhoto() async {
    if (_busy || _photo == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove profile photo?'),
          content: const Text('Your saved photo will be deleted.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await _store.clear();

      if (!mounted) return;

      setState(() {
        _photo = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'Could not remove the photo.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Widget _avatar() {
    final photo = _photo;

    return CircleAvatar(
      radius: 48,
      backgroundColor: const Color(0xFFD7EAE3),
      backgroundImage: photo == null ? null : MemoryImage(photo),
      child: photo == null
          ? const Icon(Icons.person_outline, size: 48, color: Color(0xFF173B32))
          : null,
    );
  }

  Widget _controls() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: _busy ? null : () => _choosePhoto(ImageSource.camera),
          icon: const Icon(Icons.camera_alt_outlined),
          label: const Text('Camera'),
        ),
        OutlinedButton.icon(
          onPressed: _busy ? null : () => _choosePhoto(ImageSource.gallery),
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Gallery'),
        ),
        if (_photo != null)
          TextButton.icon(
            onPressed: _busy ? null : _removePhoto,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Remove'),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _avatar(),
        const SizedBox(height: 12),
        _controls(),
        const SizedBox(height: 4),
        Text(
          'Photo saved on this device',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (_busy) ...[
          const SizedBox(height: 8),
          const CircularProgressIndicator(),
        ],
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(
            _error ?? '',
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
  }
}
