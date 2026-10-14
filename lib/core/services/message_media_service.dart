import 'dart:io';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import '../config/app_config.dart';

/// Resolves stored media paths and authenticates only the configured CRM origin.
class MessageMediaService {
  static Uri resolve(String value) =>
      Uri.parse('${AppConfig.baseUrlWithoutApi}/').resolve(value);

  static Map<String, String> headers(Uri media, String? token) {
    final origin = Uri.parse(AppConfig.baseURL);
    return media.scheme == origin.scheme &&
            media.host == origin.host &&
            media.port == origin.port &&
            token?.isNotEmpty == true
        ? {'Authorization': 'Bearer $token'}
        : const {};
  }

  static Future<String?> download(String value, String? token) async {
    final uri = resolve(value);
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      throw const FormatException('Invalid media address');
    }
    final suggested = uri.pathSegments.isEmpty
        ? 'attachment'
        : uri.pathSegments.last;
    final path = await FilePicker.saveFile(
      fileName: suggested.isEmpty ? 'attachment' : suggested,
    );
    if (path == null) return null;
    await _downloadTo(uri, path, token);
    return path;
  }

  static Future<File> localPlayback(String value, String? token) async {
    final uri = resolve(value);
    final directory = await Directory.systemTemp.createTemp('alma-audio-');
    final file = File('${directory.path}/voice-message');
    try {
      await _downloadTo(uri, file.path, token);
      return file;
    } catch (_) {
      await directory.delete(recursive: true);
      rethrow;
    }
  }

  static Future<void> _downloadTo(Uri uri, String path, String? token) async {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(minutes: 2),
      ),
    );
    try {
      for (var attempt = 0; attempt < 6; attempt++) {
        if (uri.scheme != 'https' && uri.scheme != 'http') {
          throw const FormatException('Invalid media address');
        }
        final response = await dio.getUri<List<int>>(
          uri,
          options: Options(
            responseType: ResponseType.bytes,
            headers: headers(uri, token),
            followRedirects: false,
            validateStatus: (status) =>
                status != null && status >= 200 && status < 400,
          ),
        );
        if (response.statusCode! >= 300) {
          final location = response.headers.value('location');
          if (location == null) {
            throw const FormatException('Missing media redirect');
          }
          uri = uri.resolve(location);
          continue;
        }
        await File(path).writeAsBytes(response.data!, flush: true);
        return;
      }
      throw const FormatException('Too many media redirects');
    } finally {
      dio.close();
    }
  }
}
