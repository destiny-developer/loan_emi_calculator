import 'package:material_ui/material_ui.dart';

import 'emi_calculator.dart';

void main() {
  runApp(const LoanEmiApp());
}

class LoanEmiApp extends StatelessWidget {
  const LoanEmiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Loan EMI Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1F6B4A),
          primary: const Color(0xFF1F6B4A),
          surface: const Color(0xFFFBF8F3),
        ),
        scaffoldBackgroundColor: const Color(0xFFE7E2D8),
      ),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 440),
                child: EmiCalculator(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
