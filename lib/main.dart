import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'screens/splash_screen.dart';
import 'services/database_service.dart';
import 'services/session_service.dart';
import 'services/notification_service.dart';
import 'controllers/auth_controller.dart';
import 'controllers/pokemon_controller.dart';
import 'controllers/battle_controller.dart';
import 'controllers/nearby_pokemon_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await DatabaseService.init();

  await SessionService.init();

  await NotificationService().initialize();
  await NotificationService().requestPermissions();

  await NotificationService().scheduleDailyGacha();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => PokemonController()),
        ChangeNotifierProvider(create: (_) => BattleController()),
        ChangeNotifierProvider(create: (_) => NearbyPokemonController()),
      ],
      child: MaterialApp(
        title: 'Pokemon Battle',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.cyan,
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
