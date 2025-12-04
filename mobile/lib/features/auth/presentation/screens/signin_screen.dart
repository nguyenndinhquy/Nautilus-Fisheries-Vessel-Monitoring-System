import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quanlytauca/features/auth/presentation/cubit/signin_cubit.dart';
import 'package:quanlytauca/features/auth/presentation/cubit/signin_state.dart';
import 'package:quanlytauca/Home/Homepage.dart';
import 'package:quanlytauca/features/auth/presentation/screens/forget_password_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // Color palette: navy/blue accents
  static const Color ivory = Color.fromARGB(255, 251, 250, 248);
  static const Color navy = Color(0xFF05204A);
  static const Color blue = Color(0xFF1976D2);

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showHelpContact() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trợ giúp & Liên hệ',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Hỗ trợ kỹ thuật: +84 123 456 789',
                  style: TextStyle(color: navy.withOpacity(0.85)),
                ),
                const SizedBox(height: 6),
                Text(
                  'Email: support@quanlytauca.vn',
                  style: TextStyle(color: navy.withOpacity(0.85)),
                ),
                const SizedBox(height: 12),
                Text(
                  'Giờ làm việc: 8:00 - 17:00 (T2 - T6)',
                  style: TextStyle(color: navy.withOpacity(0.75)),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Đóng'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      body: BlocListener<SigninCubit, SigninState>(
        listener: (context, state) {
          if (state is SigninSuccess) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const Homepage()),
            );
          }
          if (state is SigninFailure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.error),
                  backgroundColor: Colors.redAccent,
                ),
              );
          }
        },
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 28.0,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Card container
                      Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(maxWidth: 520),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 24,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: navy.withOpacity(0.08),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Icon and texts
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.directions_boat,
                                    size: 56,
                                    color: blue,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Chào mừng trở lại',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: navy,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Đăng nhập vào hệ thống quản lý tàu cá',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: navy.withOpacity(0.7),
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Username
                              TextFormField(
                                controller: _usernameController,
                                textInputAction: TextInputAction.next,
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 16,
                                ),
                                decoration: InputDecoration(
                                  labelText: 'Tên đăng nhập',
                                  labelStyle: TextStyle(
                                    color: navy.withOpacity(0.7),
                                  ),
                                  prefixIcon: Icon(
                                    Icons.person_outline,
                                    color: navy.withOpacity(0.6),
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                    horizontal: 12,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: navy.withOpacity(0.12),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: blue),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Vui lòng nhập tên đăng nhập';
                                  }
                                  if (value.length < 4 || value.length > 32) {
                                    return 'Tên đăng nhập phải từ 4 đến 32 ký tự';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),

                              // Password
                              TextFormField(
                                controller: _passwordController,
                                obscureText: true,
                                textInputAction: TextInputAction.done,
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 16,
                                ),
                                decoration: InputDecoration(
                                  labelText: 'Mật khẩu',
                                  labelStyle: TextStyle(
                                    color: navy.withOpacity(0.7),
                                  ),
                                  prefixIcon: Icon(
                                    Icons.lock_outline,
                                    color: navy.withOpacity(0.6),
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                    horizontal: 12,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: navy.withOpacity(0.12),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: blue),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Vui lòng nhập mật khẩu';
                                  }
                                  if (value.length < 8 || value.length > 128) {
                                    return 'Mật khẩu phải từ 8 đến 128 ký tự';
                                  }
                                  final hasUppercase = value.contains(RegExp(r'[A-Z]'));
                                  final hasLowercase = value.contains(RegExp(r'[a-z]'));
                                  final hasDigits = value.contains(RegExp(r'[0-9]'));
                                  final hasSpecialCharacters = value.contains(RegExp(r'[^a-zA-Z0-9]'));
                                  
                                  if (!hasUppercase || !hasLowercase || !hasDigits || !hasSpecialCharacters) {
                                    return 'Mật khẩu phải chứa chữ hoa, chữ thường, số và ký tự đặc biệt';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 20),

                              // Login button
                              BlocBuilder<SigninCubit, SigninState>(
                                builder: (context, state) {
                                  final bool loading = state is SigninLoading;
                                  return SizedBox(
                                    height: 52,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: blue,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        textStyle: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      onPressed: loading
                                          ? null
                                          : () {
                                              if (_formKey.currentState!
                                                  .validate()) {
                                                context
                                                    .read<SigninCubit>()
                                                    .signIn(
                                                      _usernameController.text
                                                          .trim(),
                                                      _passwordController.text,
                                                    );
                                              }
                                            },
                                      child: loading
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2.5,
                                              ),
                                            )
                                          : const Text('Đăng nhập'),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 12),

                              // Forgot password
                              Align(
                                alignment: Alignment.center,
                                child: TextButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const ForgetPassword(),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    'Quên mật khẩu?',
                                    style: TextStyle(color: blue),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Small footer note inside scroll area (redundant with bottom footer)
                    ],
                  ),
                ),
              ),

              // Bottom fixed footer: Help & Contact
              Positioned(
                left: 0,
                right: 0,
                bottom: 10,
                child: SafeArea(
                  child: Center(
                    child: TextButton.icon(
                      onPressed: _showHelpContact,
                      icon: Icon(
                        Icons.help_outline,
                        color: navy.withOpacity(0.8),
                      ),
                      label: Text(
                        'Trợ giúp & Liên hệ',
                        style: TextStyle(color: navy.withOpacity(0.85)),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                      ),
                    ),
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
