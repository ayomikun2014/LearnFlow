import 'package:flutter/material.dart';
import 'package:learnflow/constants/app_colors.dart';
import 'package:learnflow/screens/auth/register_screen.dart';
import 'package:learnflow/screens/student_dashboard_screen.dart';
import 'package:learnflow/widgets/custom_button.dart';
import 'package:learnflow/widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  bool rememberMe = false;
  bool _isLoading = false;

  //login function

  Future<void> login() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
    });

    try {
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text('Login Successfuly ')));
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const StudentDashboardScreen()),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 25),
          child: AbsorbPointer(
            absorbing: _isLoading,
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: .start,
                crossAxisAlignment: .start,
                children: [
                  //app logo
                  Center(
                    child: Image.asset(
                      'assets/animation/learnflow_logo.gif',
                      height: 100,
                      width: 100,
                    ),
                  ),
                  SizedBox(height: 50),
                  Center(
                    child: Text(
                      'Welcome Bank!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 30, color: Colors.white),
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Sign in to continue your learning journey',
                    style: TextStyle(color: Colors.white),
                  ),
                  SizedBox(height: 20),
                  CustomTextField(
                    label: 'Email',
                    hint: 'Enter your email address',
                    controller: emailController,
                    prefixicon: Icons.email,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Email is required';
                      }
                      final emailRegex = RegExp(
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                      );

                      if (!emailRegex.hasMatch(value.trim())) {
                        return 'Please enter a valid email address';
                      }

                      return null; // Valid email
                    },
                  ),

                  SizedBox(height: 10),
                  CustomTextField(
                    label: 'Password',
                    hint: 'Enter your password',
                    controller: passwordController,
                    prefixicon: Icons.lock_outline,
                    isPassword: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password is required';
                      }

                      if (value.length < 6) {
                        return 'Password must be at least 6 charaters';
                      }

                      return null;
                    },
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Checkbox(
                        value: rememberMe,
                        activeColor: AppColors.primary,
                        onChanged: (value) {
                          setState(() {
                            rememberMe = value ?? false;
                          });
                        },
                      ),
                      Text(
                        'Remember Me',
                        style: TextStyle(color: AppColors.white),
                      ),
                      Spacer(),
                      TextButton(
                        onPressed: () {
                          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                            SnackBar(
                              content: Text('Forget Password is coming soon'),
                            ),
                          );
                        },
                        child: Text('Forget Password'),
                      ),
                    ],
                  ),
                  SizedBox(height: 22),
                  //submit btn
                  CustomButton(
                    text: 'Login',
                    isLoading: _isLoading,
                    onPressed: login,
                    icon: Icons.arrow_forward_rounded,
                  ),
                  SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: .center,
                    children: [
                      Text(
                        'Don\'t have an account? ',
                        style: TextStyle(color: AppColors.textGrey),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            (MaterialPageRoute(
                              builder: (context) => RegisterScreen(),
                            )),
                          );
                        },
                        child: Text(
                          'Register',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
