import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/router/app_router.dart';
import 'package:mepov/cores/sync/sync_worker.dart';
import 'package:mepov/features/backup/domain/usecases/create_auto_backup.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/domain/usecases/purge_activity_logs.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/transfer/data/service/transfer_worker.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mepov/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/client/presentation/bloc/client_bloc.dart';
import 'package:mepov/features/launch/presentation/bloc/launch_bloc.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/server/presentation/bloc/server_bloc.dart';
import 'package:mepov/features/credit/presentation/bloc/credit_count_cubit.dart';
import 'package:mepov/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:window_manager/window_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ─── Intercepteurs d'erreurs globaux ────────────────────────────────
  // Capture les exceptions Flutter (widgets, rendering, etc.)
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('══ FlutterError ══════════════════════════');
    debugPrint('${details.exception}');
    debugPrint('${details.stack}');
    debugPrint('══════════════════════════════════════════');
  };

  // Capture les exceptions Dart non gérées hors du widget tree (async, isolates)
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('══ PlatformDispatcher.onError ════════════');
    debugPrint('$error');
    debugPrint('$stack');
    debugPrint('══════════════════════════════════════════');
    return true; // true = erreur gérée, évite le crash de l'isolate
  };

  await windowManager.ensureInitialized();

  // ─── Initialisation du Service Locator ──────────────────────────────
  await setupLocator();

  // ─── Purge du journal d'activité (plus de 12 mois) ──────────────────
  // Un échec ne doit jamais bloquer le démarrage.
  final purge = await sl<PurgeActivityLogs>()();
  purge.fold((failure) => debugPrint('[Log] Purge du journal échouée : ${failure.message}'), (_) {});

  // Restauration appliquée à l'ouverture de la base : journalisée ici, dans la base restaurée.
  if (LocalDatabaseService.consumeRestoreApplied()) {
    await sl<ActivityLogService>().log(ActivityAction.backupRestored);
  }

  // ─── Localisation intl (formats de date en français) ────────────────
  await initializeDateFormatting('fr_FR');

  WindowOptions options = const WindowOptions(minimumSize: Size(1366, 720));

  await windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.setTitle('Mepov');
    await windowManager.maximize();
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(
    MultiBlocProvider(
      providers: [
        // ─── BLoC Section ─────────────────────────────────────────────
        BlocProvider<AuthBloc>(create: (_) => sl<AuthBloc>()),
        BlocProvider<LaunchBloc>(create: (_) => sl<LaunchBloc>()),
        BlocProvider<ServerBloc>(create: (_) => sl<ServerBloc>()),
        BlocProvider<ProductBloc>(create: (_) => sl<ProductBloc>()),
        BlocProvider<CartBloc>(create: (_) => sl<CartBloc>()..add(const CartLoaded())),
        BlocProvider<ClientBloc>(create: (_) => sl<ClientBloc>()..add(const LoadClientsRequested())),
        BlocProvider<SyncBloc>(create: (_) => sl<SyncBloc>()),
        BlocProvider<CreditCountCubit>(create: (_) => sl<CreditCountCubit>()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onExitRequested: () async {
        // Arrêt propre du worker avant fermeture de la fenêtre.
        sl<SyncWorker>().dispose();
        sl<TransferWorker>().dispose();
        // Sauvegarde automatique : un échec ne doit jamais bloquer la fermeture.
        final result = await sl<CreateAutoBackup>()();
        result.fold((failure) => debugPrint('[Backup] Sauvegarde automatique échouée : ${failure.message}'), (_) {});
        return AppExitResponse.exit;
      },
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Mepov',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      // Sélecteurs de dates et textes Material en français.
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [Locale('fr', 'FR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: appRouter,
    );
  }
}
