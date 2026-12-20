import 'dart:convert';

import 'package:diagnosa_cabai_1/constants/api_config.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AdminCreateAccountDialog extends StatefulWidget {
  const AdminCreateAccountDialog({super.key, required this.adminId});

  final int adminId;

  @override
  State<AdminCreateAccountDialog> createState() =>
      _AdminCreateAccountDialogState();
}

class _AdminCreateAccountDialogState extends State<AdminCreateAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _adminPasswordController = TextEditingController();
  bool _isSubmitting = false;
  bool _obscureNewPassword = true;
  bool _obscureAdminPassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _newPasswordController.dispose();
    _adminPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final response = await http
          .post(
            apiUri('create_admin.php'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'admin_id': widget.adminId,
              'admin_password': _adminPasswordController.text,
              'nama': _nameController.text.trim(),
              'username': _usernameController.text.trim(),
              'password': _newPasswordController.text,
            }),
          )
          .timeout(const Duration(seconds: 20));
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Format respons server tidak valid.');
      }
      if (response.statusCode != 201 || decoded['status'] != 'success') {
        final message = decoded['message'];
        throw Exception(
          message is String ? message : 'Akun admin gagal dibuat.',
        );
      }

      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Buat akun admin'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama'),
                textCapitalization: TextCapitalization.words,
                validator: _requiredValidator,
              ),
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'Username'),
                textInputAction: TextInputAction.next,
                validator: _requiredValidator,
              ),
              TextFormField(
                controller: _newPasswordController,
                decoration: InputDecoration(
                  labelText: 'Password akun baru',
                  suffixIcon: IconButton(
                    onPressed: () => setState(
                      () => _obscureNewPassword = !_obscureNewPassword,
                    ),
                    icon: Icon(
                      _obscureNewPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),
                obscureText: _obscureNewPassword,
                validator: _requiredValidator,
              ),
              TextFormField(
                controller: _adminPasswordController,
                decoration: InputDecoration(
                  labelText: 'Password Anda untuk konfirmasi',
                  suffixIcon: IconButton(
                    onPressed: () => setState(
                      () => _obscureAdminPassword = !_obscureAdminPassword,
                    ),
                    icon: Icon(
                      _obscureAdminPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),
                obscureText: _obscureAdminPassword,
                validator: _requiredValidator,
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Buat akun'),
        ),
      ],
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Wajib diisi.';
    }
    return null;
  }
}
