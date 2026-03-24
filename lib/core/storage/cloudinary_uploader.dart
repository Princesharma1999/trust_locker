import 'dart:typed_data';

import 'package:dio/dio.dart';

class CloudinaryUploader {
  final Dio _dio;

  CloudinaryUploader({Dio? dio}) : _dio = dio ?? Dio();

  // Cloudinary public config (safe in client). Use an unsigned upload preset.
  static const String cloudName = 'djf0jvxz7';
  static const String uploadPreset = 'trustlocker_unsigned';

  Future<String> uploadBytes({
    required Uint8List bytes,
    required String fileName,
  }) async {
    // ignore: avoid_print
    print('Cloudinary: ------- REQUEST -------');
    // ignore: avoid_print
    print('Cloudinary: start upload '
        'name=$fileName bytes=${bytes.length} '
        'cloud=$cloudName preset=$uploadPreset');

    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: fileName),
      'upload_preset': uploadPreset,
    });

    // Log request body (fields only; file logged by name/size above)
    // ignore: avoid_print
    print('Cloudinary: request fields='
        '{upload_preset: $uploadPreset, file: <bytes length=${bytes.length}>}');

    final url = 'https://api.cloudinary.com/v1_1/$cloudName/auto/upload';
    // ignore: avoid_print
    print('Cloudinary: POST $url');
    Response res;
    try {
      // ignore: avoid_print
      print('Cloudinary: sending request with headers=${_dio.options.headers}');
      res = await _dio.post(url, data: formData);
    } on DioException catch (e) {
      // ignore: avoid_print
      print('Cloudinary: ------- RESPONSE (ERROR) -------');
      // ignore: avoid_print
      print('Cloudinary: DioException type=${e.type} message=${e.message}');
      // ignore: avoid_print
      print('Cloudinary: status=${e.response?.statusCode}');
      // ignore: avoid_print
      print('Cloudinary: response body=${e.response?.data}');
      rethrow;
    }

    // ignore: avoid_print
    print('Cloudinary: ------- RESPONSE (OK) -------');
    // ignore: avoid_print
    print('Cloudinary: status=${res.statusCode}');
    // ignore: avoid_print
    print('Cloudinary: response body=${res.data}');

    if (res.statusCode == 200 && res.data is Map) {
      final data = res.data as Map;
      final secureUrl = data['secure_url'] as String?;
      // ignore: avoid_print
      print('Cloudinary: secure_url=$secureUrl');
      if (secureUrl != null && secureUrl.isNotEmpty) return secureUrl;
    }
    throw Exception('Cloudinary upload failed');
  }
}

