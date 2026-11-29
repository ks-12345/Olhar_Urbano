import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/services/cloudinary_service.dart';

void main() {
  test('aceita somente URL HTTPS de imagem no Cloudinary configurado', () {
    expect(
      CloudinaryService.urlPertenceAoCloudinary(
        'https://res.cloudinary.com/demo/image/upload/photo.jpg',
        'demo',
      ),
      isTrue,
    );
    expect(
      CloudinaryService.urlPertenceAoCloudinary(
        'https://res.cloudinary.com/other/image/upload/photo.jpg',
        'demo',
      ),
      isFalse,
    );
    expect(
      CloudinaryService.urlPertenceAoCloudinary(
        'https://example.com/demo/image/upload/photo.jpg',
        'demo',
      ),
      isFalse,
    );
    expect(
      CloudinaryService.urlPertenceAoCloudinary(
        'http://res.cloudinary.com/demo/image/upload/photo.jpg',
        'demo',
      ),
      isFalse,
    );
  });
}
