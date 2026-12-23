import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../core/constants/app_constants.dart';

class StorageService {
  StorageService(this._storage);
  final FirebaseStorage _storage;
  final _picker = ImagePicker();

  /// Lets the admin pick a photo, scaled down so it stays well under the 5 MB storage limit.
  Future<XFile?> pickImage() =>
      _picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, maxHeight: 1600, imageQuality: 82);

  /// Uploads to [folder] (food_images, category_images or offer_images) and returns the download URL.
  Future<String> uploadImage(String folder, XFile file) async {
    final bytes = await File(file.path).length();
    if (bytes > AppConstants.maxImageBytes) {
      throw Exception('That image is over 5 MB. Choose a smaller one.');
    }
    // PNG and WebP keep their see-through background, so food cut out of its photo stays cut out.
    final dot = file.path.lastIndexOf('.');
    final (ext, type) = switch (dot < 0 ? '' : file.path.substring(dot + 1).toLowerCase()) {
      'png' => ('png', 'image/png'),
      'webp' => ('webp', 'image/webp'),
      _ => ('jpg', 'image/jpeg'),
    };
    final ref = _storage.ref('$folder/${DateTime.now().millisecondsSinceEpoch}.$ext');
    await ref.putFile(File(file.path), SettableMetadata(contentType: type));
    return ref.getDownloadURL();
  }
}
