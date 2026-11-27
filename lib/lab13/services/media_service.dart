import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';

class MediaService {
  final ImagePicker picker = ImagePicker();

  Future<XFile?> pickPhoto(ImageSource source) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();

      if (status.isPermanentlyDenied) {
        await openAppSettings();
        throw Exception(
          'Enable camera permission in Settings.',
        );
      }

      if (!status.isGranted) {
        throw Exception('Camera permission denied.');
      }
    }

    return picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1080,
    );
  }

  Future<String> savePhoto(String path) async {
    final directory = await getApplicationDocumentsDirectory();

    final photosDirectory = Directory(
      '${directory.path}/diary_photos',
    );

    await photosDirectory.create(recursive: true);

    final extension = path.split('.').last;

    final fileName =
        '${DateTime.now().microsecondsSinceEpoch}.$extension';

    final savedFile = await File(path).copy(
      '${photosDirectory.path}/$fileName',
    );

    return savedFile.path;
  }
}
