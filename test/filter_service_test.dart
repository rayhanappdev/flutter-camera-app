import 'dart:typed_data';

import 'package:flutter_camera_app/models/photo_filter.dart';
import 'package:flutter_camera_app/services/filter_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

img.Image _sampleImage() {
  final image = img.Image(width: 8, height: 8);
  for (final pixel in image) {
    pixel.setRgb(200, 60, 40);
  }
  return image;
}

void main() {
  const service = FilterService();

  group('FilterService.applyToImage', () {
    test('none filter returns the image unchanged', () {
      final image = _sampleImage();
      final result = service.applyToImage(image, PhotoFilter.none);
      final pixel = result.getPixel(0, 0);
      expect(pixel.r, 200);
      expect(pixel.g, 60);
      expect(pixel.b, 40);
    });

    test('mono makes channels equal', () {
      final result = service.applyToImage(_sampleImage(), PhotoFilter.mono);
      final pixel = result.getPixel(0, 0);
      expect(pixel.r, pixel.g);
      expect(pixel.g, pixel.b);
    });

    test('warm shifts red up and blue down', () {
      final result = service.applyToImage(_sampleImage(), PhotoFilter.warm);
      final pixel = result.getPixel(0, 0);
      expect(pixel.r, greaterThan(200));
      expect(pixel.b, lessThan(40));
    });

    test('cool shifts blue up and red down', () {
      final result = service.applyToImage(_sampleImage(), PhotoFilter.cool);
      final pixel = result.getPixel(0, 0);
      expect(pixel.b, greaterThan(40));
      expect(pixel.r, lessThan(200));
    });

    test('vivid changes the colours', () {
      final result = service.applyToImage(_sampleImage(), PhotoFilter.vivid);
      final pixel = result.getPixel(0, 0);
      expect(pixel.r == 200 && pixel.g == 60 && pixel.b == 40, isFalse);
    });

    test('vintage and fade run without error', () {
      for (final filter in [PhotoFilter.vintage, PhotoFilter.fade]) {
        final result = service.applyToImage(_sampleImage(), filter);
        expect(result.width, 8);
        expect(result.height, 8);
      }
    });
  });

  group('FilterService bytes', () {
    test('applyToBytes re-encodes a filtered JPEG', () {
      final jpeg = img.encodeJpg(_sampleImage());
      final filtered = service.applyToBytes(jpeg, PhotoFilter.mono);
      expect(filtered, isNotNull);
      final decoded = img.decodeJpg(filtered!);
      expect(decoded, isNotNull);
      expect(decoded!.width, 8);
    });

    test('applyToBytes returns original bytes for none filter', () {
      final jpeg = img.encodeJpg(_sampleImage());
      expect(service.applyToBytes(jpeg, PhotoFilter.none), jpeg);
    });

    test('applyToBytes returns null for undecodable bytes', () {
      final garbage = Uint8List.fromList([1, 2, 3, 4, 5]);
      expect(service.applyToBytes(garbage, PhotoFilter.vivid), isNull);
    });

    test('dimensionsOf reads size, null on garbage', () {
      final jpeg = img.encodeJpg(img.Image(width: 12, height: 5));
      final dims = service.dimensionsOf(jpeg);
      expect(dims?.width, 12);
      expect(dims?.height, 5);
      expect(service.dimensionsOf(Uint8List.fromList([9, 9])), isNull);
    });
  });
}
