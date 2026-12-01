import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  // Upload profile image and return download URL
  static Future<String?> uploadProfileImage(File imageFile, String userId) async {
    try {
      // Compress image
      final compressedFile = await compressImage(imageFile);
      
      // Create a reference to the location where we'll store the file
      final storageRef = _storage.ref().child('profile_images/$userId.jpg');
      
      // Upload compressed file
      await storageRef.putFile(compressedFile);
      
      // Get download URL
      final downloadUrl = await storageRef.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      print('Error uploading profile image: $e');
      return null;
    }
  }

  // Upload a picked profile photo on any platform. On the web there is no
  // file path, so the bytes are uploaded directly (uncompressed).
  static Future<String?> uploadProfilePhoto(XFile photo, String userId) async {
    if (!kIsWeb) return uploadProfileImage(File(photo.path), userId);
    try {
      final storageRef = _storage.ref().child('profile_images/$userId.jpg');
      await storageRef.putData(await photo.readAsBytes(), SettableMetadata(contentType: photo.mimeType ?? 'image/jpeg'));
      return await storageRef.getDownloadURL();
    } catch (e) {
      print('Error uploading profile image: $e');
      return null;
    }
  }

  static String temporaryImagePath(String directory) => '$directory/compressed_${const Uuid().v4()}.jpg';

  // Compress image to target size (approximately 100KB)
  static Future<File> compressImage(File file) async {
    // Read image file
    final bytes = await file.readAsBytes();
    final image = img.decodeImage(bytes);
    
    if (image == null) {
      return file;
    }

    // Start with quality 85 and adjust if needed
    int quality = 85;
    
    // Check original file size in KB
    final originalSize = bytes.length / 1024;
    
    // Only compress if original is larger than target size
    if (originalSize <= 100) {
      return file;
    }
    
    // Calculate target quality to get close to 100KB
    // This is a simple heuristic - might need tuning for different image types
    quality = (quality * (100 / originalSize)).round();
    quality = quality.clamp(20, 90); // Keep quality between 20-90%

    // Encode and compress the image
    final compressedBytes = img.encodeJpg(image, quality: quality);
    
    // Create a temporary file to store the compressed image
    final tempDir = await getTemporaryDirectory();
    // A new name each time: front and back upload together and must not share a file.
    final tempPath = temporaryImagePath(tempDir.path);
    final compressedFile = File(tempPath);
    
    // Write compressed data to file
    await compressedFile.writeAsBytes(compressedBytes);
    
    return compressedFile;
  }
} 