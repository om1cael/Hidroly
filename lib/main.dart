import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hidroly/core/logging/app_logger.dart';
import 'package:hidroly/core/navigation/app_routes.dart';
import 'package:hidroly/core/providers/translation_provider.dart';
import 'package:hidroly/core/providers/theme_provider.dart';
import 'package:hidroly/core/ui/themes/themes.dart';
import 'package:hidroly/features/notifications/domain/usecases/recover_notification_scheduler_use_case.dart';
import 'package:hidroly/infra/health_connect/health_connect_service.dart';
import 'package:hidroly/infra/notifications/local_notification_service.dart';

import 'package:workmanager/workmanager.dart';

final supportedLocales = <Locale>[
  Locale('en', 'US'),
  Locale('ru', 'RU'),
  Locale('uk', 'UA'),
  Locale('pt', 'BR'),
  Locale('de'),
  Locale('fr'),
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Workmanager().initialize(callbackDispatcher);

  await EasyLocalization.ensureInitialized();
  await LocalNotificationService().initialize();

  runApp(
    EasyLocalization(
      supportedLocales: supportedLocales,
      path: 'assets/translations',
      fallbackLocale: Locale('en', 'US'),
      useFallbackTranslations: true,
      child: ProviderScope(
        child: const MainApp()
      ),
    )
  );
}

class MainApp extends ConsumerStatefulWidget {
  const MainApp({super.key});

  @override
  ConsumerState<MainApp> createState() => _MainAppState();
}

class _MainAppState extends ConsumerState<MainApp> {
  final _channel = MethodChannel('com.om1cael.hidroly/privacy-policy');

  @override
  void initState() {
    super.initState();

    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onPrivacyPolicyRequested' && mounted) {
        ref.read(routerProvider).push('/privacy-policy');
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final translationProvider = ref.read(translationProviderProvider);
        await ref
            .read(recoverNotificationSchedulerUseCaseProvider)
            .execute(
              translationProvider.translate('notificationTitle'),
              translationProvider.translate('notificationBody'),
            );
      } on Exception catch (error, stackTrace) {
        appLogger.e(
          'Failed to recover notification scheduler',
          error: error,
          stackTrace: stackTrace,
        );
      }

      final requested = await _channel.invokeMethod("handlePrivacyPolicyRequested") ?? false;
      if(requested && mounted) {
        ref.read(routerProvider).go('/privacy-policy');
      }

      await ref.read(healthConnectServiceProvider).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeProviderProvider);
    
    return themeState.when(
      data: (theme) => MaterialApp.router(
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        theme: Themes.lightTheme,
        darkTheme: Themes.darkTheme,
        themeMode: theme,
        routerConfig: ref.watch(routerProvider),
      ),
      error: (e, _) => const Center(child: Text('A fatal error happened.'),), 
      loading: () => const Center(child: CircularProgressIndicator(),),
    );
  }
}