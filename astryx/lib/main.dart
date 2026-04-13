import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/focus_provider.dart';
import 'theme/astryx_theme.dart';
import 'widgets/astryx_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarBrightness: Brightness.dark,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const AstryxApp());
}

class AstryxApp extends StatelessWidget {
  const AstryxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FocusProvider(),
      child: Consumer<FocusProvider>(
        builder: (context, fp, _) {
          return MaterialApp(
            title: 'Astryx',
            debugShowCheckedModeBanner: false,
            theme: fp.isWitch
                ? AstryxTheme.witchTheme()
                : AstryxTheme.wizardTheme(),
            home: const AstryxShell(),
          );
        },
      ),
    );
  }
}
