import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mgmt_template/core/config/config_loader.dart';
import 'package:mgmt_template/core/config/config_providers.dart';
import 'package:mgmt_template/core/env/env.dart';
import 'package:mgmt_template/core/router/app_router.dart';
import 'package:mgmt_template/core/services/app_logger.dart';
import 'package:mgmt_template/core/rbac/access_matrix.dart';
import 'package:mgmt_template/core/theme/app_colors.dart';
import 'package:mgmt_template/core/theme/app_theme.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';
import 'package:mgmt_template/providers/locale_provider.dart';
import 'package:mgmt_template/providers/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize locale data for date formatting (it_IT)
  await initializeDateFormatting('it_IT');

  // Global error handlers
  FlutterError.onError = (details) {
    AppLogger.error(details.exception, stack: details.stack, tag: 'Flutter');
  };

  // Load environment variables
  const flavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  try {
    await dotenv.load(fileName: 'assets/env/.env.$flavor');
  } on Object catch (e, stack) {
    AppLogger.error(e, stack: stack, tag: 'dotenv');
  }

  // Load YAML-driven app configuration
  final appConfig = await ConfigLoader.load();

  // Initialize static color palette from config
  AppColors.init(appConfig.branding.colors);

  // Initialize RBAC access matrix from config
  AccessMatrix.init(appConfig.rbac);

  // Initialize Supabase (skip if placeholder credentials)
  final supabaseUrl = Env.maybeGet('SUPABASE_URL');
  final supabaseAnon = Env.maybeGet('SUPABASE_ANON_KEY');
  final supabaseConfigured = supabaseUrl != null &&
      supabaseUrl.isNotEmpty &&
      supabaseAnon != null &&
      supabaseAnon.isNotEmpty &&
      !supabaseAnon.contains('your-');

  if (supabaseConfigured) {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnon);
  } else {
    AppLogger.warning(
      'Supabase non configurato, modalita demo attiva',
      tag: 'init',
    );
  }

  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(appConfig),
      ],
      child: const MgmtApp(),
    ),
  );
}

class MgmtApp extends ConsumerWidget {
  const MgmtApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final branding = ref.watch(brandingProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: branding.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    );
  }
}
