import 'dart:io';
import 'package:flutter/material.dart';

import '../models/diary_entry.dart';

class DiaryTile extends StatelessWidget {
  final DiaryEntry entry;

  const DiaryTile({
    super.key,
    required this.entry,
  });

  @override
  Widget build(BuildContext context) {
    final time = entry.timestamp
        .toLocal()
        .toString()
        .split('.')
        .first;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(entry.photoPath),
                width: 85,
                height: 85,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox(
                    width: 85,
                    height: 85,
                    child: Icon(Icons.broken_image),
                  );
                },
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.caption,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    'Lat: ${entry.latitude.toStringAsFixed(6)}',
                  ),

                  Text(
                    'Lon: ${entry.longitude.toStringAsFixed(6)}',
                  ),

                  Text(
                    'Accuracy: ±${entry.accuracy.toStringAsFixed(1)} m',
                  ),

                  Text(
                    time,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
