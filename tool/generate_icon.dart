import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  const size = 1024;
  final image = img.Image(width: size, height: size);

  // Fill with gradient: purple #8C40FF → pink #E047AD
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final t = (x + y) / (size * 2);
      final r = (0x8C + (0xE0 - 0x8C) * t).round();
      final g = (0x40 + (0x47 - 0x40) * t).round();
      final b = (0xFF + (0xAD - 0xFF) * t).round();
      image.setPixelRgba(x, y, r, g, b, 255);
    }
  }

  // Draw lightning bolt (white)
  final cx = size ~/ 2;
  final boltPoints = [
    // top-right → middle-left → middle-right → bottom-left
    [cx + 60, 180],
    [cx - 60, 520],
    [cx + 20, 520],
    [cx - 60, 844],
    [cx + 60, 504],
    [cx - 20, 504],
  ];

  img.fillPolygon(
    image,
    vertices: boltPoints.map((p) => img.Point(p[0], p[1])).toList(),
    color: img.ColorRgba8(255, 255, 255, 255),
  );

  final file = File('assets/images/icon.png');
  file.writeAsBytesSync(img.encodePng(image));
  print('Icon generated: ${file.path}');
}
