import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/coffee_supply_provider.dart';
import 'theme/app_theme.dart';
import 'widgets/responsive_shell.dart';

void main() {
  runApp(const CoffeeSupplyApp());
}

class CoffeeSupplyApp extends StatelessWidget {
  const CoffeeSupplyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CoffeeSupplyProvider>(
      create: (_) => CoffeeSupplyProvider(),
      child: MaterialApp(
        title: 'Coffee Supply Platform',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const ResponsiveShell(),
      ),
    );
  }
}
