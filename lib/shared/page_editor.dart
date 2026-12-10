import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';

import '../core/imaging/document_scan.dart';
import '../l10n/l10n.dart';
import '../l10n/labels.dart';

/// ML Kit document scanner (Android): live edge detection, auto-capture,
/// crop, filters and clean-up. Null when the student cancels; throws
/// [ScannerUnavailable] when the phone can't run it.
Future<List<Uint8List>?> scanDocuments({int pageLimit = 30}) async {
  if (!Platform.isAndroid) throw const ScannerUnavailable();
  final scanner = DocumentScanner(
    options: DocumentScannerOptions(
      documentFormats: const {DocumentFormat.jpeg},
      pageLimit: pageLimit,
      mode: ScannerMode.full,
      isGalleryImport: true,
    ),
  );
  try {
    final result = await scanner.scanDocument();
    final paths = result.images ?? const <String>[];
    if (paths.isEmpty) return null;
    return [for (final p in paths) await File(p).readAsBytes()];
  } catch (e) {
    if ('$e'.toLowerCase().contains('cancel')) return null;
    throw const ScannerUnavailable();
  } finally {
    await scanner.close();
  }
}

class ScannerUnavailable implements Exception {
  const ScannerUnavailable();
}

/// Opens the editor; returns the new edit, or null if the student backs out.
Future<PageEdit?> editPage(BuildContext context, Uint8List source,
        {PageEdit initial = PageEdit.none, bool autoDetect = false}) =>
    Navigator.of(context).push<PageEdit>(MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => PageEditorScreen(source: source, initial: initial, autoDetect: autoDetect),
    ));

enum _Mode { crop, filter }

const _full = <NPoint>[(0, 0), (1, 0), (1, 1), (0, 1)];

/// Crop to the document's corners (with a magnifier while dragging),
/// rotate, and pick a filter. Works on any photo, on any platform.
class PageEditorScreen extends StatefulWidget {
  const PageEditorScreen({super.key, required this.source, this.initial = PageEdit.none, this.autoDetect = false});

  final Uint8List source;
  final PageEdit initial;

  /// Start from automatically found corners when the page has no crop yet.
  final bool autoDetect;

  @override
  State<PageEditorScreen> createState() => _PageEditorScreenState();
}

class _PageEditorScreenState extends State<PageEditorScreen> {
  late PageEdit _edit = widget.initial;
  late List<NPoint> _corners = widget.initial.corners ?? _full;
  _Mode _mode = _Mode.crop;
  ({Uint8List bytes, int width, int height, List<NPoint>? corners})? _preview;
  Uint8List? _filtered;
  bool _loading = true;
  bool _first = true;

  @override
  void initState() {
    super.initState();
    _loadCrop();
  }

  Future<void> _loadCrop() async {
    setState(() => _loading = true);
    final p = await cropPreview(widget.source, _edit.quarterTurns);
    if (!mounted) return;
    setState(() {
      _preview = p;
      _loading = false;
      if (_first && widget.autoDetect && widget.initial.corners == null && p.corners != null) {
        _corners = p.corners!;
      }
      _first = false;
    });
  }

  PageEdit get _current => _edit.copyWith(corners: _isFull(_corners) ? null : _corners, clearCorners: _isFull(_corners));

  static bool _isFull(List<NPoint> c) {
    for (var i = 0; i < 4; i++) {
      if ((c[i].$1 - _full[i].$1).abs() > 0.005 || (c[i].$2 - _full[i].$2).abs() > 0.005) return false;
    }
    return true;
  }

  Future<void> _loadFilter() async {
    setState(() => _loading = true);
    final out = await applyPageEdit(widget.source, _current, maxSide: 1000, quality: 80);
    if (!mounted) return;
    setState(() {
      _filtered = out.bytes;
      _loading = false;
    });
  }

  void _rotate() {
    final r = _current.rotated();
    setState(() {
      _edit = r;
      _corners = r.corners ?? _full;
      _filtered = null;
    });
    _mode == _Mode.crop ? _loadCrop() : _loadFilter();
  }

  void _setMode(_Mode m) {
    setState(() => _mode = m);
    if (m == _Mode.filter) _loadFilter();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final p = _preview;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(l.editPage),
        actions: [
          IconButton(tooltip: l.rotate, icon: const Icon(Icons.rotate_right), onPressed: _loading ? null : _rotate),
          TextButton(
            onPressed: () => Navigator.pop(context, _current),
            child: Text(l.done, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Stack(fit: StackFit.expand, children: [
              if (_mode == _Mode.crop && p != null)
                _CornerEditor(
                  image: p.bytes,
                  imageSize: Size(p.width.toDouble(), p.height.toDouble()),
                  corners: _corners,
                  onChanged: (c) => setState(() => _corners = c),
                ),
              if (_mode == _Mode.filter && _filtered != null)
                Center(child: Image.memory(_filtered!, fit: BoxFit.contain, gaplessPlayback: true)),
              if (_loading) const Center(child: CircularProgressIndicator()),
            ]),
          ),
        ),
        Material(
          color: theme.colorScheme.surface,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (_mode == _Mode.crop) ...[
                  Text(
                    p != null && p.corners == null && _isFull(_corners) ? l.edgesNotFound : l.dragCornersHint,
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
                    if (p?.corners != null)
                      ActionChip(
                        avatar: const Icon(Icons.auto_fix_high, size: 18),
                        label: Text(l.autoDetectEdges),
                        onPressed: () => setState(() => _corners = p!.corners!),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.crop_free, size: 18),
                      label: Text(l.wholePhoto),
                      onPressed: () => setState(() => _corners = _full),
                    ),
                  ]),
                ] else
                  Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
                    for (final f in PageFilter.values)
                      ChoiceChip(
                        label: Text(l.pageFilterLabel(f)),
                        selected: _edit.filter == f,
                        onSelected: _loading
                            ? null
                            : (_) {
                                setState(() => _edit = _edit.copyWith(filter: f));
                                _loadFilter();
                              },
                      ),
                  ]),
                const SizedBox(height: 12),
                SegmentedButton<_Mode>(
                  segments: [
                    ButtonSegment(value: _Mode.crop, icon: const Icon(Icons.crop), label: Text(l.cropTab)),
                    ButtonSegment(value: _Mode.filter, icon: const Icon(Icons.tune), label: Text(l.filterTab)),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) => _setMode(s.first),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

/// The photo with a draggable quadrilateral over it.
class _CornerEditor extends StatefulWidget {
  const _CornerEditor({required this.image, required this.imageSize, required this.corners, required this.onChanged});

  final Uint8List image;
  final Size imageSize;
  final List<NPoint> corners;
  final ValueChanged<List<NPoint>> onChanged;

  @override
  State<_CornerEditor> createState() => _CornerEditorState();
}

class _CornerEditorState extends State<_CornerEditor> {
  int? _active;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return LayoutBuilder(builder: (context, box) {
      final fitted = applyBoxFit(BoxFit.contain, widget.imageSize, box.biggest).destination;
      final rect = Alignment.center.inscribe(fitted, Offset.zero & box.biggest);
      Offset toScreen(NPoint p) => Offset(rect.left + p.$1 * rect.width, rect.top + p.$2 * rect.height);
      final pts = [for (final c in widget.corners) toScreen(c)];

      void drag(int i, Offset local) {
        final x = ((local.dx - rect.left) / rect.width).clamp(0.0, 1.0);
        final y = ((local.dy - rect.top) / rect.height).clamp(0.0, 1.0);
        widget.onChanged([...widget.corners]..[i] = (x, y));
      }

      return Stack(clipBehavior: Clip.none, children: [
        Positioned.fromRect(rect: rect, child: Image.memory(widget.image, fit: BoxFit.fill, gaplessPlayback: true)),
        Positioned.fill(child: CustomPaint(painter: _QuadPainter(pts, rect, color))),
        for (var i = 0; i < 4; i++)
          Positioned(
            left: pts[i].dx - 24,
            top: pts[i].dy - 24,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (_) => setState(() => _active = i),
              onPanUpdate: (d) => drag(i, pts[i] + d.delta),
              onPanEnd: (_) => setState(() => _active = null),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.35),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (_active != null)
          Positioned(
            left: pts[_active!].dx - 50,
            top: pts[_active!].dy - 150,
            child: RawMagnifier(
              size: const Size(100, 100),
              magnificationScale: 2,
              focalPointOffset: const Offset(0, 100),
              decoration: const MagnifierDecoration(
                shape: CircleBorder(side: BorderSide(color: Colors.white, width: 2)),
              ),
              child: Center(child: Icon(Icons.add, color: color, size: 18)),
            ),
          ),
      ]);
    });
  }
}

class _QuadPainter extends CustomPainter {
  _QuadPainter(this.pts, this.image, this.color);
  final List<Offset> pts;
  final Rect image;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final quad = Path()..addPolygon(pts, true);
    // Dim everything outside the crop.
    canvas.drawPath(
      Path.combine(PathOperation.difference, Path()..addRect(image), quad),
      Paint()..color = Colors.black.withValues(alpha: 0.5),
    );
    canvas.drawPath(
      quad,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_QuadPainter old) => old.pts != pts || old.image != image || old.color != color;
}
