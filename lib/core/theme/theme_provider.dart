import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/features/profil/application/profil_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Mengelola pengaturan tema aplikasi secara persisten dari `app_settings`
/// dengan default `ThemeMode.system`.
final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(themeModeStreamProvider).asData?.value ?? ThemeMode.system;
});
