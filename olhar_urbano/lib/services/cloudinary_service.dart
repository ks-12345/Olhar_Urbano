import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;

class CloudinaryService {
  CloudinaryService({
    http.Client? client,
    String cloudName = _defaultCloudName,
    String uploadPreset = _defaultUploadPreset,
  })  : _client = client ?? http.Client(),
        _cloudName = cloudName,
        _uploadPreset = uploadPreset;

  static const int maxBytes = 5 * 1024 * 1024;
  static const String _defaultCloudName =
      String.fromEnvironment('CLOUDINARY_CLOUD_NAME');
  static const String _defaultUploadPreset =
      String.fromEnvironment('CLOUDINARY_UPLOAD_PRESET');

  final http.Client _client;
  final String _cloudName;
  final String _uploadPreset;

  bool get configurado => _cloudName.isNotEmpty && _uploadPreset.isNotEmpty;

  Future<Uint8List> comprimir(Uint8List original) async {
    final bytes = await FlutterImageCompress.compressWithList(
      original,
      minWidth: 1920,
      minHeight: 1080,
      quality: 82,
      format: CompressFormat.jpeg,
    );
    if (bytes.lengthInBytes > maxBytes) {
      throw StateError('A foto comprimida excede o limite de 5 MB.');
    }
    return bytes;
  }

  Future<String> enviar(
    Uint8List foto, {
    void Function(double progresso)? onProgress,
  }) async {
    if (!configurado) {
      throw StateError(
        'Envio de fotos indisponível. Configure o Cloudinary.',
      );
    }
    if (foto.isEmpty || foto.lengthInBytes > maxBytes) {
      throw StateError('A foto deve ter até 5 MB.');
    }

    final multipart = http.MultipartRequest(
      'POST',
      Uri.https('api.cloudinary.com', '/v1_1/$_cloudName/image/upload'),
    )
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          foto,
          filename: 'relato.jpg',
        ),
      );
    final body = multipart.finalize();
    final totalBytes = multipart.contentLength;
    final request = http.StreamedRequest('POST', multipart.url)
      ..headers.addAll(multipart.headers)
      ..contentLength = totalBytes;

    var sentBytes = 0;
    var lastReportedProgress = 0.0;
    final responseFuture = _client.send(request).timeout(
          const Duration(seconds: 60),
          onTimeout: () => throw TimeoutException(
            'O envio da foto excedeu o tempo limite.',
          ),
        );
    await request.sink
        .addStream(
          body.transform(
            StreamTransformer.fromHandlers(
              handleData: (chunk, sink) {
                sentBytes += chunk.length;
                final progress = sentBytes / totalBytes;
                if (progress - lastReportedProgress >= 0.01 || progress >= 1) {
                  lastReportedProgress = progress;
                  onProgress?.call(progress);
                }
                sink.add(chunk);
              },
            ),
          ),
        )
        .timeout(const Duration(seconds: 60));
    await request.sink.close();

    final response = await responseFuture.timeout(const Duration(seconds: 60));
    final responseBody = await response.stream.bytesToString();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('Não foi possível enviar a foto. Tente novamente.');
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(responseBody);
    } on FormatException {
      throw StateError('A resposta de imagem recebida é inválida.');
    }
    if (decoded is! Map<String, dynamic>) {
      throw StateError('A resposta de imagem recebida é inválida.');
    }
    final url = decoded['secure_url'];
    if (url is! String || !urlPertenceAoCloudinary(url, _cloudName)) {
      throw StateError('A URL de imagem recebida não pertence ao Cloudinary.');
    }
    return url;
  }

  static bool urlPertenceAoCloudinary(String url, [String? cloudName]) {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host != 'res.cloudinary.com' ||
        uri.userInfo.isNotEmpty) {
      return false;
    }
    final segments = uri.pathSegments;
    return segments.length >= 4 &&
        (cloudName == null || segments.first == cloudName) &&
        segments[1] == 'image' &&
        segments[2] == 'upload';
  }
}
