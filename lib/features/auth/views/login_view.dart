import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:hungry/core/constants/app_colors.dart';
import 'package:hungry/core/network/api_error.dart';
import 'package:hungry/features/auth/data/auth_repo.dart';
import 'package:hungry/features/auth/views/signup_view.dart';
import 'package:hungry/features/auth/widgets/custom_button.dart';
import 'package:hungry/root.dart';
import 'package:hungry/shared/custom_snack.dart';
import 'package:hungry/shared/custom_text.dart';
import 'package:hungry/shared/custom_text_field.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  late TextEditingController emailController;
  late TextEditingController passwordController;
  late GlobalKey<FormState> formKey;
  bool isLoading = false;

  AuthRepo authRepo = AuthRepo();

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    emailController.text = "Mando@gmail.com";
    passwordController.text = "123456789";
    formKey = GlobalKey<FormState>();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    setState(() {
      isLoading = true;
    });
    try {
      final user = await authRepo.login(
        emailController.text.trim(),
        passwordController.text.trim(),
      );
      setState(() {
        isLoading = false;
      });

      if (user != null) {
        emailController.clear();
        passwordController.clear();

        if (mounted) {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => Root()));
        }
      } else {
        throw Exception("Login failed. Please try again.");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      String errorMsg = 'Wrong email or password';
      if (e is ApiError) {
        errorMsg = e.message.toString();
      } else if (e is Exception) {
        errorMsg = e.toString().replaceAll("Exception", "");
      } else if (e is String) {
        errorMsg = e;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(customSnack(errorMsg));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      // Top section - fixed height
                      Container(
                        padding: const EdgeInsets.only(top: 60),
                        child: Column(
                          children: [
                            Gap(50),
                            SvgPicture.asset(
                              'assets/logo/logo.svg',
                              colorFilter: ColorFilter.mode(
                                AppColors.primaryColor,
                                BlendMode.srcIn,
                              ),
                              width: 250,
                            ),
                            const Gap(15),
                            CustomText(
                              text: 'Welcome to our Food app',
                              size: 18,
                              weight: FontWeight.bold,
                              color: AppColors.primaryColor,
                            ),
                          ],
                        ),
                      ),
                      const Gap(80),
                      // Scrollable form section
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 10),
                        padding: const EdgeInsets.symmetric(
                          vertical: 40,
                          horizontal: 30,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(18),
                          ),
                        ),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            children: [
                              const Gap(15),
                              CustomTextField(
                                hint: 'Email Address',
                                isPassword: false,
                                isEmail: true,
                                controller: emailController,
                              ),
                              const Gap(15),
                              CustomTextField(
                                hint: 'Password',
                                isPassword: true,
                                isEmail: false,
                                controller: passwordController,
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () {
                                    // Handle forgot password
                                  },
                                  child: const Text(
                                    'Forgot Password?',
                                    style: TextStyle(
                                      color: Colors.yellow,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),

                              const Gap(30),
                              isLoading
                                  ? CupertinoActivityIndicator(
                                      color: Colors.white,
                                    )
                                  : CustomAuthBtn(
                                      text: 'Login',
                                      onTap: () {
                                        if (formKey.currentState!.validate()) {
                                          login();
                                        }
                                      },
                                    ),
                              const Gap(20),
                              // Sign in link
                              GestureDetector(
                                onTap: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => SignupView(),
                                    ),
                                  );
                                },
                                child: RichText(
                                  text: TextSpan(
                                    text: 'Don\'t have an account? ',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Sign up',
                                        style: TextStyle(
                                          color: Colors.yellow,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const Gap(20), // Extra padding at bottom
                              TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => Root()),
                                  );
                                },
                                child: Text(
                                  'Continue as a guest ?',
                                  style: TextStyle(
                                    color: Colors.orange,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
