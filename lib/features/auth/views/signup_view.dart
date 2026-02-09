import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:hungry/core/constants/app_colors.dart';
import 'package:hungry/core/network/api_error.dart';
import 'package:hungry/features/auth/data/auth_repo.dart';
import 'package:hungry/features/auth/views/login_view.dart';
import 'package:hungry/features/auth/widgets/custom_button.dart';
import 'package:hungry/shared/custom_snack.dart';
import 'package:hungry/shared/custom_text.dart';
import 'package:hungry/shared/custom_text_field.dart';

class SignupView extends StatefulWidget {
  const SignupView({super.key});

  @override
  State<SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<SignupView> {
  late TextEditingController emailController;
  late TextEditingController nameController;
  late TextEditingController passwordController;
  late TextEditingController confirmPassController;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool isLoading = false;

  AuthRepo authRepo = AuthRepo();

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController();
    nameController = TextEditingController();
    passwordController = TextEditingController();
    confirmPassController = TextEditingController();
  }

  @override
  void dispose() {
    emailController.dispose();
    nameController.dispose();
    passwordController.dispose();
    confirmPassController.dispose();
    super.dispose();
  }

  Future<void> signUp() async {
    setState(() {
      isLoading = true;
    });
    try {
      if (passwordController.text != confirmPassController.text) {
        throw Exception("Password doesn't match, please try again");
      }
      final user = await authRepo.signUp(
        emailController.text.trim(),
        passwordController.text.trim(),
        nameController.text.trim(),
      );
      setState(() {
        isLoading = false;
      });

      if (user != null) {
        emailController.clear();
        passwordController.clear();
        nameController.clear();
        confirmPassController.clear();

        if (mounted) {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => LoginView()));
        }
      } else {
        throw Exception("Registration failed. Please try again");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      String errorMsg = 'Registration failed. Please try again';

      if (e is ApiError) {
        errorMsg = e.message.toString();
      } else if (e is Exception) {
        errorMsg = e.toString().replaceAll("Exception: ", "");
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
                      const Gap(30),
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
                            Radius.circular(10),
                          ),
                        ),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            children: [
                              CustomTextField(
                                hint: 'Name',
                                isPassword: false,
                                isEmail: false,
                                controller: nameController,
                              ),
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
                              const Gap(15),
                              CustomTextField(
                                hint: 'Confirm Password',
                                isPassword: true,
                                isEmail: false,
                                controller: confirmPassController,
                              ),
                              const Gap(30),
                              isLoading
                                  ? CupertinoActivityIndicator(
                                      color: Colors.white,
                                    )
                                  : CustomAuthBtn(
                                      text: 'Sign up',

                                      onTap: () {
                                        if (formKey.currentState!.validate()) {
                                          signUp();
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
                                      builder: (_) => LoginView(),
                                    ),
                                  );
                                },
                                child: RichText(
                                  text: TextSpan(
                                    text: 'Already have an account? ',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Sign in',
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
