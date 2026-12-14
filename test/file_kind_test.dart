import 'dart:typed_data';

import 'package:examkit/core/storage/file_kind.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

Uint8List b(List<int> x) => Uint8List.fromList(x);

void main() {
  test('content decides, not the name', () {
    expect(fileKindOf(b('%PDF-1.7\n...'.codeUnits)), FileKind.pdf);
    expect(fileKindOf(b([0xEF, 0xBB, 0xBF, ...'%PDF-1.4'.codeUnits])), FileKind.pdf, reason: 'junk before the header');
    final photo = img.Image(width: 4, height: 4);
    expect(fileKindOf(img.encodeJpg(photo)), FileKind.jpeg);
    expect(fileKindOf(img.encodePng(photo)), FileKind.png);
    expect(fileKindOf(b([0, 0, 0, 24, ...'ftypheic'.codeUnits, 0, 0])), FileKind.heic);
    expect(fileKindOf(b('<html>Sign in</html>'.codeUnits)), FileKind.unknown);
    expect(fileKindOf(b([])), FileKind.unknown);
  });

  test('names follow the content', () {
    expect(nameForContent('eaadhaar', FileKind.pdf), 'eaadhaar.pdf');
    expect(nameForContent('Aadhaar.PDF', FileKind.pdf), 'Aadhaar.PDF');
    expect(nameForContent('scan.jpg', FileKind.pdf), 'scan.pdf');
    expect(nameForContent('photo.jpeg', FileKind.jpeg), 'photo.jpeg');
    expect(nameForContent('Notice No. 12', FileKind.pdf), 'Notice No. 12.pdf', reason: 'a dot in the name is kept');
    expect(nameForContent('x.bin', FileKind.unknown), 'x.bin');
  });
}
