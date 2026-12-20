import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/constants/app_constants.dart';
import 'image_storage_repository.dart';

class CloudinaryStorageRepository implements ImageStorageRepository {
  CloudinaryStorageRepository({
    String? cloudName,
    String? uploadPreset,
    http.Client? client,
  }) : _cloudName = cloudName ?? AppConstants.cloudinaryCloudName,
       _uploadPreset = uploadPreset ?? AppConstants.cloudinaryUploadPreset,
       _client = client ?? http.Client();

  final String _cloudName;
  final String _uploadPreset;
  final http.Client _client;

  @override
  Future<String> uploadProfileImage(File imageFile) async {
    if (_cloudName.isEmpty || _cloudName == 'YOUR_CLOUD_NAME') {
      throw StateError('Configurez votre cloud_name Cloudinary.');
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
    );
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

    final streamed = await _client
        .send(request)
        .timeout(const Duration(seconds: 25));
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Échec de l\'envoi de la photo sur Cloudinary.');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final secureUrl = body['secure_url'] as String?;
    if (secureUrl == null || secureUrl.isEmpty) {
      throw Exception('URL Cloudinary manquante dans la réponse.');
    }
    return secureUrl;
  }
}
