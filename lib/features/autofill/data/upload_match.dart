import '../../exams/data/exam_spec.dart';
import '../../vault/data/vault_doc.dart';
import 'form_fill.dart';

/// Words portals use on the upload box for each kit file.
const _uploadWords = <DocType, (List<String>, List<String>)>{
  DocType.photo: (
    ['photo', 'photograph', 'फोटो', 'फ़ोटो', 'छायाचित्र'],
    ['signature', 'sign', 'thumb', 'id proof', 'identity', 'certificate', 'हस्ताक्षर', 'अंगूठ'],
  ),
  DocType.signature: (
    ['signature', 'sign', 'हस्ताक्षर'],
    ['thumb', 'अंगूठ', 'declaration', 'photo', 'hindi', 'हिंदी', 'हिन्दी'],
  ),
  DocType.signatureHindi: (
    ['hindi signature', 'signature hindi', 'signature in hindi', 'sign in hindi', 'हिंदी हस्ताक्षर', 'हिन्दी हस्ताक्षर',
        'हिंदी में हस्ताक्षर', 'हिन्दी में हस्ताक्षर'],
    ['thumb', 'अंगूठ', 'declaration', 'photo'],
  ),
  DocType.leftThumb: (['thumb', 'thumb impression', 'अंगूठा', 'अंगूठे'], []),
  DocType.declaration: (['declaration', 'घोषणा'], []),
};

/// The exam's upload slot a portal file box is for, when exactly one fits.
UploadSlot? matchUpload(FormFieldInfo f, List<UploadSlot> uploads) {
  if (!f.isFile || f.value.isNotEmpty) return null;
  final own = normalize('${f.label} ${f.name}');
  final text = own.isNotEmpty ? own : normalize(f.context);
  bool has(String w) => RegExp('(^| )${RegExp.escape(normalize(w))}s?( |\$)').hasMatch(text) ||
      (!RegExp(r'^[a-z ]+$').hasMatch(w) && text.contains(w));
  final fits = [
    for (final u in uploads)
      if (_uploadWords[u.from] case (final yes, final no))
        if (yes.any(has) && !no.any(has)) u,
  ];
  return fits.length == 1 && acceptsJpeg(f.accept) ? fits.single : null;
}

/// Kit files are JPEGs: does the box take one?
bool acceptsJpeg(String accept) {
  final a = accept.toLowerCase();
  if (a.trim().isEmpty) return true;
  return a.split(',').map((s) => s.trim()).any(
        (t) => t == 'image/*' || t == 'image/jpeg' || t == 'image/jpg' || t == '.jpg' || t == '.jpeg' || t == '*/*',
      );
}
