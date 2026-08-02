import 'package:flutter/material.dart';
import 'core/constants/app_theme.dart';
import 'presentation/screens/home_screen.dart';

class PersonalExpensesApp extends StatelessWidget {
  const PersonalExpensesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title:                    'Personal Expenses',
      theme:                    AppTheme.lightTheme,
      darkTheme:                AppTheme.darkTheme,
      themeMode:                ThemeMode.system,
      home:                     const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
