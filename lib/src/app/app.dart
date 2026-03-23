import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/app_router.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';

class StoreApp extends StatelessWidget {
  const StoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Store App Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: const Color(0xFFF5F8FA),
        useMaterial3: true,
      ),
      initialRoute: RouteNames.onboarding,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
