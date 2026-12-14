/// What a file is, from its first bytes rather than its name. Files from
/// Google Drive, WhatsApp or DigiLocker often have no extension (or the
/// wrong one), so the name alone can't be trusted.
library;

import 'dart:typed_data';

enum FileKind { pdf, jpeg, png, webp, heic, gif, bmp, unknown }

extension FileKindX on FileKind {
  bool get isImage => this != FileKind.pdf && this != FileKind.unknown;

  /// The usual extension, with the dot.
  String get ext => switch (this) {
        FileKind.pdf => '.pdf',
        FileKind.jpeg => '.jpg',
        FileKind.png => '.png',
        FileKind.webp => '.webp',
        FileKind.heic => '.heic',
        FileKind.gif => '.gif',
        FileKind.bmp => '.bmp',
        FileKind.unknown => '',
      };
}

bool _at(Uint8List b, int offset, List<int> sig) {
  if (b.length < offset + sig.length) return false;
  for (var i = 0; i < sig.length; i++) {
    if (b[offset + i] != sig[i]) return false;
  }
  return true;
}

FileKind fileKindOf(Uint8List b) {
  // "%PDF-" may follow a few junk bytes (some generators add a BOM or header).
  final head = b.length < 1024 ? b.length : 1024;
  for (var i = 0; i + 5 <= head; i++) {
    if (b[i] == 0x25 && _at(b, i, const [0x25, 0x50, 0x44, 0x46, 0x2D])) return FileKind.pdf;
  }
  if (_at(b, 0, const [0xFF, 0xD8, 0xFF])) return FileKind.jpeg;
  if (_at(b, 0, const [0x89, 0x50, 0x4E, 0x47])) return FileKind.png;
  if (_at(b, 0, const [0x52, 0x49, 0x46, 0x46]) && _at(b, 8, const [0x57, 0x45, 0x42, 0x50])) return FileKind.webp;
  if (_at(b, 4, const [0x66, 0x74, 0x79, 0x70])) {
    // ISO media "ftyp" box: HEIC/HEIF/AVIF photos.
    final brand = String.fromCharCodes(b.sublist(8, b.length < 12 ? b.length : 12));
    if (const ['heic', 'heix', 'hevc', 'heim', 'heis', 'mif1', 'msf1', 'avif'].contains(brand)) return FileKind.heic;
  }
  if (_at(b, 0, const [0x47, 0x49, 0x46, 0x38])) return FileKind.gif;
  if (_at(b, 0, const [0x42, 0x4D])) return FileKind.bmp;
  return FileKind.unknown;
}

/// [name] with the extension that matches its content, e.g. "eaadhaar"
/// holding a PDF becomes "eaadhaar.pdf". Unchanged when the content is
/// unknown or the extension already fits.
String nameForContent(String name, FileKind kind) {
  if (kind == FileKind.unknown) return name;
  final lower = name.toLowerCase();
  final fits = switch (kind) {
    FileKind.pdf => lower.endsWith('.pdf'),
    FileKind.jpeg => lower.endsWith('.jpg') || lower.endsWith('.jpeg'),
    FileKind.heic => lower.endsWith('.heic') || lower.endsWith('.heif') || lower.endsWith('.avif'),
    _ => lower.endsWith(kind.ext),
  };
  if (fits) return name;
  // Replace a wrong file extension; keep dots that are part of the name.
  final base = name.replaceFirst(RegExp(r'\.[A-Za-z0-9]{1,4}$'), '');
  return '${base.isEmpty ? 'file' : base}${kind.ext}';
}
