import 'dart:io';
import 'package:flutter/material.dart';

class PhotoPreview extends StatelessWidget {
  final String? photoPath;

  const PhotoPreview({
    super.key,
    required this.photoPath,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        height: 240,
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest,
        child: photoPath == null
            ? const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.camera_alt_outlined,
              size: 75,
            ),
            SizedBox(height: 12),
            Text('No photo selected'),
          ],
        )
            : Image.file(
          File(photoPath!),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Text('Image unavailable'),
            );
          },
        ),
      ),
    );
  }
}
