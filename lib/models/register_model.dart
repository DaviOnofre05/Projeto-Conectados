import 'package:app_conectados/util/color_extensions.dart';
import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RegisterModel extends StatelessWidget {
  final void Function()? onLogin;
  final VoidCallback onTogglePassword;
  final bool hidePass;
  final bool isLoading;
  final TextEditingController user;
  final TextEditingController name;
  final TextEditingController password;
  final TextEditingController passwordCopy;

  const RegisterModel({
    super.key,
    required this.onLogin,
    required this.hidePass,
    required this.isLoading,
    required this.onTogglePassword,
    required this.user,
    required this.password,
    required this.passwordCopy,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = password.text.isNotEmpty
        ? screenWidth * 0.7
        : screenWidth * 0.3;

    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: Image.asset("assets/background_login.png").image,
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: SizedBox(
              height: MediaQuery.of(context).size.height,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: MediaQuery.of(context).size.width,
                    height: 120,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Color(0xFF25285A),
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Text(
                      'conectados',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.heebo(
                        fontSize: 45,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  CustomTextInput(
                    hasBorder: true,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Colors.grey.shade400,
                        width: 1.0,
                      ),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white, width: 2.0),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.red, width: 1.0),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.red, width: 2.0),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    labelStyle: TextStyle(
                      color: Colors.white.withOpacityValue(0.7),
                      fontWeight: FontWeight.w500,
                    ),
                    floatingLabelStyle: TextStyle(color: Colors.white),
                    controller: name,
                    label: "Nome",
                    icon: Icon(Icons.person_outlined, color: Colors.white70),
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  CustomTextInput(
                    hasBorder: true,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Colors.grey.shade400,
                        width: 1.0,
                      ),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white, width: 2.0),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.red, width: 1.0),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.red, width: 2.0),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    labelStyle: TextStyle(
                      color: Colors.white.withOpacityValue(0.7),
                      fontWeight: FontWeight.w500,
                    ),
                    floatingLabelStyle: TextStyle(color: Colors.white),
                    controller: user,
                    label: "Email",
                    icon: Icon(Icons.email_outlined, color: Colors.white70),
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  CustomTextInput(
                    hasBorder: true,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Colors.grey.shade400,
                        width: 1.0,
                      ),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white, width: 2.0),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.red, width: 1.0),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.red, width: 2.0),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    labelStyle: TextStyle(
                      color: Colors.white.withOpacityValue(0.7),
                      fontWeight: FontWeight.w500,
                    ),
                    floatingLabelStyle: TextStyle(color: Colors.white),
                    label: "Senha",
                    style: TextStyle(color: Colors.white),
                    controller: password,
                    obscureText: hidePass,
                    icon: IconButton(
                      icon: Icon(
                        hidePass ? Icons.visibility : Icons.visibility_off,
                        color: Colors.white70,
                      ),
                      onPressed: onTogglePassword,
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextInput(
                    hasBorder: true,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Colors.grey.shade400,
                        width: 1.0,
                      ),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white, width: 2.0),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.red, width: 1.0),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.red, width: 2.0),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    labelStyle: TextStyle(
                      color: Colors.white.withOpacityValue(0.7),
                      fontWeight: FontWeight.w500,
                    ),
                    floatingLabelStyle: TextStyle(color: Colors.white),
                    label: "Senha novamente",
                    style: TextStyle(color: Colors.white),
                    controller: passwordCopy,
                    obscureText: hidePass,
                    icon: IconButton(
                      icon: Icon(
                        hidePass ? Icons.visibility : Icons.visibility_off,
                        color: Colors.white70,
                      ),
                      onPressed: onTogglePassword,
                    ),
                  ),
                  const SizedBox(height: 30),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    width: buttonWidth,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: onLogin,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        backgroundColor: Colors.white.withOpacityValue(0.7),
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                          : const Text(
                              "Cadastrar",
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF2148C0),
                              ),
                            ),
                    ),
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
