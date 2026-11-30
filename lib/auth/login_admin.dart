import 'package:flutter/material.dart';

class LoginAdmin extends StatefulWidget {
  final bool isRegister;
  const LoginAdmin({super.key, required this.isRegister});

  @override
  State<LoginAdmin> createState() => _LoginAdminState();
}

class _LoginAdminState extends State<LoginAdmin> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 0, 58, 87),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        _LoginHeader(
                          darkColor: AppColors.darkTextColor,
                          bodyColor: AppColors.lightTextColor,
                        ),
                        const SizedBox(height: 48),
                        _LoginForms(
                          darkColor: AppColors.darkTextColor,
                          bodyColor: AppColors.lightTextColor,
                          borderColor: AppColors.borderColor,
                          primaryColor: AppColors.primaryColor,
                          buttonColor: AppColors.buttonColor,
                          isPasswordVisible: _isPasswordVisible,
                        ),
                        const SizedBox(height: 30),
                        _LoginButton(buttonColor: _buttonColor),
                        const SizedBox(height: 20),
                        _SocialMediaLog(
                          textColor: AppColors.darkTextColor,
                          bodycolor: AppColors.lightTextColor,
                          borderColor: AppColors.borderColor,
                          primarycolor: AppColors.primaryColor,
                          buttoncolor: AppColors.buttonColor,
                        ),
                        const SizedBox(height: 20),
                        _FooterWidget(
                          bodycolor: AppColors.lightTextColor,
                          textColor: AppColors.textColor,
                          borderColor: AppColors.borderColor,
                          primarycolor: AppColors.primaryColor,
                          buttoncolor: AppColors.buttonColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
