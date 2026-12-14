import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_utils/utils.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'core/theme_preference.dart';
import 'firebase_options.dart';
import 'forgotten_land.dart';

final List<EnvVar> _required = <EnvVar>[
  EnvVar.databaseKey,
  EnvVar.databaseUrl,
  EnvVar.pathForgottenLandApi,
  EnvVar.pathTibiaArchive,
  EnvVar.pathTibiaArchiveApi,
  EnvVar.pathTibiaDataApi,
];
late final Env env;
String appVersion = '';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final DotEnv dotEnv = DotEnv();
  await dotEnv.load(fileName: 'assets/.env');
  env = Env(env: dotEnv.env, required: _required);

  final PackageInfo packageInfo = await PackageInfo.fromPlatform();
  appVersion = '${packageInfo.version}+${packageInfo.buildNumber}';
  await _initializeFirebase();
  // Load the persisted theme choice before the first frame so a
  // pinned light/dark mode does not flash the system theme.
  await ThemePreference.load();
  runApp(ForgottenLand());
}

Future<void> _initializeFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  customPrint(
      'Firebase projectId: ${DefaultFirebaseOptions.currentPlatform.projectId}');
  // DS components emit default component_tap/component_select events
  // distinguished by client-set labels; forward them to Firebase.
  DsAnalytics.configure(
    (String name, Map<String, Object> parameters) =>
        FirebaseAnalytics.instance.logEvent(name: name, parameters: parameters),
  );
  await FirebaseAnalytics.instance.logAppOpen();

  // Pass all uncaught "fatal" errors from the framework to Crashlytics
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
}
