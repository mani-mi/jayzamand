import 'package:flutter/material.dart';
import 'core.dart';
import 'models.dart';
import 'services/app_state.dart';
import 'services/billing.dart';
import 'screens/screens.dart';
import 'screens/enhanced_screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = await AppState.load();
  final bank = await QuestionBank.load();
  runApp(HadsApp(state: state, bank: bank, billing: createBilling()));
}

class HadsApp extends StatelessWidget {
  const HadsApp({super.key, required this.state, required this.bank, required this.billing});
  final AppState state;
  final QuestionBank bank;
  final BillingService billing;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'حدس تصویر',
        debugShowCheckedModeBanner: false,
        locale: const Locale('fa'),
        builder: (c, w) => Directionality(textDirection: TextDirection.rtl, child: w!),
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE6B43C), brightness: Brightness.dark, primary: const Color(0xFFE6B43C), onPrimary: const Color(0xFF0B1638), surface: const Color(0xFF14224A)),
          scaffoldBackgroundColor: const Color(0xFF0B1638),
          appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0B1638), foregroundColor: Color(0xFFFFE9A8), centerTitle: true),
          cardTheme: CardThemeData(color: const Color(0xFF14224A), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0x55E6B43C)))),
          dialogTheme: DialogThemeData(backgroundColor: const Color(0xFF14224A), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Color(0xFFE6B43C), width: 2))),
          filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE6B43C), foregroundColor: const Color(0xFF0B1638))),
          outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFFFE9A8), side: const BorderSide(color: Color(0xFFE6B43C)))),
        ),
        home: ListenableBuilder(
          listenable: state,
          builder: (_, __) => state.profile == null
              ? EnhancedSignupScreen(state: state)
              : EnhancedHomeScreen(state: state, bank: bank, billing: billing),
        ),
      );
}
