import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/widgets.dart';
import '../../exams/data/exam_repository.dart';
import '../../exams/data/exam_spec.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/data/profile_schema.dart';
import '../../tracker/presentation/applications_screen.dart';
import '../../vault/data/vault_doc.dart';
import '../../vault/data/vault_repository.dart';
import '../data/fill_script.dart';
import '../data/form_fill.dart';
import '../data/kit_files.dart';
import '../data/portals.dart';
import '../data/saved_answers.dart';
import '../data/upload_match.dart';
import '../../../app/theme.dart';

/// What to open: a portal's start page, optionally for one exam (its kit
/// files and field formats are then used).
class FillTarget {
  const FillTarget({required this.url, required this.title, this.examId});
  final String url;
  final String title;
  final String? examId;
}

/// In-app browser for official exam portals with "Fill this page".
class PortalBrowserScreen extends ConsumerStatefulWidget {
  const PortalBrowserScreen({super.key, required this.target});
  final FillTarget target;

  @override
  ConsumerState<PortalBrowserScreen> createState() => _PortalBrowserScreenState();
}

class _PortalBrowserScreenState extends ConsumerState<PortalBrowserScreen> {
  late final WebViewController _web;
  Uri? _url;
  int _progress = 0;
  bool _filling = false;
  bool _canUndo = false;
  ExamSpec? _exam;

  /// Fill each page and form step as it appears (pref `autoFill`).
  bool _auto = true;
  bool _autoBusy = false;

  /// Fields on this page that were auto-filled or changed by the student:
  /// automatic filling leaves them alone from then on.
  final _touched = <String>{};

  /// What the student typed that can be remembered, by field.
  final _pending = <String, Learned>{};

  @override
  void initState() {
    super.initState();
    _web = WebViewController(onPermissionRequest: _onPermission)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(watchChannel, onMessageReceived: _onWatch)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (p) => mounted ? setState(() => _progress = p) : null,
        onUrlChange: (c) {
          // The "Webpage not available" page of a link handed to another app.
          if (c.url != null && c.url == _handedOff) {
            _handedOff = null;
            _web.goBack();
            return;
          }
          if (mounted) setState(() => _url = Uri.tryParse(c.url ?? ''));
        },
        onPageStarted: (u) => mounted
            ? setState(() {
                _url = Uri.tryParse(u);
                _canUndo = false;
                _touched.clear();
              })
            : null,
        onPageFinished: (_) => _onPageReady(),
        // No onNavigationRequest on purpose: with one, the Android plugin
        // cancels every main-frame navigation, server redirects included,
        // and starts it again with loadUrl, a fresh GET without the Referer
        // and the original request. IBPS/SBI reject that redirect after Save
        // & Next with "Unauthorized Access (E800)". Links the WebView can't
        // open (tel:, mailto:, upi:, intent:) fail instead and are handed to
        // the phone's apps here.
        onWebResourceError: _onWebError,
      ))
      ..loadRequest(Uri.parse(widget.target.url));
    final platform = _web.platform;
    if (platform is AndroidWebViewController) {
      platform.setOnShowFileSelector(_pickFiles);
      platform.setMediaPlaybackRequiresUserGesture(false);
    }
    final examId = widget.target.examId;
    if (examId != null) {
      ref.read(examByIdProvider(examId).future).then((e) => mounted ? setState(() => _exam = e) : null);
    }
    SharedPreferences.getInstance().then((p) => mounted ? setState(() => _auto = p.getBool('autoFill') ?? true) : null);
    WidgetsBinding.instance.addPostFrameCallback((_) => _introOnce());
  }

  /// A main-frame link to another app (tel:, mailto:, upi:, intent:) opens
  /// that app. The WebView's "Webpage not available" page for it commits
  /// right after this; [_handedOff] has onUrlChange leave it again.
  void _onWebError(WebResourceError e) {
    if (e.isForMainFrame == false || e.errorType != WebResourceErrorType.unsupportedScheme) return;
    final uri = Uri.tryParse(e.url ?? '');
    if (uri == null || !uri.hasScheme || const {'http', 'https', 'about', 'data', 'blob'}.contains(uri.scheme)) {
      return;
    }
    _handedOff = e.url;
    launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) => false);
  }

  /// A link just handed to another app; see [_onWebError].
  String? _handedOff;

  Future<void> _onPageReady() async {
    if (!_trusted) return;
    try {
      await _web.runJavaScript(watchScript);
    } catch (_) {
      return;
    }
    if (_auto) await _autoFill();
  }

  /// Messages from [watchScript]. Only taken from official pages; what the
  /// student typed is only offered for saving, never saved unasked.
  void _onWatch(JavaScriptMessage m) {
    if (!mounted || !_trusted || m.message.length > 20000) return;
    final Map<String, dynamic> msg;
    try {
      msg = jsonDecode(m.message) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    if (msg['kind'] == 'dom') {
      if (_auto) _autoFill();
      return;
    }
    if (msg['kind'] != 'answer' || msg['field'] is! Map<String, dynamic>) return;
    final raw = msg['field'] as Map<String, dynamic>;
    final field = FormFieldInfo.fromJson(raw);
    _touched.add(field.ref);
    final learned = learn(field, '${raw['value'] ?? ''}', ref.read(profileProvider).value ?? const {});
    final key = '${normalize(field.context)}|${questionOf(field) ?? field.ref}';
    setState(() => learned == null ? _pending.remove(key) : _pending[key] = learned);
  }

  int _runs = 0;

  /// Starts an async page script and waits for its result (opening custom
  /// dropdowns takes a moment). Throws if the page navigates away.
  Future<Object?> _runAsync(String Function(String id) script, {Duration timeout = const Duration(seconds: 15)}) async {
    final id = 'r${++_runs}';
    await _web.runJavaScript(script(id));
    for (var i = 0; i < timeout.inMilliseconds ~/ 100; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final raw = decodeJsResult(await _web.runJavaScriptReturningResult(resultScript(id)));
      final r = raw is String ? decodeJsResult(raw) : raw;
      if (r is Map<String, dynamic>) {
        if (r.containsKey('err')) throw StateError('${r['err']}');
        return r['ok'];
      }
    }
    throw TimeoutException('page script');
  }

  Future<List<FormFieldInfo>> _collect() async {
    final raw = decodeJsResult(await _runAsync(collectScript));
    return [for (final f in (raw as List<dynamic>? ?? const [])) FormFieldInfo.fromJson(f as Map<String, dynamic>)];
  }

  Future<int> _apply(List<FillAction> actions) async {
    if (actions.isEmpty) return 0;
    // Fields are filled one by one, waiting for the page's own checks on
    // the server between them, so a long form takes a while.
    final n = await _runAsync((id) => applyScript(id, [for (final a in actions) a.toJson()]),
        timeout: Duration(seconds: 20 + actions.length * 6));
    return n is num ? n.toInt() : 0;
  }

  /// Quiet fill of empty fields the student hasn't touched, as pages and
  /// form steps appear.
  Future<void> _autoFill() async {
    if (_autoBusy || _filling || !_trusted || !mounted) return;
    _autoBusy = true;
    try {
      final profile = await ref.read(profileProvider.future);
      var done = 0;
      // A choice can show or load other fields (email domain "Others" →
      // its box; state → district): fill again, at most 3 rounds.
      for (var round = 0; round < 3; round++) {
        if (round > 0) await Future<void>.delayed(const Duration(milliseconds: 900));
        final plan = planFill(await _collect(), profile, examFields: _exam?.fields ?? const []);
        final actions = [for (final a in plan.actions) if (!_touched.contains(a.ref)) a];
        if (actions.isEmpty) break;
        _touched.addAll(actions.map((a) => a.ref));
        done += await _apply(actions);
        if (!actions.any((a) => a.option != null)) break;
      }
      if (!mounted || done == 0) return;
      setState(() => _canUndo = true);
      final l = context.l10n;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text('${l.fillDone(done)}. ${l.fillCheckBeforeSubmit}'),
          action: SnackBarAction(label: l.undo, onPressed: _undo),
          // With an action a snack bar stays until dismissed, covering the
          // form; Undo also stays next to "Fill this page".
          persist: false,
          duration: const Duration(seconds: 6),
        ));
    } catch (_) {
      // The page changed mid-way; the next page or step tries again.
    } finally {
      _autoBusy = false;
    }
  }

  PortalCatalog? get _catalog => ref.read(portalCatalogProvider).value;
  bool get _trusted => _catalog?.isTrusted(_url) ?? false;

  Future<void> _introOnce() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('fillIntroSeen') ?? false) return;
    if (!mounted) return;
    await showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final l = ctx.l10n;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.fillIntroTitle, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              for (final (icon, text) in [
                (Icons.login, l.fillIntro1),
                (Icons.auto_fix_high, l.fillIntro2),
                (Icons.fact_check_outlined, l.fillIntro3),
                (Icons.shield_outlined, l.fillIntro4),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(icon, size: 22, color: Theme.of(ctx).colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(child: Text(text)),
                  ]),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(l.gotIt)),
              ),
            ]),
          ),
        );
      },
    );
    await prefs.setBool('fillIntroSeen', true);
  }

  Future<void> _fill({bool overwrite = false}) async {
    final l = context.l10n;
    if (!_trusted) {
      showSnack(context, l.fillOnlyOfficial);
      return;
    }
    setState(() => _filling = true);
    try {
      final profile = await ref.read(profileProvider.future);
      // A choice can load the next one's options (state → district), so
      // fill again while dropdowns keep changing, at most 3 rounds.
      var fields = <FormFieldInfo>[];
      var plan = const FillPlan([], []);
      var done = 0;
      final filled = <String>{};
      for (var round = 0; round < 3; round++) {
        if (round > 0) await Future<void>.delayed(const Duration(milliseconds: 900));
        fields = await _collect();
        plan = planFill(fields, profile, examFields: _exam?.fields ?? const [], overwrite: overwrite && round == 0);
        final actions = [for (final a in plan.actions) if (!filled.contains(a.ref)) a];
        if (actions.isEmpty) break;
        filled.addAll(actions.map((a) => a.ref));
        _touched.addAll(actions.map((a) => a.ref));
        done += await _apply(actions);
        if (!actions.any((a) => a.option != null)) break;
      }
      final attach = await _attachments(fields);
      if (!mounted) return;
      setState(() => _canUndo = _canUndo || done > 0);
      if (fields.isEmpty) {
        showSnack(context, l.fillNoFields);
      } else if (done == 0 && plan.unsure.isEmpty && attach.isEmpty) {
        showSnack(context, profile.isEmpty ? l.fillProfileEmpty : l.fillNothingToDo);
      } else {
        await _showResult(done, plan.unsure, attach);
      }
    } catch (e) {
      if (mounted) showSnack(context, l.fillFailed);
    } finally {
      if (mounted) setState(() => _filling = false);
    }
  }

  /// Empty file boxes this exam's newest kit has a file for.
  Future<List<_Attachment>> _attachments(List<FormFieldInfo> fields) async {
    final exam = _exam;
    if (exam == null) return const [];
    final kit = await _kitFiles(exam.id);
    final out = <_Attachment>[];
    for (final f in fields) {
      final slot = matchUpload(f, exam.uploads);
      if (slot == null) continue;
      final file = kit.where((k) {
        final n = p.basename(k.path);
        return n == '${slot.slot}.jpg' || n.startsWith('${slot.slot}_');
      }).firstOrNull;
      if (file != null) out.add(_Attachment(f, slot, file));
    }
    return out;
  }

  Future<List<File>> _kitFiles(String examId) => latestKitFiles(examId);

  Future<void> _attach(List<_Attachment> items) async {
    var n = 0;
    for (final a in items) {
      final bytes = await a.file.readAsBytes();
      final r = decodeJsResult(
          await _web.runJavaScriptReturningResult(attachScript(a.field.ref, p.basename(a.file.path), base64Encode(bytes))));
      if (r is num && r > 0) n++;
    }
    if (mounted) showSnack(context, context.l10n.fillAttached(n));
  }

  /// Offers to keep what the student typed, for other forms.
  Future<bool> _reviewPending() async {
    final l = context.l10n;
    final items = _pending.values.toList();
    final chosen = {for (var i = 0; i < items.length; i++) i};
    final ok = await showModalBottomSheet<bool>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(
                title: Text(l.rememberTitle, style: Theme.of(ctx).textTheme.titleMedium),
                subtitle: Text(l.rememberHelp),
              ),
              Flexible(
                child: ListView(shrinkWrap: true, children: [
                  for (var i = 0; i < items.length; i++)
                    CheckboxListTile(
                      value: chosen.contains(i),
                      onChanged: (v) => setSheet(() => v! ? chosen.add(i) : chosen.remove(i)),
                      title: Text(items[i].label, maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        items[i].profileKey == null ? items[i].value : '${items[i].value}\n${l.rememberToProfile}',
                      ),
                    ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(children: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.rememberDiscard)),
                  const Spacer(),
                  FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.save)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
    if (ok == null) return false; // dismissed: keep them for later
    if (ok) {
      final keep = [for (final i in chosen) items[i]];
      final profile = await ref.read(profileProvider.future);
      await ref.read(profileProvider.notifier).saveAll(remember(profile, keep, DateTime.now()));
      if (mounted && keep.isNotEmpty) showSnack(context, l.rememberSaved(keep.length));
    }
    if (mounted) setState(_pending.clear);
    return true;
  }

  Future<void> _setAuto(bool v) async {
    setState(() => _auto = v);
    await (await SharedPreferences.getInstance()).setBool('autoFill', v);
    if (v) await _autoFill();
  }

  Future<void> _showResult(int done, List<String> unsure, List<_Attachment> attach) async {
    final l = context.l10n;
    final theme = Theme.of(context);
    await showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.check_circle, color: AppColors.success),
              const SizedBox(width: 8),
              Expanded(child: Text(l.fillDone(done), style: theme.textTheme.titleMedium)),
            ]),
            const SizedBox(height: 8),
            Text(l.fillCheckBeforeSubmit),
            if (unsure.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l.fillChooseYourself, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              for (final u in unsure.toSet()) Text('• $u'),
            ],
            if (attach.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l.fillAttachTitle, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              for (final a in attach)
                Text('• ${a.field.label.isNotEmpty ? a.field.label : a.slot.label} ← ${p.basename(a.file.path)} '
                    '(${AppFiles.sizeLabel(a.file.lengthSync())})'),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _attach(attach);
                },
                icon: const Icon(Icons.attach_file),
                label: Text(l.fillAttach),
              ),
            ],
            const SizedBox(height: 16),
            Row(children: [
              if (done > 0)
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _undo();
                  },
                  icon: const Icon(Icons.undo),
                  label: Text(l.undo),
                ),
              const Spacer(),
              FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(l.ok)),
            ]),
          ]),
        ),
      ),
    );
  }

  Future<void> _undo() async {
    try {
      final r = decodeJsResult(await _web.runJavaScriptReturningResult(undoScript));
      final kept = r is Map ? (r['kept'] as num?)?.toInt() ?? 0 : 0;
      if (kept > 0 && mounted) showSnack(context, context.l10n.fillUndoKeptDropdowns);
    } catch (_) {
      // The page went away; nothing to put back.
    } finally {
      if (mounted) setState(() => _canUndo = false);
    }
  }

  /// Portal "Choose file" buttons: this exam's kit, a Vault file, or any file.
  Future<List<String>> _pickFiles(FileSelectorParams params) async {
    final l = context.l10n;
    final accept = params.acceptTypes.join(',').toLowerCase();
    bool fits(String path) {
      if (accept.isEmpty || accept.contains('*/*')) return true;
      final ext = p.extension(path).toLowerCase();
      if (ext == '.pdf') return accept.contains('pdf');
      return accept.contains('image') || accept.contains(ext.substring(1)) || (ext == '.jpg' && accept.contains('jpeg'));
    }

    final examId = widget.target.examId;
    final kit = examId == null ? const <File>[] : [for (final f in await _kitFiles(examId)) if (fits(f.path)) f];
    final vault = await ref.read(vaultProvider.future);
    final vaultFiles = [for (final d in vault.all) if (fits('x${d.ext}')) d];
    if (!mounted) return const [];

    final choice = await showModalBottomSheet<Object>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.75),
          child: ListView(shrinkWrap: true, children: [
            ListTile(title: Text(l.fillPickFile, style: Theme.of(ctx).textTheme.titleMedium)),
            if (kit.isNotEmpty) ...[
              _header(ctx, l.fillFromKit),
              for (final f in kit)
                ListTile(
                  leading: Icon(f.path.endsWith('.pdf') ? Icons.picture_as_pdf_outlined : Icons.image_outlined),
                  title: Text(p.basename(f.path)),
                  subtitle: Text(AppFiles.sizeLabel(f.lengthSync())),
                  onTap: () => Navigator.pop(ctx, f),
                ),
            ] else if (examId != null)
              ListTile(leading: const Icon(Icons.info_outline), title: Text(l.fillNoKitYet)),
            if (vaultFiles.isNotEmpty) ...[
              _header(ctx, l.navVault),
              for (final d in vaultFiles)
                ListTile(
                  leading: Icon(d.isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined),
                  title: Text(l.docLabel(d.type)),
                  subtitle: Text(d.isPdf ? 'PDF' : 'JPG'),
                  onTap: () => Navigator.pop(ctx, d),
                ),
            ],
            _header(ctx, l.fillOtherFile),
            ListTile(
              leading: const Icon(Icons.folder_open_outlined),
              title: Text(l.fillChooseFromPhone),
              onTap: () => Navigator.pop(ctx, 'phone'),
            ),
          ]),
        ),
      ),
    );
    String? path;
    if (choice is File) {
      path = choice.path;
    } else if (choice is VaultDoc) {
      path = (await ref.read(vaultRepositoryProvider).exportTemp(choice)).path;
    } else if (choice == 'phone' && mounted) {
      // Through the shared picker: a Google Drive file shows its download
      // and a failure a message. Any kind of file, as the site decides.
      final f = (await pickFiles(context, null)).firstOrNull;
      if (f != null) {
        final dir = Directory(p.join((await getTemporaryDirectory()).path, 'portal_upload',
            '${DateTime.now().microsecondsSinceEpoch}'));
        await dir.create(recursive: true);
        final out = File(p.join(dir.path, p.basename(f.name)));
        await out.writeAsBytes(f.bytes, flush: true);
        path = out.path;
      }
    }
    return path == null ? const [] : [Uri.file(path).toString()];
  }

  Widget _header(BuildContext ctx, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(text, style: Theme.of(ctx).textTheme.labelLarge?.copyWith(color: Theme.of(ctx).colorScheme.primary)),
      );

  /// Live photo capture (e.g. SSC) asks for the camera: only on official
  /// sites, and only after the student agrees.
  Future<void> _onPermission(WebViewPermissionRequest request) async {
    final l = context.l10n;
    final wantsCamera = request.types.contains(WebViewPermissionResourceType.camera);
    if (!_trusted || !wantsCamera) {
      await request.deny();
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.fillCameraTitle),
        content: Text(l.fillCameraBody(_url?.host ?? '')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.allow)),
        ],
      ),
    );
    if (ok == true && await Permission.camera.request().isGranted) {
      await request.grant();
    } else {
      await request.deny();
    }
  }

  void _openCopyPanel() {
    showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CopyPanel(exam: _exam),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    ref.watch(portalCatalogProvider);
    final trusted = _trusted;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _web.canGoBack()) {
          await _web.goBack();
        } else if (context.mounted) {
          if (_pending.isNotEmpty && !await _reviewPending()) return;
          if (context.mounted) Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.target.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            Row(children: [
              // Light colours: the bar is navy.
              Icon(trusted ? Icons.verified_user : Icons.public, size: 14,
                  color: trusted ? AppColors.successSoft : Colors.white70),
              const SizedBox(width: 4),
              Expanded(
                child: Text(_url?.host ?? '',
                    style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
            ]),
          ]),
          actions: [
            IconButton(tooltip: l.reload, icon: const Icon(Icons.refresh), onPressed: () => _web.reload()),
            PopupMenuButton<String>(
              onSelected: (v) async {
                switch (v) {
                  case 'auto':
                    await _setAuto(!_auto);
                  case 'overwrite':
                    await _fill(overwrite: true);
                  case 'external':
                    if (_url != null) await launchUrl(_url!, mode: LaunchMode.externalApplication);
                  case 'copy':
                    await Clipboard.setData(ClipboardData(text: _url.toString()));
                  case 'track':
                    if (context.mounted) {
                      await trackExam(context, ref, examId: _exam?.id, examName: _exam?.name ?? widget.target.title);
                    }
                }
              },
              itemBuilder: (_) => [
                CheckedPopupMenuItem(value: 'auto', checked: _auto, child: Text(l.fillAuto)),
                PopupMenuItem(value: 'overwrite', enabled: trusted, child: Text(l.fillOverwrite)),
                if (_exam != null) PopupMenuItem(value: 'track', child: Text(l.saveToTracker)),
                PopupMenuItem(value: 'external', child: Text(l.openInBrowser)),
                PopupMenuItem(value: 'copy', child: Text(l.copyLink)),
              ],
            ),
          ],
          bottom: _progress < 100
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(3),
                  child: LinearProgressIndicator(value: _progress / 100, minHeight: 3),
                )
              : null,
        ),
        body: WebViewWidget(controller: _web),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
            ),
            child: Row(children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  onPressed: _filling ? null : () => _fill(),
                  icon: _filling
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : Icon(trusted ? Icons.auto_fix_high : Icons.block),
                  label: Text(trusted ? l.fillThisPage : l.fillNotOfficial),
                ),
              ),
              if (_canUndo)
                IconButton(tooltip: l.undo, icon: const Icon(Icons.undo), onPressed: _undo),
              if (_pending.isNotEmpty)
                IconButton(
                  tooltip: l.rememberTitle,
                  icon: Badge(label: Text('${_pending.length}'), child: const Icon(Icons.bookmark_add_outlined)),
                  onPressed: _reviewPending,
                ),
              IconButton.filledTonal(
                tooltip: l.copyPanel,
                icon: const Icon(Icons.content_copy),
                onPressed: _openCopyPanel,
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Attachment {
  const _Attachment(this.field, this.slot, this.file);
  final FormFieldInfo field;
  final UploadSlot slot;
  final File file;
}

/// Profile values to copy one by one, formatted for the exam when known.
class _CopyPanel extends ConsumerWidget {
  const _CopyPanel({this.exam});
  final ExamSpec? exam;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final profile = ref.watch(profileProvider).value ?? const {};
    final rows = <(String, String)>[
      if (exam != null)
        for (final f in exam!.fields) (f.portalLabel, applyTransform(profileValue(profile, f.profileKey), f.transform))
      else
        for (final f in allProfileFields) (l.fieldLabel(f), profile[f.key] ?? ''),
      for (final a in savedAnswers(profile).values) (a.label, a.value),
    ].where((r) => r.$2.isNotEmpty).toList();
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: rows.isEmpty
            ? Padding(padding: const EdgeInsets.all(24), child: Text(l.fillProfileEmpty))
            : ListView(shrinkWrap: true, children: [
                ListTile(title: Text(l.copyPanel, style: theme.textTheme.titleMedium), subtitle: Text(l.copyPanelHelp)),
                for (final (label, value) in rows)
                  ListTile(
                    dense: true,
                    title: Text(label, style: theme.textTheme.bodySmall),
                    subtitle: Text(value, style: theme.textTheme.bodyLarge),
                    trailing: const Icon(Icons.copy, size: 18),
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: value));
                      showSnack(context, l.copiedField(label));
                    },
                  ),
              ]),
      ),
    );
  }
}
