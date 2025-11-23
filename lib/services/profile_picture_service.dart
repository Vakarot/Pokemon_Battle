import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class ProfilePictureService {
  static final ImagePicker _picker = ImagePicker();

  // Memilih gambar dari galeri
  static Future<File?> pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('Error picking image from gallery: $e');
      return null;
    }
  }

  // Memilih gambar dari kamera
  static Future<File?> pickFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('Error picking image from camera: $e');
      return null;
    }
  }

  // Simpan gambar ke direktori aplikasi
  static Future<String?> saveImage(File imageFile, String username) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final String fileName = 'profile_$username.png';
      final String path = '${directory.path}/$fileName';

      // Salin file ke direktori aplikasi
      final File savedImage = await imageFile.copy(path);
      return savedImage.path;
    } catch (e) {
      print('Error saving image: $e');
      return null;
    }
  }

  // Menghapus gambar profil
  static Future<bool> deleteImage(String? imagePath) async {
    try {
      if (imagePath == null) return false;
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }

  // Mengecek apakah file ada
  static Future<bool> imageExists(String? imagePath) async {
    if (imagePath == null) return false;
    final file = File(imagePath);
    return await file.exists();
  }
}
