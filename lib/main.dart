import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kuliahku/core/constants/app_constants.dart';
import 'package:kuliahku/core/notifications/timezone_helper.dart';
import 'package:kuliahku/core/router/app_router.dart';
import 'package:kuliahku/core/theme/app_theme.dart';
import 'package:kuliahku/core/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  await initializeDateFormatting(AppConstants.localeId);
  initializeLocalTimezone();

  runApp(
    const ProviderScope(
      child: KuliahKuApp(),
    ),
  );
}

class KuliahKuApp extends ConsumerWidget {
  const KuliahKuApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: const Locale('id', 'ID'),
      supportedLocales: const [
        Locale('id', 'ID'),
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
    );
  }
}
