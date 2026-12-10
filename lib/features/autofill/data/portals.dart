import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// An official site where applications are filled.
class Portal {
  const Portal({required this.id, required this.name, required this.url, this.exams = const [], this.state});
  final String id;
  final String name;
  final String url;
  final List<String> exams;
  final String? state;

  factory Portal.fromJson(Map<String, dynamic> j) => Portal(
        id: j['id'] as String,
        name: j['name'] as String,
        url: j['url'] as String,
        exams: (j['exams'] as List<dynamic>? ?? const []).cast<String>(),
        state: j['state'] as String?,
      );
}

class PortalCatalog {
  const PortalCatalog(this.portals, this.trustedSuffixes);
  final List<Portal> portals;
  final List<String> trustedSuffixes;

  factory PortalCatalog.fromJson(Map<String, dynamic> j) => PortalCatalog(
        [for (final p in j['portals'] as List<dynamic>) Portal.fromJson(p as Map<String, dynamic>)],
        (j['trustedHostSuffixes'] as List<dynamic>).cast<String>(),
      );

  Portal? forExam(String examId) {
    for (final p in portals) {
      if (p.exams.contains(examId)) return p;
    }
    return null;
  }

  /// The profile is only put into pages on official sites over HTTPS, so a
  /// look-alike site opened from a link can't collect it.
  bool isTrusted(Uri? uri) {
    if (uri == null || uri.scheme != 'https') return false;
    final host = uri.host.toLowerCase();
    return trustedSuffixes.any((s) {
      final bare = s.startsWith('.') ? s.substring(1) : s;
      return host == bare || host.endsWith('.$bare');
    });
  }
}

final portalCatalogProvider = FutureProvider<PortalCatalog>((ref) async =>
    PortalCatalog.fromJson(jsonDecode(await rootBundle.loadString('assets/portals/portals.json')) as Map<String, dynamic>));
