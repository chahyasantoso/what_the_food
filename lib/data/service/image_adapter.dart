import 'dart:isolate';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;

class ImageAdapter {
  final ImageData _imageData;
  ImageData get imageData => _imageData;

  const ImageAdapter({required ImageData imageData}) : _imageData = imageData;

  factory ImageAdapter.fromCameraImage(CameraImage image) {
    final planes = image.planes
        .map(
          (p) => ImagePlane(
            TransferableTypedData.fromList([ByteData.sublistView(p.bytes)]),
            p.bytesPerRow,
            p.bytesPerPixel,
          ),
        )
        .toList();

    return ImageAdapter(
      imageData: RawImageData(
        image.width,
        image.height,
        image.format.group,
        planes,
      ),
    );
  }

  static Future<ImageAdapter> fromXFile(XFile xfile) async {
    final bytes = await xfile.readAsBytes();
    final ttd = TransferableTypedData.fromList([ByteData.sublistView(bytes)]);
    return ImageAdapter(imageData: EncodedImageData(ttd));
  }

  img.Image toImage() {
    switch (imageData) {
      case RawImageData(
        :final width,
        :final height,
        :final format,
        :final planes,
      ):
        switch (format) {
          case ImageFormatGroup.bgra8888:
            return _convertBgra(planes[0], width, height);

          case ImageFormatGroup.yuv420:
            if (planes.length == 2) {
              return _convertNv21(planes[0], planes[1], width, height);
            } else if (planes.length == 3) {
              return _convertYuv420Planar(
                planes[0],
                planes[1],
                planes[2],
                width,
                height,
              );
            } else {
              throw UnsupportedError(
                'YUV420 with ${planes.length} planes is not supported',
              );
            }

          default:
            throw UnsupportedError('Unsupported RAW format: $format');
        }

      case EncodedImageData(:final data):
        final src = data.materialize().asUint8List();
        final decoded = img.decodeImage(src);
        if (decoded == null) throw StateError('Failed to decode');
        return decoded;
    }
  }

  img.Image _convertBgra(ImagePlane plane, int w, int h) {
    final src = plane.data.materialize().asUint8List();
    final rowStride = plane.bytesPerRow;
    final out = img.Image(width: w, height: h);

    var siRow = 0;
    for (int y = 0; y < h; y++) {
      var si = siRow;
      for (int x = 0; x < w; x++) {
        final b = src[si++], g = src[si++], r = src[si++];
        si++; // skip A
        out.setPixelRgba(x, y, r, g, b, 255);
      }
      siRow += rowStride;
    }
    return out;
  }

  img.Image _convertNv21(ImagePlane yPlane, ImagePlane uvPlane, int w, int h) {
    final y = yPlane.data.materialize().asUint8List();
    final uv = uvPlane.data.materialize().asUint8List();
    final yStride = yPlane.bytesPerRow;
    final uvStride = uvPlane.bytesPerRow;
    final uvPix = uvPlane.bytesPerPixel ?? 2;

    final out = img.Image(width: w, height: h);
    for (int yi = 0; yi < h; yi++) {
      final yRow = yi * yStride;
      final uvRow = (yi >> 1) * uvStride;
      for (int xi = 0; xi < w; xi++) {
        final Y = y[yRow + xi];
        final uvIdx = uvRow + (xi >> 1) * uvPix;
        final V = uv[uvIdx]; // NV21 = VU
        final U = uv[uvIdx + 1];
        _writeYuv(out, xi, yi, Y, U, V);
      }
    }
    return out;
  }

  img.Image _convertYuv420Planar(
    ImagePlane yPlane,
    ImagePlane uPlane,
    ImagePlane vPlane,
    int w,
    int h,
  ) {
    final y = yPlane.data.materialize().asUint8List();
    final u = uPlane.data.materialize().asUint8List();
    final v = vPlane.data.materialize().asUint8List();

    final yStride = yPlane.bytesPerRow;
    final uStride = uPlane.bytesPerRow, vStride = vPlane.bytesPerRow;
    final uPix = uPlane.bytesPerPixel ?? 1, vPix = vPlane.bytesPerPixel ?? 1;

    final out = img.Image(width: w, height: h);
    for (int yi = 0; yi < h; yi++) {
      final yRow = yi * yStride;
      final uRow = (yi >> 1) * uStride;
      final vRow = (yi >> 1) * vStride;
      for (int xi = 0; xi < w; xi++) {
        final Y = y[yRow + xi];
        final U = u[uRow + (xi >> 1) * uPix];
        final V = v[vRow + (xi >> 1) * vPix];
        _writeYuv(out, xi, yi, Y, U, V);
      }
    }
    return out;
  }

  // BT.601 YUV → RGB
  void _writeYuv(img.Image out, int x, int y, int Y, int U, int V) {
    final uf = U - 128, vf = V - 128;
    final r = ((Y + 1.402 * vf).round().clamp(0, 255)).toInt();
    final g = ((Y - 0.344136 * uf - 0.714136 * vf).round().clamp(
      0,
      255,
    )).toInt();
    final b = ((Y + 1.772 * uf).round().clamp(0, 255)).toInt();
    out.setPixelRgba(x, y, r, g, b, 255);
  }
}

sealed class ImageData {
  const ImageData();
}

final class EncodedImageData extends ImageData {
  final TransferableTypedData data;
  const EncodedImageData(this.data);
}

final class RawImageData extends ImageData {
  final int width;
  final int height;
  final ImageFormatGroup format;
  final List<ImagePlane> planes;
  const RawImageData(this.width, this.height, this.format, this.planes);
}

class ImagePlane {
  final TransferableTypedData data;
  final int bytesPerRow;
  final int? bytesPerPixel;
  const ImagePlane(this.data, this.bytesPerRow, this.bytesPerPixel);
}
