import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../viewmodels/auth/auth_controller.dart';
import 'package:root_mobile/core/routes/app_routes.dart';
import 'package:root_mobile/shared/styles/colors.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final AuthController controller = Get.put(AuthController());
  final TextEditingController nameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    if (controller.isLoggedIn) {
      Future.microtask(() => Get.offAllNamed(AppRoutes.main));
    }
    ever(controller.token, (token) {
      if (token != null) {
        Get.offAllNamed(AppRoutes.main);
      }
    });
    nameController.addListener(() => setState(() {}));
    passwordController.addListener(() => setState(() {}));
    _nameFocusNode.addListener(() => setState(() {}));
    _passwordFocusNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    nameController.dispose();
    passwordController.dispose();
    _nameFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    Color getNameBorderColor() {
      if (nameController.text.trim().isNotEmpty) {
        return colors.lightGreen;
      }
      return colors.lightOrange;
    }

    Color getPasswordBorderColor() {
      if (passwordController.text.isNotEmpty) {
        return colors.lightGreen;
      }
      return colors.lightOrange;
    }

    return Theme(
      data: Theme.of(context).copyWith(
        textSelectionTheme: TextSelectionThemeData(
          selectionColor: colors.lightGreen.withOpacity(0.3),
        ),
      ),
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: Center(
                child: Image.asset(
                  'assets/images/background.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      Container(color: Colors.grey.shade200),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 19,
                  top: 142,
                  bottom: 142,
                ),
                child: Stack(
                  children: [
                    SvgPicture.asset(
                      'assets/svgs/login_background.svg',
                      width: 351,
                      height: 479,
                    ),
                    Container(
                      padding: EdgeInsets.only(
                        top: 40,
                        bottom: 40,
                        left: 26,
                        right: 26,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            'assets/svgs/logo.svg',
                            width: 100,
                            height: 52,
                          ),
                          SizedBox(height: 23),
                          Text(
                            "Welcome Back!",
                            style: TextStyle(
                              fontSize: 32,
                              height: 38 / 32,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Pretendard',
                              color: colors.black,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            "Login to your account",
                            style: TextStyle(
                              fontSize: 16,
                              height: 19 / 16,
                              fontWeight: FontWeight.w400,
                              fontFamily: 'Pretendard',
                              color: Color(0xFF686868),
                            ),
                          ),
                          SizedBox(height: 50),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 299,
                                height: 40,
                                child: TextField(
                                  controller: nameController,
                                  focusNode: _nameFocusNode,
                                  cursorColor: colors.black,
                                  style: TextStyle(
                                    color: colors.black,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                    height: 14 / 12,
                                    fontFamily: 'Pretendard',
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Username',
                                    hintStyle: TextStyle(
                                      color: Color(0xFFAEAEAE),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                      height: 14 / 12,
                                      fontFamily: 'Pretendard',
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 13,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.zero,
                                      borderSide: BorderSide(
                                        color: getNameBorderColor(),
                                        width: 1.5,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.zero,
                                      borderSide: BorderSide(
                                        color: getNameBorderColor(),
                                        width: 1.5,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.zero,
                                      borderSide: BorderSide(
                                        color: getNameBorderColor(),
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                  keyboardType: TextInputType.text,
                                ),
                              ),
                              SizedBox(height: 18),
                              SizedBox(
                                width: 299,
                                height: 40,
                                child: Stack(
                                  children: [
                                    TextField(
                                      controller: passwordController,
                                      focusNode: _passwordFocusNode,
                                      cursorColor: colors.black,
                                      style: TextStyle(
                                        color: _obscurePassword
                                            ? Colors.transparent
                                            : colors.black,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                        height: 14 / 12,
                                        fontFamily: 'Pretendard',
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Password',
                                        hintStyle: TextStyle(
                                          color: Color(0xFFAEAEAE),
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                          height: 14 / 12,
                                          fontFamily: 'Pretendard',
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 13,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.zero,
                                          borderSide: BorderSide(
                                            color: getPasswordBorderColor(),
                                            width: 1.5,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.zero,
                                          borderSide: BorderSide(
                                            color: getPasswordBorderColor(),
                                            width: 1.5,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.zero,
                                          borderSide: BorderSide(
                                            color: getPasswordBorderColor(),
                                            width: 1.5,
                                          ),
                                        ),
                                        suffixIcon: IconButton(
                                          icon: _obscurePassword
                                              ? SvgPicture.asset(
                                                  'assets/svgs/eye_off.svg',
                                                )
                                              : SvgPicture.asset(
                                                  'assets/svgs/eye_on.svg',
                                                ),
                                          onPressed: () {
                                            setState(() {
                                              _obscurePassword =
                                                  !_obscurePassword;
                                            });
                                          },
                                        ),
                                      ),
                                      obscureText: false,
                                    ),
                                    if (_obscurePassword)
                                      Positioned.fill(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 16,
                                          ),
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: Wrap(
                                              spacing: 0,
                                              runSpacing: 0,
                                              children: List.generate(
                                                passwordController.text.length,
                                                (index) => Container(
                                                  width: 4,
                                                  height: 4,
                                                  margin: EdgeInsets.only(
                                                    right: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: colors.black,
                                                    borderRadius:
                                                        BorderRadius.zero,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 8),
                              TextButton(
                                onPressed: () {},
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 14 / 12,
                                    fontWeight: FontWeight.w400,
                                    fontFamily: 'Pretendard',
                                    color: Color(0xFF4AAC30),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 28),
                          Obx(
                            () => SizedBox(
                              width: 299,
                              height: 44,
                              child: ElevatedButton(
                                onPressed: controller.isLoading.value
                                    ? null
                                    : () async {
                                        if (nameController.text
                                                .trim()
                                                .isEmpty ||
                                            passwordController.text.isEmpty) {
                                          return;
                                        }
                                        await controller.login(
                                          nameController.text.trim(),
                                          passwordController.text,
                                        );
                                        print(controller.loginError.value);
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colors.lightGreen,
                                  foregroundColor: colors.black,
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(0),
                                    side: BorderSide(
                                      color: colors.black,
                                      width: 2,
                                    ),
                                  ),
                                  shadowColor: Colors.transparent,
                                ),
                                child: controller.isLoading.value
                                    ? SizedBox(
                                        height: 19,
                                        width: 19,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: colors.lightGreen,
                                        ),
                                      )
                                    : Text(
                                        'Log-in',
                                        style: TextStyle(
                                          fontSize: 16,
                                          height: 19 / 16,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: 'Pretendard',
                                        ),
                                      ),
                              ),
                            ),
                          ),
                          SizedBox(height: 9),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Don’t have password?",
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 14 / 12,
                                  fontWeight: FontWeight.w400,
                                  fontFamily: 'Pretendard',
                                  color: Color(0xFFB6B6B6),
                                ),
                              ),
                              SizedBox(width: 4),
                              TextButton(
                                onPressed: () {
                                  Get.toNamed(AppRoutes.signup);
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  'Sign Up',
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 14 / 12,
                                    fontWeight: FontWeight.w400,
                                    fontFamily: 'Pretendard',
                                    color: Color(0xFF4AAC30),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
