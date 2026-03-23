import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/exceptions/app_exception.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/features/auth/view/widgets/forgot_password_dialog.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isEmployee = false;
  bool _obscurePassword = true;

  static final RegExp _vnPhoneRegex = RegExp(r'^0\d{9}$');

  String? _validatePhone(String? value) {
    final phone = (value ?? '').trim();
    if (phone.isEmpty) return 'Vui lòng nhập số điện thoại';
    if (!_vnPhoneRegex.hasMatch(phone)) {
      return 'Số điện thoại không hợp lệ (10 số, bắt đầu bằng 0)';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Vui lòng nhập mật khẩu';
    if (password.length < 6) return 'Mật khẩu tối thiểu 6 ký tự';
    return null;
  }

  void _submitLogin() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      final error = ValidationException('Vui lòng kiểm tra lại thông tin đăng nhập');
      AppToast.showError(context, error.toString());
      return;
    }

    final phone = _phoneController.text.trim();
    final password = _passwordController.text;

    final isLoginSuccess = phone == '0900000000' && password == '123456';
    if (!isLoginSuccess) {
      AppToast.showError(context, 'Đăng nhập thất bại. Sai số điện thoại hoặc mật khẩu.');
      return;
    }

    AppToast.showSuccess(context, 'Đăng nhập thành công');
    Navigator.pushNamedAndRemoveUntil(context, RouteNames.home, (route) => false);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đăng nhập'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(gradient: AppColors.pageGradient),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: _validatePhone,
                    decoration: const InputDecoration(
                      labelText: 'Số điện thoại',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: _validatePassword,
                    decoration: InputDecoration(
                      labelText: 'Mật khẩu',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                        icon: Icon(
                          _obscurePassword ? Icons.visibility : Icons.visibility_off,
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => showForgotPasswordDialog(context),
                      child: const Text('Quên mật khẩu?'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _isEmployee = !_isEmployee;
                        });
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            activeColor: AppColors.support,
                            value: _isEmployee,
                            onChanged: (value) {
                              setState(() {
                                _isEmployee = value ?? false;
                              });
                            },
                          ),
                          const Text('Bạn là nhân viên'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                      ),
                      onPressed: _submitLogin,
                      child: const Text('Đăng nhập'),
                    ),
                  ),
                  const Spacer(),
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
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
