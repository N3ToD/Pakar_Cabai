// ignore_for_file: unused_field, deprecated_member_use

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:diagnosa_cabai_1/screen/homepage.dart';
import 'package:diagnosa_cabai_1/constants/app_colors.dart';
import 'package:diagnosa_cabai_1/auth/registrasi.dart';
import 'package:diagnosa_cabai_1/auth/login_admin.dart';
import 'package:diagnosa_cabai_1/constants/api_config.dart';

class LoginScreen extends StatefulWidget {
  final bool isRegister;

  const LoginScreen({super.key, required this.isRegister});

  @override
  State<LoginScreen> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isPasswordVisible = false;

  final Color _primaryColor = const Color(0xFF2E7D32);
  final Color _lightGreen = const Color(0xFF43A047);
  final Color _bglight = const Color(0xFFF9FAFB);
  final Color _buttonColor = const Color(0xFF2E7D32);
  final Color _bgdark = const Color.fromARGB(255, 26, 26, 26);
  final Color _darktextcolor = const Color.fromARGB(255, 0, 0, 0);
  final Color _lighttextcolor = const Color.fromARGB(255, 165, 165, 165);
  final Color _textcolor = const Color(0xFFFFFFFF);
  final Color _bordercolor = const Color.fromARGB(255, 202, 202, 202);

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username dan password wajib diisi.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final response = await http
          .post(
            apiUri('login.php'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': username,
              'password': password,
              'role': 'user',
            }),
          )
          .timeout(const Duration(seconds: 20));

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Format respons login tidak valid.');
      }
      if (response.statusCode != 200 || decoded['status'] != 'success') {
        final message = decoded['message'];
        throw Exception(
          message is String ? message : 'Login gagal. Periksa akun Anda.',
        );
      }

      final userId = decoded['id'];
      final authenticatedRole = decoded['role'];
      if (userId is! int ||
          userId <= 0 ||
          authenticatedRole is! String ||
          authenticatedRole != 'user') {
        throw const FormatException(
          'Data akun dari server tidak sesuai dengan pilihan role.',
        );
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('id_user', userId);
      await prefs.setString('role_user', authenticatedRole);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomePage(isLoggedIn: true),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Login gagal: $message')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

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
                          primaryColor: AppColors.primaryColor,
                          buttonColor: AppColors.buttonColor,
                          isPasswordVisible: _isPasswordVisible,
                          usernameController: _usernameController,
                          passwordController: _passwordController,
                          onTogglePasswordVisibility: () {
                            setState(
                              () => _isPasswordVisible = !_isPasswordVisible,
                            );
                          },
                        ),
                        const SizedBox(height: 30),
                        _LoginButton(
                          buttonColor: AppColors.buttonColor,
                          isLoading: _isLoading,
                          onPressed: _login,
                        ),
                        const SizedBox(height: 20),
                        _SocialMediaLog(
                          textColor: AppColors.darkTextColor,
                          borderColor: AppColors.borderColor,
                          isLoading: _isLoading,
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
          "Silahkan Login untuk melanjutkan ke menu utama",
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
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final VoidCallback onTogglePasswordVisibility;
  const _LoginForms({
    required this.darkColor,
    required this.bodyColor,
    required this.borderColor,
    required this.primaryColor,
    required this.buttonColor,
    required this.isPasswordVisible,
    required this.usernameController,
    required this.passwordController,
    required this.onTogglePasswordVisibility,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label("Username"),
        _inputFields(
          Icons.person_outline_rounded,
          "Username",
          controller: usernameController,
        ),
        const SizedBox(height: 25),
        _label("Password"),
        _inputFields(
          Icons.lock_open_rounded,
          "Password",
          controller: passwordController,
          isPassword: true,
          suffix: IconButton(
            onPressed: onTogglePasswordVisibility,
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
    required TextEditingController controller,
  }) {
    return Container(
      // ignore: sort_child_properties_last
      child: TextField(
        controller: controller,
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

class _SocialMediaLog extends StatelessWidget {
  const _SocialMediaLog({
    required this.textColor,
    required this.borderColor,
    required this.isLoading,
  });

  final Color textColor;
  final Color borderColor;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Center(
          child: Text(
            'or Sign In With',
            style: TextStyle(
              color: textColor.withOpacity(0.6),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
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
            onPressed: isLoading
                ? null
                : () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const AdminLoginScreen(isRegister: false),
                      ),
                    );
                  },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset('assets/img/Google__G__logo.svg', height: 18),
                const SizedBox(width: 12),
                Text(
                  'Admin Login',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: textColor,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

//Login Button

class _LoginButton extends StatelessWidget {
  final Color buttonColor;
  final bool isLoading;
  final VoidCallback onPressed;
  const _LoginButton({
    required this.buttonColor,
    required this.isLoading,
    required this.onPressed,
  });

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
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text(
                "Sign In",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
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
