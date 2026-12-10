import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuliahku/core/router/main_shell.dart';
import 'package:kuliahku/features/beranda/presentation/beranda_screen.dart';
import 'package:kuliahku/features/jadwal/presentation/jadwal_screen.dart';
import 'package:kuliahku/features/keuangan/presentation/keuangan_screen.dart';
import 'package:kuliahku/features/pengaturan/presentation/pengaturan_screen.dart';
import 'package:kuliahku/features/profil/presentation/profil_screen.dart';
import 'package:kuliahku/features/tugas/presentation/tugas_screen.dart';
import 'package:material_ui/material_ui.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Konfigurasi `go_router` dengan `StatefulShellRoute` (5 tab utama) + `/pengaturan`.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/beranda',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/beranda',
                name: 'beranda',
                builder: (context, state) => const BerandaScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tugas',
                name: 'tugas',
                builder: (context, state) => const TugasScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/jadwal',
                name: 'jadwal',
                builder: (context, state) => const JadwalScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/keuangan',
                name: 'keuangan',
                builder: (context, state) => const KeuanganScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profil',
                name: 'profil',
                builder: (context, state) => const ProfilScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/pengaturan',
        name: 'pengaturan',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PengaturanScreen(),
      ),
    ],
  );
});
