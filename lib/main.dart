import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/services/iap_service.dart';
import 'presentation/providers/cast_provider.dart';
import 'presentation/providers/language_provider.dart';
import 'presentation/providers/spell_provider.dart';
import 'presentation/screens/cast_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();


  // Pre-load language preference before first frame.
  final languageProvider = LanguageProvider();
  await languageProvider.load();

  // Initialize IAP: subscribe to purchase stream & restore existing purchases.
  await IAPService.instance.initialize();

  final castProvider = CastProvider()..languageProvider = languageProvider;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => IAPService.instance),
        ChangeNotifierProvider(create: (_) => SpellProvider()),
        ChangeNotifierProvider.value(value: languageProvider),
        ChangeNotifierProvider.value(value: castProvider),
      ],
      child: const VoiceSpellApp(),
    ),
  );
}

class VoiceSpellApp extends StatelessWidget {
  const VoiceSpellApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Keep castProvider.languageProvider in sync whenever the language changes.
    final languageProvider = context.watch<LanguageProvider>();
    context.read<CastProvider>().languageProvider = languageProvider;

    return MaterialApp(
      title: 'VoiceSpell',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6B4EFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const CastScreen(),
    );
  }
}
