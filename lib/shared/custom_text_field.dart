import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hungry/core/constants/app_colors.dart';

class CustomTextField extends StatefulWidget {
  const CustomTextField({
    super.key,
    required this.hint,
    required this.isPassword,
    required this.controller,
    required this.isEmail,
  });

  final String hint;
  final bool isPassword;
  final bool isEmail;
  final TextEditingController controller;

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  void _togglePassword() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      cursorColor: AppColors.primaryColor,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'please fill ${widget.hint}';
        }
        if (widget.isEmail &&
            (!value.contains('@') || !value.contains('.com'))) {
          return 'Please write the email right with (@ and .com)';
        }
        if (value.split('@').length > 2 &&
            value.contains(' ') &&
            !value.split('@')[1].contains('.') &&
            value.split('@')[1].split('.').last.length < 2) {
          return 'Please write the email with one (@) and one (.)';
        }

        return null;
      },
      obscureText: _obscureText,
      cursorHeight: 20,
      controller: widget.controller,
      decoration: InputDecoration(
        suffixIcon: widget.isPassword
            ? GestureDetector(
                onTap: _togglePassword,
                child: _obscureText
                    ? Icon(CupertinoIcons.eye_slash)
                    : Icon(CupertinoIcons.eye),
              )
            : null,
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
        ),
        hintText: widget.hint,
        fillColor: Colors.white,
        filled: true,
      ),
    );
  }
}
