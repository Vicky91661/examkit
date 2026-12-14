import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/imaging/face_check.dart';
import '../../../core/imaging/photo_edit.dart';
import '../../../core/imaging/photo_maker.dart';
import '../../../core/pdf/photo_sheet.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';
import '../../profile/data/profile_repository.dart';
import '../../vault/data/vault_doc.dart';
import '../../vault/data/vault_repository.dart';
import 'photo_sheet_screen.dart' show PhotoPrintArgs;

/// Makes one passport, stamp or 2×2 photo: crop by dragging, adjust tones,
/// swap the background for a plain colour, add a border, a name/date strip
/// or the signature underneath. The result is saved; the print tool then
/// lays out copies on A4.
class PhotoMakerScreen extends ConsumerStatefulWidget {
  const PhotoMakerScreen({super.key});

  @override
  ConsumerState<PhotoMakerScreen> createState() => _PhotoMakerScreenState();
}

const _backgrounds = <int?>[null, 0xFFFFFF, 0xF4F4F0, 0xD6E8F7, 0xE4E6EA];

class _PhotoMakerScreenState extends ConsumerState<PhotoMakerScreen> {
  LoadedPhoto? _photo;
  FaceBox? _face;
  ({Uint8List full, Uint8List small})? _mask;

  PhotoSize _size = PhotoSize.passport;
  CropRect _crop = const CropRect(0, 0, 1, 1);
  int _turns = 0;
  bool _flip = false;
  double _straighten = 0;
  PhotoAdjust _adjust = PhotoAdjust.none;
  int? _background;
  PhotoBorder _border = PhotoBorder.none;
  bool _strip = false;
  final _name = TextEditingController();
  final _date = TextEditingController();
  bool _withSignature = false;
  Uint8List? _pickedSignature;

  Uint8List? _preview;
  int _pw = 1, _ph = 1;
  int _renderId = 0;
  Timer? _debounce;
  bool _loading = false;
  bool _finding = false;
  bool _making = false;

  CropRect? _gestureStart;
  Offset _focalStart = Offset.zero;

  @override
  void initState() {
    super.initState();
    _date.text = DateFormat('dd/MM/yyyy', 'en_US').format(DateTime.now());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _name.dispose();
    _date.dispose();
    super.dispose();
  }

  PhotoEdit get _edit => PhotoEdit(
        size: _size,
        crop: _crop,
        quarterTurns: _turns,
        flip: _flip,
        straighten: _straighten,
        adjust: _adjust,
        background: _background,
        border: _border,
        name: _strip ? _name.text.trim() : null,
        date: _strip ? _date.text.trim() : null,
      );

  /// Width / height of the photo part (without the name strip).
  double get _aspect {
    final (w, h) = photoPixels(_size);
    return w / (h - (_edit.hasStrip ? (h * 0.16).round() : 0));
  }

  Future<void> _load(Uint8List bytes) async {
    setState(() => _loading = true);
    try {
      final photo = await loadPhoto(bytes);
      FaceBox? face;
      try {
        face = (await checkPhoto(photo.jpg)).face;
      } catch (_) {
        // No face detection here: a centred crop instead.
      }
      if (!mounted) return;
      setState(() {
        _photo = photo;
        _face = face;
        _mask = null;
        _background = null;
        _turns = 0;
        _flip = false;
        _straighten = 0;
        _adjust = PhotoAdjust.none;
        _pw = photo.smallWidth;
        _ph = photo.smallHeight;
      });
      _resetCrop();
      await _render();
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.error(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pick() async {
    try {
      final p = await pickImage(context);
      if (p != null) await _load(p.bytes);
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.error(e));
    }
  }

  /// Face-centred when the picture is upright as taken (mirrored if
  /// flipped), else centred.
  void _resetCrop() {
    FaceBox? face = _turns % 4 == 0 && _straighten == 0 ? _face : null;
    if (face != null && _flip) {
      face = (left: 1 - face.left - face.width, top: face.top, width: face.width, height: face.height);
    }
    setState(() => _crop = initialCrop(_pw, _ph, _aspect, face: face));
  }

  /// Keeps the crop's centre and width, fixes its shape to the photo size.
  void _reshapeCrop() {
    final cx = _crop.x + _crop.w / 2, cy = _crop.y + _crop.h / 2;
    var w = _crop.w, h = w * (_pw / _ph) / _aspect;
    if (h > 1) { h = 1; w = _aspect * (_ph / _pw); }
    setState(() => _crop = CropRect(cx - w / 2, cy - h / 2, w, h).clamped());
  }

  void _scheduleRender() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 90), _render);
  }

  Future<void> _render() async {
    final photo = _photo;
    if (photo == null) return;
    final id = ++_renderId;
    final out = await renderPreview(photo, _background == null ? null : _mask?.small, _edit);
    if (!mounted || id != _renderId) return;
    final sizeChanged = out.width != _pw || out.height != _ph;
    setState(() {
      _preview = out.jpg;
      _pw = out.width;
      _ph = out.height;
    });
    if (sizeChanged) _resetCrop();
  }

  Future<void> _setBackground(int? rgb) async {
    final photo = _photo;
    if (photo == null) return;
    if (rgb != null && _mask == null) {
      setState(() => _finding = true);
      var unavailable = false;
      try {
        _mask = await personMask(photo, face: _face);
      } on SegmenterUnavailable {
        unavailable = true;
        _mask = null;
      } catch (_) {
        _mask = null;
      }
      if (!mounted) return;
      setState(() => _finding = false);
      if (_mask == null) {
        return showSnack(context, unavailable ? context.l10n.bgNeedsDownload : context.l10n.bgNoPerson);
      }
    }
    setState(() => _background = rgb);
    _scheduleRender();
  }

  Future<Uint8List?> _signature() async {
    if (!_withSignature) return null;
    return _pickedSignature ?? await ref.read(vaultBytesProvider(DocType.signature).future);
  }

  Future<void> _make() async {
    final photo = _photo;
    if (photo == null) return;
    final l = context.l10n;
    setState(() => _making = true);
    try {
      final sig = await _signature();
      if (_withSignature && sig == null) {
        if (mounted) showSnack(context, l.makerSigNone);
        return;
      }
      final bytes = await renderFinal(photo, _background == null ? null : _mask?.full, _edit, signature: sig);
      final f = await AppFiles.saveExport('photos',
          'Photo_${_size.name}_${_size.widthMm.round()}x${_size.heightMm.round()}mm_${DateTime.now().millisecondsSinceEpoch}.jpg',
          bytes);
      if (mounted) await _showResult(f, bytes, plain: !_withSignature && !_strip && _border == PhotoBorder.none);
    } catch (e) {
      if (mounted) showSnack(context, l.error(e));
    } finally {
      if (mounted) setState(() => _making = false);
    }
  }

  Future<void> _showResult(File f, Uint8List bytes, {required bool plain}) async {
    final l = context.l10n;
    await showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            OutputCard(file: f, title: l.photoReady, preview: bytes),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                context.push('/tools/photo-sheet', extra: PhotoPrintArgs(bytes, size: _size));
              },
              icon: const Icon(Icons.print_outlined),
              label: Text(l.makerPrint),
            ),
            // The Vault photo feeds exam kits, so only a plain photo goes there.
            if (plain) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(vaultProvider.notifier).add(DocType.photo, bytes, '.jpg');
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (mounted) showSnack(context, l.docSaved(l.docLabel(DocType.photo)));
                },
                icon: const Icon(Icons.inventory_2_outlined),
                label: Text(l.makerUseVault),
              ),
            ],
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final photo = _photo;
    final vaultPhoto = ref.watch(vaultBytesProvider(DocType.photo)).value;
    if (_name.text.isEmpty) _name.text = ref.watch(profileProvider).value?['fullName'] ?? '';
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          // Square while the navy crop window continues below it.
          shape: photo == null ? null : const RoundedRectangleBorder(),
          title: TitleWithSubtitle(l.toolPhotoMaker, l.toolPhotoMakerSub),
          actions: [
            if (photo != null)
              HeaderIconButton(
                icon: const Icon(Icons.photo_library_outlined),
                tooltip: l.changePhoto,
                onPressed: _loading ? () {} : _pick,
              ),
            const SizedBox(width: 8),
          ],
          bottom: photo == null
              ? null
              : TabBar(
                  indicatorWeight: 3,
                  // Scrolls rather than cut "Background" and longer translations.
                  isScrollable: true,
                  tabAlignment: TabAlignment.center,
                  tabs: [
                  Tab(text: l.makerTabCrop),
                  Tab(text: l.makerTabAdjust),
                  Tab(text: l.makerTabBackground),
                  Tab(text: l.makerTabExtras),
                ]),
        ),
        body: photo == null
            ? _empty(l, vaultPhoto)
            : SeamlessTop(
                child: Column(children: [
                  _frame(),
                  if (_finding) const LinearProgressIndicator(),
                  Expanded(
                    child: TabBarView(children: [_cropTab(l), _adjustTab(l), _backgroundTab(l), _extrasTab(l)]),
                  ),
                ]),
              ),
        bottomNavigationBar: photo == null
            ? null
            : BottomBar(
                child: BusyButton(
                  label: l.createPhoto,
                  busy: _making,
                  icon: Icons.check_circle_outline,
                  onPressed: _finding ? null : _make,
                ),
              ),
      ),
    );
  }

  Widget _empty(AppLocalizations l, Uint8List? vaultPhoto) => ListView(padding: const EdgeInsets.all(24), children: [
        const SizedBox(height: 24),
        EmptyHint(icon: Icons.portrait_outlined, text: l.toolPhotoMakerSub),
        const SizedBox(height: 16),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else
          GroupCard(children: [
            if (vaultPhoto != null)
              RowTile(
                leading: const TintTile(Icons.inventory_2_outlined, tint: Tint.green),
                title: l.vaultPhoto,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _load(vaultPhoto),
              ),
            RowTile(
              leading: const TintTile(Icons.photo_library_outlined, tint: Tint.blue),
              title: l.pickPhoto,
              trailing: const Icon(Icons.chevron_right),
              onTap: _pick,
            ),
          ]),
      ]);

  /// The crop window: the photo is dragged and pinched under a fixed frame.
  Widget _frame() {
    final theme = Theme.of(context);
    final preview = _preview;
    return Container(
      decoration: BoxDecoration(
        color: theme.appBarTheme.backgroundColor ?? AppColors.navy,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppRadius.xl)),
      ),
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 20),
      height: MediaQuery.sizeOf(context).height * 0.38,
      child: LayoutBuilder(builder: (context, box) {
        final fh = box.maxHeight, fw = fh * _aspect;
        final c = _crop;
        final iw = fw / c.w, ih = fh / c.h;
        return Center(
          child: SizedBox(
            width: fw,
            height: fh,
            child: GestureDetector(
              onScaleStart: (d) {
                _gestureStart = _crop;
                _focalStart = d.focalPoint;
              },
              onScaleUpdate: (d) {
                final s = _gestureStart;
                if (s == null) return;
                final ratio = _pw / _ph;
                var w = (s.w / d.scale).clamp(0.08, 1.0);
                var h = w * ratio / _aspect;
                if (h > 1) { h = 1; w = _aspect / ratio; }
                final move = d.focalPoint - _focalStart;
                final cx = s.x + s.w / 2 - move.dx * w / fw;
                final cy = s.y + s.h / 2 - move.dy * h / fh;
                setState(() => _crop = CropRect(cx - w / 2, cy - h / 2, w, h).clamped());
              },
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _border == PhotoBorder.none
                        ? Colors.white54
                        : (_border == PhotoBorder.black ? Colors.black : Colors.grey),
                    width: _border == PhotoBorder.none ? 1 : 3,
                  ),
                ),
                child: ClipRect(
                  child: Stack(children: [
                    if (preview != null)
                      Positioned(
                        left: -c.x * iw,
                        top: -c.y * ih,
                        width: iw,
                        height: ih,
                        child: Image.memory(preview, fit: BoxFit.fill, gaplessPlayback: true),
                      ),
                    // Rule-of-thirds guide.
                    IgnorePointer(child: CustomPaint(size: Size(fw, fh), painter: _GuidePainter())),
                  ]),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _cropTab(AppLocalizations l) {
    final theme = Theme.of(context);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.makerCropHint, style: theme.textTheme.bodySmall),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final (size, label) in [
          (PhotoSize.passport, l.sizePassport),
          (PhotoSize.stampSmall, l.sizeStampSmall),
          (PhotoSize.stamp, l.sizeStamp),
          (PhotoSize.square2in, l.sizeSquare),
        ])
          ChoiceChip(
            label: Text(label),
            selected: _size == size,
            onSelected: (_) {
              setState(() => _size = size);
              _reshapeCrop();
            },
          ),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        OutlinedButton.icon(
          onPressed: () {
            setState(() => _turns = (_turns + 1) % 4);
            _scheduleRender();
          },
          icon: const Icon(Icons.rotate_90_degrees_cw_outlined),
          label: Text(l.makerRotate),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () {
            setState(() {
              _flip = !_flip;
              _crop = CropRect(1 - _crop.x - _crop.w, _crop.y, _crop.w, _crop.h);
            });
            _scheduleRender();
          },
          icon: const Icon(Icons.flip_outlined),
          label: Text(l.makerFlip),
        ),
        const Spacer(),
        TextButton(
          onPressed: () {
            setState(() { _turns = 0; _flip = false; _straighten = 0; });
            _scheduleRender();
            _resetCrop();
          },
          child: Text(l.makerReset),
        ),
      ]),
      const SizedBox(height: 8),
      _slider(l.makerStraighten, _straighten / 10, (v) {
        setState(() => _straighten = v * 10);
        _scheduleRender();
      }, valueLabel: '${_straighten.toStringAsFixed(1)}°'),
    ]);
  }

  Widget _adjustTab(AppLocalizations l) {
    final a = _adjust;
    void set(PhotoAdjust next) {
      setState(() => _adjust = next);
      _scheduleRender();
    }

    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), children: [
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: a.isNeutral ? null : () => set(PhotoAdjust.none),
          child: Text(l.makerReset),
        ),
      ),
      _slider(l.adjExposure, a.exposure, (v) => set(a.copyWith(exposure: v))),
      _slider(l.adjBrilliance, a.brilliance, (v) => set(a.copyWith(brilliance: v))),
      _slider(l.adjBrightness, a.brightness, (v) => set(a.copyWith(brightness: v))),
      _slider(l.adjContrast, a.contrast, (v) => set(a.copyWith(contrast: v))),
      _slider(l.adjHighlights, a.highlights, (v) => set(a.copyWith(highlights: v))),
      _slider(l.adjShadows, a.shadows, (v) => set(a.copyWith(shadows: v))),
      _slider(l.adjSaturation, a.saturation, (v) => set(a.copyWith(saturation: v))),
      _slider(l.adjWarmth, a.warmth, (v) => set(a.copyWith(warmth: v))),
    ]);
  }

  Widget _backgroundTab(AppLocalizations l) {
    final theme = Theme.of(context);
    final names = [l.bgOriginal, l.bgWhite, l.bgOffWhite, l.bgLightBlue, l.bgLightGrey];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (var i = 0; i < _backgrounds.length; i++)
          ChoiceChip(
            avatar: _backgrounds[i] == null
                ? const Icon(Icons.image_outlined, size: 18)
                : Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: Color(0xFF000000 | _backgrounds[i]!),
                      shape: BoxShape.circle,
                      border: Border.all(color: theme.colorScheme.outline),
                    ),
                  ),
            label: Text(names[i]),
            selected: _background == _backgrounds[i],
            onSelected: _finding ? null : (_) => _setBackground(_backgrounds[i]),
          ),
      ]),
      const SizedBox(height: 12),
      if (_finding)
        Text(l.bgFinding, style: theme.textTheme.bodyMedium)
      else
        Text(l.bgHint, style: theme.textTheme.bodySmall),
    ]);
  }

  Widget _extrasTab(AppLocalizations l) {
    final theme = Theme.of(context);
    final vaultSig = ref.watch(vaultBytesProvider(DocType.signature)).value;
    final sig = _pickedSignature ?? vaultSig;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.borderLabel, style: theme.textTheme.titleSmall),
      const SizedBox(height: 8),
      SegmentedButton<PhotoBorder>(
        segments: [
          ButtonSegment(value: PhotoBorder.none, label: Text(l.borderNone)),
          ButtonSegment(value: PhotoBorder.black, label: Text(l.borderBlack)),
          ButtonSegment(value: PhotoBorder.grey, label: Text(l.borderGrey)),
        ],
        selected: {_border},
        onSelectionChanged: (v) => setState(() => _border = v.first),
      ),
      const SizedBox(height: 8),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l.addNameDate),
        value: _strip,
        onChanged: (v) {
          setState(() => _strip = v);
          _reshapeCrop();
        },
      ),
      if (_strip) ...[
        TextField(controller: _name, decoration: InputDecoration(labelText: l.makerNameLabel)),
        const SizedBox(height: 8),
        TextField(controller: _date, decoration: InputDecoration(labelText: l.makerDateLabel)),
        const SizedBox(height: 8),
      ],
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l.makerSignature),
        value: _withSignature,
        onChanged: (v) => setState(() => _withSignature = v),
      ),
      if (_withSignature) ...[
        Row(children: [
          Container(
            width: 120,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: theme.colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(8),
            ),
            clipBehavior: Clip.antiAlias,
            child: sig == null ? const Icon(Icons.draw_outlined) : Image.memory(sig, fit: BoxFit.contain),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Wrap(spacing: 8, runSpacing: 4, children: [
              if (vaultSig != null)
                ChoiceChip(
                  label: Text(l.makerSigVault),
                  selected: _pickedSignature == null,
                  onSelected: (_) => setState(() => _pickedSignature = null),
                ),
              ActionChip(
                avatar: const Icon(Icons.photo_library_outlined, size: 18),
                label: Text(l.makerSigPick),
                onPressed: () async {
                  final p = await pickImage(context);
                  if (p != null) setState(() => _pickedSignature = p.bytes);
                },
              ),
            ]),
          ),
        ]),
        if (sig == null) ...[
          const SizedBox(height: 8),
          Text(l.makerSigNone, style: theme.textTheme.bodySmall),
        ],
      ],
    ]);
  }

  Widget _slider(String label, double value, ValueChanged<double> onChanged, {String? valueLabel}) {
    final theme = Theme.of(context);
    return Row(children: [
      SizedBox(width: 104, child: Text(label, style: theme.textTheme.bodyMedium)),
      Expanded(
        child: Slider(
          value: value.clamp(-1.0, 1.0),
          min: -1,
          max: 1,
          onChanged: onChanged,
        ),
      ),
      SizedBox(
        width: 44,
        child: Text(valueLabel ?? '${(value * 100).round()}',
            textAlign: TextAlign.end, style: theme.textTheme.bodySmall),
      ),
    ]);
  }
}

class _GuidePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1;
    for (final f in [1 / 3, 2 / 3]) {
      canvas.drawLine(Offset(size.width * f, 0), Offset(size.width * f, size.height), p);
      canvas.drawLine(Offset(0, size.height * f), Offset(size.width, size.height * f), p);
    }
  }

  @override
  bool shouldRepaint(_GuidePainter old) => false;
}
