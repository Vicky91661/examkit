/// Where a student goes back to finish an application form.
library;

import '../../autofill/data/portals.dart';
import '../../feed/data/notice.dart';
import 'application.dart';

/// A page to continue an application on, and whether ExamKit may fill in the
/// student's details there (only on the portals bundled in the app).
class ContinueLink {
  const ContinueLink(this.url, this.title, {required this.canFill});
  final String url;
  final String title;
  final bool canFill;
}

/// The job's apply page from the feed (the newest notice for this exam and
/// year whose link the app may open), else the exam's official portal, else
/// null.
ContinueLink? continueLink(Application app, Feed? feed, PortalCatalog? catalog) {
  if (feed != null) {
    final jobs = [
      for (final n in feed.notices)
        if (n.job?.applyUrl != null &&
            n.year == app.year &&
            (app.examId != null ? n.examId == app.examId : n.exam == app.examName))
          n,
    ]..sort((a, b) => b.published.compareTo(a.published));
    for (final n in jobs) {
      final uri = Uri.tryParse(n.job!.applyUrl!);
      final trusted = catalog?.isTrusted(uri) ?? false;
      if (trusted || feed.allowsApply(uri)) return ContinueLink(n.job!.applyUrl!, n.exam, canFill: trusted);
    }
  }
  final portal = app.examId == null ? null : catalog?.forExam(app.examId!);
  if (portal == null) return null;
  return ContinueLink(portal.url, portal.name, canFill: catalog!.isTrusted(Uri.tryParse(portal.url)));
}
