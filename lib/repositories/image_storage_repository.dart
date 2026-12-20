import 'dart:io';

abstract class ImageStorageRepository {
  Future<String> uploadProfileImage(File imageFile);
}
