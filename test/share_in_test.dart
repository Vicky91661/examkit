import 'package:examkit/features/share_in/share_in_listener.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('shared files are sorted by type, or by name when the type is missing', () {
    expect(sharedKind('form.pdf', null), SharedKind.pdf);
    expect(sharedKind('Document', 'application/pdf'), SharedKind.pdf);
    expect(sharedKind('IMG-2026-WA0001.jpg', ''), SharedKind.image);
    expect(sharedKind('photo', 'image/heic'), SharedKind.image);
    expect(sharedKind('notes.docx', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'),
        SharedKind.other);
  });
}
