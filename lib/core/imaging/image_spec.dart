/// How an uploaded image should be cleaned before resizing.
enum ImageProcess {
  /// Colour photograph: crop with a slight bias to the top (where the face is).
  photo,

  /// Signature, thumb impression or handwritten text: greyscale, whiten the
  /// paper and darken the ink.
  ink,

  /// No clean-up, centre crop only (generic resize tool).
  none,
}

/// The target for one generated image file.
///
/// A spec always resolves to concrete output pixels ([targetWidth] x
/// [targetHeight]) either from exact pixels or from centimetres at a DPI.
class ImageSpec {
  const ImageSpec({
    required this.minKb,
    required this.maxKb,
    this.widthPx,
    this.heightPx,
    this.widthCm,
    this.heightCm,
    this.dpi = 200,
    this.process = ImageProcess.none,
    this.dateStrip = false,
    this.cropToAspect = true,
  }) : assert(
          (widthPx != null && heightPx != null) ||
              (widthCm != null && heightCm != null),
          'Give either pixels or centimetres',
        );

  final double minKb;
  final double maxKb;
  final int? widthPx;
  final int? heightPx;
  final double? widthCm;
  final double? heightCm;
  final int dpi;
  final ImageProcess process;

  /// Print the candidate's name and the photo date under the photo
  /// (required by UPSC and some others).
  final bool dateStrip;

  /// Centre-crop the source to the target aspect ratio before resizing.
  /// When false the image is stretched/fitted (used when the source already
  /// has the right ratio).
  final bool cropToAspect;

  int get targetWidth => widthPx ?? (widthCm! / 2.54 * dpi).round();
  int get targetHeight => heightPx ?? (heightCm! / 2.54 * dpi).round();

  factory ImageSpec.fromJson(Map<String, dynamic> j) {
    final px = j['px'] as Map<String, dynamic>?;
    final cm = j['cm'] as Map<String, dynamic>?;
    final kb = j['kb'] as Map<String, dynamic>;
    return ImageSpec(
      minKb: (kb['min'] as num).toDouble(),
      maxKb: (kb['max'] as num).toDouble(),
      widthPx: (px?['w'] as num?)?.toInt(),
      heightPx: (px?['h'] as num?)?.toInt(),
      widthCm: (cm?['w'] as num?)?.toDouble(),
      heightCm: (cm?['h'] as num?)?.toDouble(),
      dpi: (j['dpi'] as num?)?.toInt() ?? 200,
      process: ImageProcess.values.byName(j['process'] as String? ?? 'none'),
      dateStrip: j['dateStrip'] as bool? ?? false,
    );
  }

  String get describe {
    final size = widthPx != null
        ? '$targetWidth×$targetHeight px'
        : '$widthCm×$heightCm cm ($targetWidth×$targetHeight px)';
    return '$size · ${_kb(minKb)}–${_kb(maxKb)} KB · JPG';
  }

  static String _kb(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
}
