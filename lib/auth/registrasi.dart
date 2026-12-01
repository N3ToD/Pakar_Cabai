import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:diagnosa_cabai_1/constants/app_colors.dart';
import 'package:diagnosa_cabai_1/auth/login.dart';


class RegistrasiScreen extends StatefulWidget {
  const RegistrasiScreen({super.key});

  @override
  State<RegistrasiScreen> createState() => _RegistrasiScreenState();
}

class _RegistrasiScreenState extends State<RegistrasiScreen> {
  bool isPasswordVisible = false;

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
                        _RegisterHeader(
                          darkColor: AppColors.darkTextColor,
                          bodyColor: AppColors.lightTextColor,
                        ),
                        const SizedBox(height: 48),
                        _RegisterForms(
                          darkColor: AppColors.darkTextColor,
                          bodyColor: AppColors.lightTextColor,
                          borderColor: AppColors.borderColor,
                          primaryColor: AppColors.primaryColor,
                          buttonColor: AppColors.buttonColor,
                          isPasswordVisible: isPasswordVisible,
                        ),
                        const SizedBox(height: 30),
                        _RegisterButton(buttonColor: AppColors.buttonColor),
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

//Register Header
class _RegisterHeader extends StatelessWidget {
  final Color darkColor, bodyColor;
  const _RegisterHeader({required this.darkColor, required this.bodyColor});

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
          "Silahkan Registrasi untuk melanjutkan ke menu utama",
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

class _RegisterForms extends StatelessWidget {
  final Color darkColor, bodyColor, borderColor, primaryColor, buttonColor;
  final bool isPasswordVisible;
  const _RegisterForms({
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
        _label("Username"),
        _inputFields(Icons.person_outline_rounded, "Name"),
        const SizedBox(height: 25),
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
        color: bodyColor.withValues(alpha: 0.8),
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
          hintStyle: TextStyle(color: bodyColor.withValues(alpha: 0.4), fontSize: 15),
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
            color: darkColor.withValues(alpha: 0.03),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );
  }
}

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
              MaterialPageRoute(
                builder: (context) => LoginScreen(isRegister: false),
              ),
            );},
          child: Text(
            "Sudah Punya Akun?",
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

class _RegisterButton extends StatelessWidget {
  final Color buttonColor;
  const _RegisterButton({required this.buttonColor});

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
              builder: (context) => const LoginScreen(isRegister: true),
            ),
          );
        },
        child: const Text(
          "Register",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
