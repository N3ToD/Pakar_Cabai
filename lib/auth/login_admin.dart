// ignore_for_file: unused_field, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:diagnosa_cabai_1/screen/homepage.dart';
import 'package:diagnosa_cabai_1/constants/app_colors.dart';
import 'package:diagnosa_cabai_1/auth/registrasi.dart';
import 'package:diagnosa_cabai_1/auth/login.dart';

class AdminLoginScreen extends StatefulWidget {
  final bool isRegister;

  const AdminLoginScreen({super.key, required this.isRegister});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginScreen> {
  // ignore: duplicate_ignore
  // ignore: unused_field
  final bool _isLoading = false;
  final bool _isPasswordVisible = false;

  final Color _primaryColor = const Color.fromARGB(255, 122, 25, 25);
  final Color _lightGreen = const Color.fromARGB(255, 122, 25, 25);
  final Color _bglight = const Color(0xFFF9FAFB);
  final Color _buttonColor = const Color.fromARGB(255, 122, 25, 25);
  final Color _bgdark = const Color.fromARGB(255, 26, 26, 26);
  final Color _darktextcolor = const Color.fromARGB(255, 0, 0, 0);
  final Color _lighttextcolor = const Color.fromARGB(255, 165, 165, 165);
  final Color _textcolor = const Color(0xFFFFFFFF);
  final Color _bordercolor = const Color.fromARGB(255, 202, 202, 202);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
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
                          primaryColor: const Color.fromARGB(255, 122, 25, 25),
                          buttonColor: const Color.fromARGB(255, 122, 25, 25),
                          isPasswordVisible: _isPasswordVisible,
                        ),
                        const SizedBox(height: 30),
                        _LoginButton(buttonColor: _buttonColor),
                        const SizedBox(height: 20),
                        _SocialMediaLog(
                          textColor: AppColors.darkTextColor,
                          bodycolor: AppColors.lightTextColor,
                          borderColor: AppColors.borderColor,
                          primarycolor: const Color.fromARGB(255, 122, 25, 25),
                          buttoncolor: const Color.fromARGB(255, 122, 25, 25),
                        ),
                        const SizedBox(height: 20),
                        _FooterWidget(
                          bodycolor: AppColors.lightTextColor,
                          textColor: AppColors.textColor,
                          borderColor: AppColors.borderColor,
                          primarycolor: const Color.fromARGB(255, 122, 25, 25),
                          buttoncolor: const Color.fromARGB(255, 122, 25, 25),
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

//Login Header
class _LoginHeader extends StatelessWidget {
  final Color darkColor, bodyColor;
  const _LoginHeader({required this.darkColor, required this.bodyColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 70),
        Text(
          "Pakar Cabai",
          style: TextStyle(
            color: darkColor,
            fontSize: 34,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          "Silahkan Login untuk melanjutkan ke menu Admin",
          style: TextStyle(
            color: darkColor,
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _LoginForms extends StatelessWidget {
  final Color darkColor, bodyColor, borderColor, primaryColor, buttonColor;
  final bool isPasswordVisible;
  const _LoginForms({
    required this.darkColor,
    required this.bodyColor,
    required this.borderColor,
    required this.primaryColor,
    required this.buttonColor,
    required this.isPasswordVisible,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label("Email Address"),
        _inputFields(Icons.email_outlined, "Email"),
        const SizedBox(height: 25),
        _label("Password"),
        _inputFields(
          Icons.lock_open_rounded,
          "Password",
          isPassword: true,
          suffix: IconButton(
            onPressed: () {},
            icon: Icon(
              isPasswordVisible
                  ? Icons.visibility_rounded
                  : Icons.visibility_off_rounded,
              size: 20,
              color: buttonColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsetsGeometry.only(bottom: 10, left: 4),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: bodyColor.withOpacity(0.8),
        letterSpacing: 1.2,
      ),
    ),
  );

  Widget _inputFields(
    IconData icon,
    String hint, {
    bool isPassword = false,
    Widget? suffix,
  }) {
    return Container(
      // ignore: sort_child_properties_last
      child: TextField(
        obscureText: isPassword && !isPasswordVisible,
        style: TextStyle(color: darkColor, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: bodyColor.withOpacity(0.4), fontSize: 15),
          prefixIcon: Icon(icon, color: primaryColor, size: 22),
          suffixIcon: suffix,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
      ),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: darkColor.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );
  }
}

//Login Button

class _LoginButton extends StatelessWidget {
  final Color buttonColor;
  const _LoginButton({required this.buttonColor});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(10),
          ),
          elevation: 1,
        ),
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const HomePage(isLoggedIn: true),
            ),
          );
        },
        child: const Text(
          "Sign In",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _SocialMediaLog extends StatelessWidget {
  final Color bodycolor, textColor, borderColor, primarycolor, buttoncolor;

  const _SocialMediaLog({
    required this.bodycolor,
    required this.textColor,
    required this.borderColor,
    required this.primarycolor,
    required this.buttoncolor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Center(
          child: Text(
            "or Sign In With",
            style: TextStyle(
              color: textColor.withOpacity(0.6),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            _tile(context, "User/Petani", "assets/img/Google__G__logo.svg"),
          ],
        ),
      ],
    );
  }

  Widget _tile(
    BuildContext context,
    String label,
    String? imageUrl, {
    IconData? icon,
  }) {
    return Expanded(
      child: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: textColor,
          minimumSize: const Size.fromHeight(50),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: borderColor, width: 1.5),
          ),
        ),
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const LoginScreen(isRegister: false),
            ),
          );
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (imageUrl != null)
              imageUrl.endsWith('.svg')
                  ? (imageUrl.startsWith('http')
                        ? SvgPicture.network(imageUrl, height: 18)
                        : SvgPicture.asset(imageUrl, height: 18))
                  : (imageUrl.startsWith('http')
                        ? Image.network(imageUrl, height: 18)
                        : Image.asset(imageUrl, height: 18))
            else
              Icon(icon, size: 22, color: textColor),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: textColor,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//footer
class _FooterWidget extends StatelessWidget {
  final Color bodycolor, textColor, borderColor, primarycolor, buttoncolor;
  const _FooterWidget({
    required this.bodycolor,
    required this.textColor,
    required this.borderColor,
    required this.primarycolor,
    required this.buttoncolor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Registrasi", style: TextStyle(color: bodycolor)),
        TextButton(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const RegistrasiScreen()),
            );
          },
          child: Text(
            "Buat Akun Baru",
            style: TextStyle(
              color: primarycolor,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}
