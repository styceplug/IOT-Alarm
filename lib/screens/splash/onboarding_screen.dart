import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/routes.dart';
import '../../utils/app_constants.dart';
import '../../utils/colors.dart';
import '../../utils/dimensions.dart';
import '../../widgets/custom_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<String> _onboardImages = [
    AppConstants.getPngAsset('notify'),
    AppConstants.getPngAsset('cctv-camera'),
    AppConstants.getPngAsset('padlock'),
  ];

  final List<String> _onboardTitle = [
    'Instant Intruder Alerts',
    'Powerful Alarm System',
    'Stay in Control',
  ];

  final List<String> _onboardSubtitle = [
    'Get notified the moment movement or intrusion is detected.',
    'A loud alarm activates instantly to deter unwanted access.',
    'Monitor and manage your security system anytime, anywhere.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: Dimensions.screenHeight,
        width: Dimensions.screenWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.width20,
          vertical: Dimensions.height20,
        ),
        color: AppColors.primary5,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: Dimensions.height100),
            Expanded(
              child: SizedBox(
                height: Dimensions.screenHeight*0.6,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _onboardImages.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    return Column(
                      children: [
                        Container(
                          height: Dimensions.screenHeight*0.4,
                          width: Dimensions.screenWidth,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(_onboardImages[index]),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        SizedBox(height: Dimensions.height30),
                        Text(
                          _onboardTitle[index],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: Dimensions.font23,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: Dimensions.height5),
                        Text(
                          _onboardSubtitle[index],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: Dimensions.font14,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: Dimensions.height20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_onboardImages.length, (index) {
                return Container(
                  margin: EdgeInsets.symmetric(horizontal: Dimensions.width5),
                  width: _currentPage == index ? 10 : 8,
                  height: _currentPage == index ? 10 : 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentPage == index ? Colors.white : Colors.grey,
                  ),
                );
              }),
            ),

            SizedBox(height: Dimensions.height70),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimensions.width20),
              child: CustomButton(
                text:
                    _currentPage == _onboardImages.length - 1
                        ? 'Get Started'
                        : 'Continue',
                onPressed: () {
                  Get.offAllNamed(AppRoutes.homeScreen);
                },
                backgroundColor: AppColors.primary6,
              ),
            ),

            SizedBox(height: Dimensions.height50),
          ],
        ),
      ),
    );
  }
}
