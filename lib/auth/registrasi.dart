import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:diagnosa_cabai_1/constants/api_config.dart';
import 'package:diagnosa_cabai_1/constants/app_colors.dart';
import 'package:diagnosa_cabai_1/auth/login.dart';

class RegistrasiScreen extends StatefulWidget {
  const RegistrasiScreen({super.key});

  @override
  State<RegistrasiScreen> createState() => _RegistrasiScreenState();
}

class _RegistrasiScreenState extends State<RegistrasiScreen> {
  bool isPasswordVisible = false;
  bool _isSubmitting = false;
  final _namaController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usiaController = TextEditingController();

  @override
  void dispose() {
    _namaController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _usiaController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final nama = _namaController.text.trim();
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    final usia = int.tryParse(_usiaController.text.trim());
    if (nama.isEmpty ||
        username.isEmpty ||
        password.isEmpty ||
        usia == null ||
        usia < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi semua data dengan benar.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final response = await http
          .post(
            apiUri('register.php'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'nama': nama,
              'username': username,
              'password': password,
              'usia': usia,
              'role': 'user',
            }),
          )
          .timeout(const Duration(seconds: 20));
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Format respons registrasi tidak valid.');
      }
      if (response.statusCode != 201 || decoded['status'] != 'success') {
        final message = decoded['message'];
        throw Exception(
          message is String ? message : 'Registrasi gagal diproses.',
        );
      }
      if (decoded['id'] is! int || (decoded['id'] as int) <= 0) {
        throw const FormatException('ID hasil registrasi tidak valid.');
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Akun berhasil dibuat. Silakan login.')),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(isRegister: false),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Registrasi gagal: $message')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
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
                          namaController: _namaController,
                          usernameController: _usernameController,
                          passwordController: _passwordController,
                          usiaController: _usiaController,
                          onTogglePasswordVisibility: () {
                            setState(
                              () => isPasswordVisible = !isPasswordVisible,
                            );
                          },
                        ),
                        const SizedBox(height: 30),
                        _RegisterButton(
                          buttonColor: AppColors.buttonColor,
                          isLoading: _isSubmitting,
                          onPressed: _register,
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
  final TextEditingController namaController;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final TextEditingController usiaController;
  final VoidCallback onTogglePasswordVisibility;
  const _RegisterForms({
    required this.darkColor,
    required this.bodyColor,
    required this.borderColor,
    required this.primaryColor,
    required this.buttonColor,
    required this.isPasswordVisible,
    required this.namaController,
    required this.usernameController,
    required this.passwordController,
    required this.usiaController,
    required this.onTogglePasswordVisibility,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label("Nama"),
        _inputFields(
          Icons.badge_outlined,
          "Nama lengkap",
          controller: namaController,
        ),
        const SizedBox(height: 25),
        _label("Username"),
        _inputFields(
          Icons.person_outline_rounded,
          "Username",
          controller: usernameController,
        ),
        const SizedBox(height: 25),
        _label("Usia"),
        _inputFields(
          Icons.cake_outlined,
          "Usia",
          controller: usiaController,
          keyboardType: TextInputType.number,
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
        color: bodyColor.withValues(alpha: 0.8),
        letterSpacing: 1.2,
      ),
    ),
  );

  Widget _inputFields(
    IconData icon,
    String hint, {
    required TextEditingController controller,
    bool isPassword = false,
    Widget? suffix,
    TextInputType? keyboardType,
  }) {
    return Container(
      // ignore: sort_child_properties_last
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: isPassword && !isPasswordVisible,
        style: TextStyle(color: darkColor, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: bodyColor.withValues(alpha: 0.4),
            fontSize: 15,
          ),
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
            );
          },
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
  final bool isLoading;
  final VoidCallback onPressed;
  const _RegisterButton({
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
                "Register",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }
}
