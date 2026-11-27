import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';

import '../models/diary_entry.dart';
import '../services/media_service.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import '../widgets/photo_preview.dart';
import '../widgets/diary_tile.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  final mediaService = MediaService();
  final locationService = LocationService();
  final storageService = StorageService();

  final captionController = TextEditingController();

  String? photoPath;
  Position? position;
  DateTime? timestamp;

  bool isLoadingLocation = false;
  bool isPickingPhoto = false;
  bool isSaving = false;
  bool isLoadingEntries = true;

  List<DiaryEntry> entries = [];

  @override
  void initState() {
    super.initState();
    loadEntries();
  }

  Future<void> loadEntries() async {
    try {
      final savedEntries = await storageService.loadEntries();

      if (!mounted) return;

      setState(() {
        entries = savedEntries;
      });
    } catch (error) {
      showMessage('Could not load diary: $error');
    } finally {
      if (mounted) {
        setState(() {
          isLoadingEntries = false;
        });
      }
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> pickPhoto(ImageSource source) async {
    if (isPickingPhoto) return;

    setState(() {
      isPickingPhoto = true;
    });

    try {
      final photo = await mediaService.pickPhoto(source);

      if (photo == null || !mounted) return;

      setState(() {
        photoPath = photo.path;
        timestamp = DateTime.now();
        position = null;
      });
    } catch (error) {
      showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          isPickingPhoto = false;
        });
      }
    }
  }

  Future<void> fetchLocation() async {
    if (isLoadingLocation) return;

    setState(() {
      isLoadingLocation = true;
      position = null;
    });

    try {
      final enabled =
      await Geolocator.isLocationServiceEnabled();

      if (!mounted) return;

      if (!enabled) {
        final openSettings = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('GPS is disabled'),
              content: const Text(
                'Please enable location services.',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context, false);
                  },
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context, true);
                  },
                  child: const Text('Open Settings'),
                ),
              ],
            );
          },
        );

        if (openSettings == true) {
          await Geolocator.openLocationSettings();
        }

        return;
      }

      final currentPosition =
      await locationService.getCurrentLocation();

      if (!mounted) return;

      setState(() {
        position = currentPosition;
      });

      showMessage('Location received successfully!');
    } catch (error) {
      showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          isLoadingLocation = false;
        });
      }
    }
  }

  Future<void> saveEntry() async {
    if (isSaving || isLoadingEntries) return;

    final caption = captionController.text.trim();

    if (photoPath == null) {
      showMessage('Please select a photo first.');
      return;
    }

    if (position == null) {
      showMessage('Please fetch GPS location.');
      return;
    }

    if (caption.isEmpty) {
      showMessage('Please enter a caption.');
      return;
    }

    final selectedPath = photoPath!;
    final selectedPosition = position!;
    final selectedTime = timestamp ?? DateTime.now();

    setState(() {
      isSaving = true;
    });

    try {
      final permanentPath =
      await mediaService.savePhoto(selectedPath);

      final entry = DiaryEntry(
        photoPath: permanentPath,
        caption: caption,
        latitude: selectedPosition.latitude,
        longitude: selectedPosition.longitude,
        altitude: selectedPosition.altitude,
        accuracy: selectedPosition.accuracy,
        timestamp: selectedTime,
      );

      final updatedEntries = [entry, ...entries];

      final saved =
      await storageService.saveEntries(updatedEntries);

      if (!saved) {
        throw Exception('Could not save entry.');
      }

      if (!mounted) return;

      setState(() {
        entries = updatedEntries;
        photoPath = null;
        position = null;
        timestamp = null;
      });

      captionController.clear();

      showMessage('Entry saved successfully!');
    } catch (error) {
      showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentPosition = position;

    final timeText = timestamp == null
        ? '--'
        : timestamp!.toLocal().toString().split('.').first;

    final busy =
        isPickingPhoto || isLoadingLocation || isSaving;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Narxoz Photo Journal'),
        centerTitle: true,
      ),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                PhotoPreview(photoPath: photoPath),

                const SizedBox(height: 16),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Location Information',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge,
                        ),

                        const SizedBox(height: 12),

                        Text(
                          '📍 Latitude: '
                              '${currentPosition?.latitude.toStringAsFixed(6) ?? '--'}',
                        ),

                        Text(
                          '📍 Longitude: '
                              '${currentPosition?.longitude.toStringAsFixed(6) ?? '--'}',
                        ),

                        Text(
                          '⛰ Altitude: '
                              '${currentPosition?.altitude.toStringAsFixed(1) ?? '--'} m',
                        ),

                        Text(
                          '🎯 Accuracy: ±'
                              '${currentPosition?.accuracy.toStringAsFixed(1) ?? '--'} m',
                        ),

                        Text('⏰ Timestamp: $timeText'),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: busy
                            ? null
                            : () => pickPhoto(
                          ImageSource.camera,
                        ),
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Take Photo'),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: busy
                            ? null
                            : () => pickPhoto(
                          ImageSource.gallery,
                        ),
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Pick Gallery'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                if (isLoadingLocation)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else
                  FilledButton.icon(
                    onPressed: busy ? null : fetchLocation,
                    icon: const Icon(Icons.my_location),
                    label: const Text(
                      'Fetch Current GPS Location',
                    ),
                  ),

                const SizedBox(height: 20),

                const Divider(),

                const SizedBox(height: 12),

                TextField(
                  controller: captionController,
                  enabled: !isSaving,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Caption',
                    hintText: 'Describe your photo',
                    prefixIcon: Icon(Icons.edit_note),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                FilledButton.icon(
                  onPressed: busy || isLoadingEntries
                      ? null
                      : saveEntry,
                  icon: isSaving
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(Icons.save),
                  label: Text(
                    isSaving
                        ? 'Saving...'
                        : 'SAVE ENTRY TO DIARY',
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  'Diary Entries (${entries.length})',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge,
                ),

                const SizedBox(height: 12),

                if (isLoadingEntries)
                  const Center(
                    child: CircularProgressIndicator(),
                  )
                else if (entries.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text('No diary entries yet'),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics:
                    const NeverScrollableScrollPhysics(),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      return DiaryTile(
                        entry: entries[index],
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
