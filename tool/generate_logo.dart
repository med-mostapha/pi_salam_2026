/// Draws the Salam mark with PhotoCraft, once per screen density.
///
/// Run `dart run tool/generate_logo.dart` from the project folder.
/// PhotoCraft must be installed: https://getartcraft.com/apps/photocraft
library;

import 'dart:convert';
import 'dart:io';

/// The drawing on page 1 of the design file, in its points. Up is positive.
const _ribbon = [
  (340, 780), (450, 840), (560, 780), (560, 730), (450, 790), //
  (384, 754), (560, 652), (560, 600), (450, 540), (340, 600), //
  (340, 650), (450, 590), (516, 626), (340, 730),
];
const _upperBand = [(340, 780), (450, 840), (450, 790), (340, 730)];
const _lowerBand = [(450, 590), (560, 652), (560, 600), (450, 540)];
const _strokeWidth = 2.6;

const _left = 340;
const _top = 840;
const _width = 220;
const _height = 300;

/// Room for the corners of the outline.
const _margin = 2;

/// Any color works: the app gives the mark a color of the design system.
const _color = '#191919';

void main() {
  for (final density in [1, 2, 3, 4]) {
    final folder = density == 1 ? 'assets/brand' : 'assets/brand/$density.0x';
    Directory(folder).createSync(recursive: true);
    _draw('$folder/logo_mark.png', density);
  }
}

void _draw(String file, int density) {
  Map<String, Object?> shape(List<(int, int)> points, {String? fill}) => {
    'kind': 'path',
    'path': {
      'subpaths': [
        {
          'closed': true,
          'knots': [
            for (final (x, y) in points)
              [(x - _left + _margin) * density, (_top - y + _margin) * density],
          ],
        },
      ],
    },
    'fill': fill,
    'stroke': {
      'width': _strokeWidth * density,
      'color': _color,
      'align': 'center',
      'join': 'miter',
      'miterLimit': 10,
    },
  };

  final result = Process.runSync('photocraft-cli', [
    'run',
    '--no-gpu',
    '--new',
    jsonEncode({
      'width': (_width + 2 * _margin) * density,
      'height': (_height + 2 * _margin) * density,
      'background': 'transparent',
    }),
    for (final path in [
      shape(_ribbon),
      shape(_upperBand, fill: _color),
      shape(_lowerBand, fill: _color),
    ]) ...['--cmd', 'shape.create', '--params', jsonEncode(path)],
    '--metadata',
    'none',
    '--out',
    file,
  ]);
  if (result.exitCode != 0) {
    stderr.write(result.stderr);
    exit(1);
  }
  stdout.writeln('$file: ${File(file).lengthSync()} bytes');
}
