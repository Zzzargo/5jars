// Draws the app icons of all platforms from JarLogo. Run it from
// flutter_frontend after changing the logo:
//
//   flutter test tool/generate_icons.dart
//
// It's run as a test because drawing needs the Flutter engine.

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:five_jars_ultra/shared/palette.dart';
import 'package:five_jars_ultra/shared/widgets/jar_logo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _macos = 'macos/Runner/Assets.xcassets/AppIcon.appiconset';
const _ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
const _android = 'android/app/src/main/res';

void main() {
  testWidgets('generate icons', (tester) async {
    await tester.pumpWidget(
      const Center(child: JarLogo(color: Colors.white, size: 64)),
    );
    final logo = tester.widget<CustomPaint>(find.byType(CustomPaint)).painter!;

    await tester.runAsync(() => _generateAll(logo));
  });
}

Future<void> _generateAll(CustomPainter logo) async {
  // The system doesn't round the corners on macOS, web, Windows and Linux.
  // Apple's icon template leaves an empty margin around the tile
  Future<Uint8List> macosIcon(int size) =>
      _png(logo, size, tile: 824 / 1024, corner: 0.225, logoSize: 0.58);
  Future<Uint8List> roundedIcon(int size) =>
      _png(logo, size, corner: 0.22, logoSize: 0.74);
  // The system cuts these to its own shape
  Future<Uint8List> fullIcon(int size) => _png(logo, size, logoSize: 0.68);
  Future<Uint8List> maskableIcon(int size) => _png(logo, size, logoSize: 0.6);

  for (final size in [16, 32, 64, 128, 256, 512, 1024]) {
    _write('$_macos/app_icon_$size.png', await macosIcon(size));
  }

  const iosScales = {
    '20x20': [1, 2, 3],
    '29x29': [1, 2, 3],
    '40x40': [1, 2, 3],
    '60x60': [2, 3],
    '76x76': [1, 2],
    '83.5x83.5': [2],
    '1024x1024': [1],
  };
  for (final MapEntry(key: name, value: scales) in iosScales.entries) {
    for (final scale in scales) {
      final size = (double.parse(name.split('x').first) * scale).round();
      // The App Store refuses icons with an alpha channel
      final icon = await _png(logo, size, logoSize: 0.68, alpha: false);
      _write('$_ios/Icon-App-$name@${scale}x.png', icon);
    }
  }

  const androidDensities = {
    'mdpi': 1.0,
    'hdpi': 1.5,
    'xhdpi': 2.0,
    'xxhdpi': 3.0,
    'xxxhdpi': 4.0,
  };
  for (final MapEntry(key: name, value: density) in androidDensities.entries) {
    final folder = '$_android/mipmap-$name';
    // Before Android 8
    _write(
      '$folder/ic_launcher.png',
      await roundedIcon((48 * density).round()),
    );
    // Only the logo: the background is a color in ic_launcher.xml
    _write(
      '$folder/ic_launcher_foreground.png',
      await _png(logo, (108 * density).round(), tile: 0, logoSize: 0.47),
    );
  }

  _write('web/favicon.png', await roundedIcon(32));
  _write('web/icons/apple-touch-icon.png', await fullIcon(180));
  for (final size in [192, 512]) {
    _write('web/icons/Icon-$size.png', await roundedIcon(size));
    _write('web/icons/Icon-maskable-$size.png', await maskableIcon(size));
  }

  _write('linux/runner/resources/app_icon.png', await roundedIcon(256));

  const icoSizes = [16, 24, 32, 48, 64, 128, 256];
  _write(
    'windows/runner/resources/app_icon.ico',
    _ico({for (final size in icoSizes) size: await roundedIcon(size)}),
  );
}

void _write(String path, List<int> bytes) => File(path)
  ..createSync(recursive: true)
  ..writeAsBytesSync(bytes);

/// Draws the logo on a purple tile. [tile] and [logoSize] are fractions of
/// [size], and [corner] is a fraction of the tile's side
Future<Uint8List> _png(
  CustomPainter logo,
  int size, {
  double tile = 1,
  double corner = 0,
  required double logoSize,
  bool alpha = true,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final center = Offset(size / 2, size / 2);

  final tileSide = size * tile;
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: tileSide, height: tileSide),
      Radius.circular(tileSide * corner),
    ),
    Paint()..color = Palette.lightPrimary,
  );

  final logoSide = size * logoSize;
  canvas.translate(center.dx - logoSide / 2, center.dy - logoSide / 2);
  logo.paint(canvas, Size.square(logoSide));

  final image = await recorder.endRecording().toImage(size, size);
  if (alpha) {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }
  final data = await image.toByteData();
  return _opaquePng(data!.buffer.asUint8List(), size);
}

/// Encodes RGBA pixels as a PNG without an alpha channel, which Flutter can't do
Uint8List _opaquePng(Uint8List rgba, int size) {
  final pixels = BytesBuilder();
  for (var y = 0; y < size; y++) {
    pixels.addByte(0); // This row isn't filtered
    for (var x = 0; x < size; x++) {
      final i = (y * size + x) * 4;
      pixels.add(rgba.sublist(i, i + 3));
    }
  }

  final header = ByteData(13)
    ..setUint32(0, size)
    ..setUint32(4, size)
    ..setUint8(8, 8) // Bits per channel
    ..setUint8(9, 2); // RGB

  final png = BytesBuilder()
    ..add([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])
    ..add(_pngChunk('IHDR', header.buffer.asUint8List()))
    ..add(_pngChunk('IDAT', zlib.encode(pixels.takeBytes())))
    ..add(_pngChunk('IEND', const []));
  return png.takeBytes();
}

Uint8List _pngChunk(String type, List<int> data) {
  final body = [...type.codeUnits, ...data];

  var crc = 0xFFFFFFFF;
  for (final byte in body) {
    crc ^= byte;
    for (var bit = 0; bit < 8; bit++) {
      crc = crc.isOdd ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }

  final chunk = BytesBuilder()
    ..add((ByteData(4)..setUint32(0, data.length)).buffer.asUint8List())
    ..add(body)
    ..add((ByteData(4)..setUint32(0, crc ^ 0xFFFFFFFF)).buffer.asUint8List());
  return chunk.takeBytes();
}

/// Packs PNGs, by their size in pixels, into a Windows icon
Uint8List _ico(Map<int, Uint8List> pngs) {
  const headerLength = 6;
  const entryLength = 16;

  final directory = ByteData(headerLength + entryLength * pngs.length)
    ..setUint16(2, 1, Endian.little) // Type: icon
    ..setUint16(4, pngs.length, Endian.little);
  final images = BytesBuilder();

  var entry = headerLength;
  for (final MapEntry(key: size, value: png) in pngs.entries) {
    directory
      ..setUint8(entry, size % 256) // 0 means 256
      ..setUint8(entry + 1, size % 256)
      ..setUint16(entry + 4, 1, Endian.little) // Color planes
      ..setUint16(entry + 6, 32, Endian.little) // Bits per pixel
      ..setUint32(entry + 8, png.length, Endian.little)
      ..setUint32(
        entry + 12,
        directory.lengthInBytes + images.length,
        Endian.little,
      );
    images.add(png);
    entry += entryLength;
  }

  return Uint8List.fromList([
    ...directory.buffer.asUint8List(),
    ...images.takeBytes(),
  ]);
}
