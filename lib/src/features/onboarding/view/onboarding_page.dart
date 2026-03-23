import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/features/onboarding/view/widgets/banner_slider.dart';
import 'package:store_app_demo/src/features/onboarding/viewmodel/onboarding_banner_paths.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(gradient: AppColors.pageGradient),
          child: Column(
            children: [
              SizedBox(
                height: screenHeight * 0.7,
                child: BannerSlider(images: OnboardingBannerPaths.images),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                          ),
                          onPressed: () {
                            Navigator.pushNamed(context, RouteNames.login);
                          },
                          child: const Text('Đăng nhập'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Icon(
                        Icons.shield_outlined,
                        size: 24,
                        color: AppColors.support,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'An toàn & bảo mật',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
