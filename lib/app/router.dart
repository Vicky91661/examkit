import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/account/presentation/account_screen.dart';
import '../features/autofill/presentation/portal_browser_screen.dart';
import '../features/autofill/presentation/portal_list_screen.dart';
import '../features/eligibility/age_check_screen.dart';
import '../features/exams/presentation/exam_detail_screen.dart';
import '../features/feed/presentation/jobs_screen.dart';
import '../features/goals/presentation/goals_screen.dart';
import '../features/onboarding/backup_setup_screen.dart';
import '../features/onboarding/welcome_screen.dart';
import '../features/feed/presentation/notices_screen.dart';
import '../features/ocr/presentation/ocr_import_screen.dart';
import '../features/files/file_viewer_screen.dart';
import '../features/files/my_files_screen.dart';
import '../features/tools/presentation/convert_screen.dart';
import '../features/tools/presentation/photo_maker_screen.dart';
import '../features/tools/presentation/photo_sheet_screen.dart';
import '../features/tools/presentation/signature_screen.dart';
import '../features/tools/presentation/sign_pdf_screen.dart';
import '../features/tools/presentation/mask_aadhaar_screen.dart';
import '../features/exams/presentation/exam_list_screen.dart';
import '../features/exams/presentation/kit_builder_screen.dart';
import '../features/home/home_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/profile/presentation/saved_answers_screen.dart';
import '../features/profile/presentation/profile_section_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/tracker/presentation/application_screen.dart';
import '../features/tracker/presentation/applications_screen.dart';
import '../features/share_in/share_in_listener.dart';
import '../features/tools/presentation/compress_pdf_screen.dart';
import '../features/tools/presentation/pdf_to_images_screen.dart';
import '../shared/widgets.dart';
import '../features/tools/presentation/id_copy_screen.dart';
import '../features/tools/presentation/images_to_pdf_screen.dart';
import '../features/tools/presentation/merge_pdf_screen.dart';
import '../features/tools/presentation/organise_pdf_screen.dart';
import '../features/tools/presentation/resize_screen.dart';
import '../features/tools/presentation/tools_screen.dart';
import '../features/vault/presentation/vault_screen.dart';
import '../l10n/l10n.dart';

/// Bottom navigation: Home · Exams · Tools · Vault · Profile.
final appRouter = GoRouter(
  initialLocation: '/',
  // Android hands "Open with ExamKit" files over as a content:// address.
  // Deep links are off (AndroidManifest), and the share handler reads the
  // file itself; any address the app has no screen for goes home instead of
  // showing an error page.
  onException: (_, state, router) => router.go('/'),
  routes: [
    // Full screen, above the bottom bar: the portal has its own controls.
    GoRoute(
      path: '/browse',
      builder: (_, s) => PortalBrowserScreen(
        target: FillTarget(
          url: s.uri.queryParameters['url'] ?? '',
          title: s.uri.queryParameters['title'] ?? '',
          examId: s.uri.queryParameters['exam'],
        ),
      ),
    ),
    GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
    GoRoute(path: '/backup-setup', builder: (_, _) => const BackupSetupScreen()),
    GoRoute(
      path: '/goals',
      builder: (_, s) => GoalsScreen(afterLogin: s.uri.queryParameters['after'] == 'login'),
    ),
    GoRoute(
      path: '/ocr',
      builder: (_, s) => OcrImportScreen(args: s.extra as OcrImportArgs? ?? const OcrImportArgs()),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _Shell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/exams',
            builder: (_, _) => const ExamListScreen(),
            routes: [
              GoRoute(path: 'notices', builder: (_, _) => const NoticesScreen()),
              GoRoute(path: 'jobs', builder: (_, _) => const JobsScreen()),
              GoRoute(
                path: 'applications',
                builder: (_, _) => const ApplicationsScreen(),
                routes: [
                  GoRoute(path: ':appId', builder: (_, s) => ApplicationScreen(id: s.pathParameters['appId']!)),
                ],
              ),
              GoRoute(
                path: ':id',
                builder: (_, s) => ExamDetailScreen(examId: s.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'kit',
                    builder: (_, s) => KitBuilderScreen(examId: s.pathParameters['id']!),
                  ),
                  GoRoute(
                    path: 'age',
                    builder: (_, s) => AgeCheckScreen(examId: s.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/tools',
            builder: (_, _) => const ToolsScreen(),
            routes: [
              // `extra` carries files shared in from other apps.
              GoRoute(path: 'resize', builder: (_, s) => ResizeScreen(initial: s.extra as Uint8List?)),
              GoRoute(
                  path: 'images-to-pdf',
                  builder: (_, s) => ImagesToPdfScreen(initial: (s.extra as List<Uint8List>?) ?? const [])),
              GoRoute(path: 'id-copy', builder: (_, _) => const IdCopyScreen()),
              GoRoute(path: 'photo-maker', builder: (_, _) => const PhotoMakerScreen()),
              GoRoute(path: 'photo-sheet', builder: (_, s) => PhotoSheetScreen(args: s.extra as PhotoPrintArgs?)),
              GoRoute(path: 'convert', builder: (_, _) => const ConvertScreen()),
              GoRoute(path: 'signature', builder: (_, _) => const SignatureScreen()),
              GoRoute(path: 'sign-pdf', builder: (_, s) => SignPdfScreen(initial: s.extra as InputFile?)),
              GoRoute(path: 'mask-aadhaar', builder: (_, s) => MaskAadhaarScreen(initial: s.extra as MaskInput?)),
              GoRoute(path: 'age', builder: (_, _) => const AgeCheckScreen()),
              GoRoute(path: 'fill', builder: (_, _) => const PortalListScreen()),
              GoRoute(
                path: 'files',
                builder: (_, _) => const MyFilesScreen(),
                routes: [
                  GoRoute(path: 'view', builder: (_, s) => FileViewerScreen(path: s.extra! as String)),
                ],
              ),
              GoRoute(
                  path: 'merge',
                  builder: (_, s) => MergePdfScreen(initial: (s.extra as List<InputFile>?) ?? const [])),
              GoRoute(path: 'organise', builder: (_, s) => OrganisePdfScreen(initial: s.extra as InputFile?)),
              GoRoute(path: 'compress', builder: (_, s) => CompressPdfScreen(initial: s.extra as InputFile?)),
              GoRoute(path: 'pdf-to-images', builder: (_, s) => PdfToImagesScreen(initial: s.extra as InputFile?)),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/vault', builder: (_, _) => const VaultScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/profile',
            builder: (_, _) => const ProfileScreen(),
            routes: [
              GoRoute(
                path: 'settings',
                builder: (_, _) => const SettingsScreen(),
                routes: [
                  GoRoute(path: 'set-pin', builder: (_, _) => const SetPinScreen()),
                ],
              ),
              GoRoute(path: 'account', builder: (_, _) => const AccountScreen()),
              GoRoute(path: 'answers', builder: (_, _) => const SavedAnswersScreen()),
              GoRoute(
                path: 'section/:i',
                builder: (_, s) =>
                    ProfileSectionScreen(sectionIndex: int.parse(s.pathParameters['i']!)),
              ),
            ],
          ),
        ]),
      ],
    ),
  ],
);

class _Shell extends StatelessWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StartupPrompt(child: ShareInListener(child: shell)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: context.l10n.navHome),
          NavigationDestination(
              icon: const Icon(Icons.school_outlined), selectedIcon: const Icon(Icons.school), label: context.l10n.navExams),
          NavigationDestination(
              icon: const Icon(Icons.handyman_outlined),
              selectedIcon: const Icon(Icons.handyman),
              label: context.l10n.navTools),
          NavigationDestination(
              icon: const Icon(Icons.folder_outlined), selectedIcon: const Icon(Icons.folder), label: context.l10n.navVault),
          NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: context.l10n.navProfile),
        ],
      ),
    );
  }
}
