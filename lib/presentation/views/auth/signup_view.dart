import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'dart:io';

import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:root_mobile/shared/styles/colors.dart';
import '../../viewmodels/auth/auth_controller.dart';
import 'package:root_mobile/core/routes/app_routes.dart';
import 'package:root_mobile/core/network/api/image_api.dart';

class SignupView extends StatefulWidget {
  const SignupView({super.key});

  @override
  State<SignupView> createState() => _SignupViewState();
}

final AuthController controller = Get.find();
final TextEditingController emailController = TextEditingController();
final TextEditingController passwordController = TextEditingController();
final TextEditingController usernameController = TextEditingController();
final ImagePicker _picker = ImagePicker();
final ImageApi _imageApi = ImageApi();

class Language {
  final String code;
  final String name;
  final String displayName;

  Language({required this.code, required this.name, required this.displayName});
}

class _SignupViewState extends State<SignupView> {
  bool _obscurePassword = true;
  File? _pickedFile;
  bool _showLanguageDropdown = false;
  String _selectedLanguage = 'English';

  final List<Language> _languages = [
    Language(code: 'en', name: 'English', displayName: 'English'),
    Language(code: 'fr', name: 'France', displayName: 'France'),
    Language(code: 'ja', name: '日本', displayName: '日本'),
    Language(code: 'cs', name: 'Česko', displayName: 'Česko'),
    Language(code: 'hi', name: 'भारत', displayName: 'भारत'),
    Language(code: 'ko', name: '대한민국', displayName: '대한민국'),
  ];

  @override
  void initState() {
    super.initState();
    ever(controller.user, (user) {
      if (user != null) {
        Get.offAllNamed(AppRoutes.login);
      }
    });
  }

  String _getDeviceLocale() {
    final selectedLang = _languages.firstWhere(
      (lang) => lang.name == _selectedLanguage,
      orElse: () => _languages[0],
    );
    return selectedLang.code;
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: 20),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Get.back(),
                          child: SvgPicture.asset(
                            'assets/svgs/back.svg',
                            width: 7,
                            height: 14,
                            colorFilter: ColorFilter.mode(
                              Color(0xFF656565),
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                        SizedBox(width: 20),
                        Text(
                          'Sign Up',
                          style: TextStyle(
                            fontSize: 24,
                            height: 29 / 24,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Pretendard',
                            color: colors.black,
                          ),
                        ),
                        Spacer(),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _showLanguageDropdown = !_showLanguageDropdown;
                            });
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgPicture.asset('assets/svgs/language.svg'),
                              SizedBox(width: 2),
                              Text(
                                _selectedLanguage,
                                style: TextStyle(
                                  fontSize: 10,
                                  height: 12 / 10,
                                  fontFamily: 'Pretendard',
                                  fontWeight: FontWeight.w500,
                                  color: colors.black,
                                ),
                              ),
                              SizedBox(width: 4),
                              !_showLanguageDropdown
                                  ? SvgPicture.asset(
                                      'assets/svgs/forward.svg',
                                      width: 3,
                                      height: 6,
                                      colorFilter: ColorFilter.mode(
                                        Color(0xFF656565),
                                        BlendMode.srcIn,
                                      ),
                                    )
                                  : SvgPicture.asset(
                                      'assets/svgs/down.svg',
                                      width: 6,
                                      height: 3,
                                      colorFilter: ColorFilter.mode(
                                        Color(0xFF656565),
                                        BlendMode.srcIn,
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 25),
                    GestureDetector(
                      onTap: () async {
                        final XFile? file = await _picker.pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 80,
                        );
                        if (file != null) {
                          setState(() {
                            _pickedFile = File(file.path);
                          });
                        }
                      },
                      child: Center(
                        child: Container(
                          width: 124,
                          height: 124,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _pickedFile == null
                                ? const Color(0xFFF6F6F6)
                                : Colors.yellow[300],
                            border: Border.all(
                              color: const Color(0xFF777777),
                              width: 2,
                            ),
                          ),
                          child: _pickedFile == null
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset(
                                      'assets/svgs/camera.svg',
                                      colorFilter: ColorFilter.mode(
                                        Color(0xFFCCCCCC),
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                    SizedBox(height: 5),
                                    Text(
                                      'Upload Profile',
                                      style: TextStyle(
                                        fontSize: 10,
                                        height: 12 / 10,
                                        color: const Color(0xFF787878),
                                        fontFamily: 'Pretendard',
                                      ),
                                    ),
                                  ],
                                )
                              : ClipOval(
                                  child: Image.file(
                                    _pickedFile!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    SizedBox(height: 28),
                    Text(
                      'Username',
                      style: TextStyle(
                        fontSize: 12,
                        height: 14 / 12,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Pretendard',
                        color: colors.black,
                      ),
                    ),
                    SizedBox(height: 4),
                    TextField(
                      controller: usernameController,
                      cursorColor: colors.black,
                      decoration: InputDecoration(
                        hintText: 'Create your Username',
                        hintStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          height: 14 / 12,
                          color: const Color(0xFFA4A4A4),
                          fontFamily: 'Pretendard',
                        ),
                        filled: true,
                        fillColor: colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(0),
                          borderSide: BorderSide(
                            color: const Color(0xFF858585),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(0),
                          borderSide: BorderSide(
                            color: const Color(0xFF858585),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(0),
                          borderSide: BorderSide(
                            color: const Color(0xFF858585),
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 14 / 12,
                        color: colors.black,
                        fontFamily: 'Pretendard',
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Email Address',
                      style: TextStyle(
                        fontSize: 12,
                        height: 14 / 12,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Pretendard',
                        color: colors.black,
                      ),
                    ),
                    SizedBox(height: 4),
                    TextField(
                      controller: emailController,
                      cursorColor: colors.black,
                      decoration: InputDecoration(
                        hintText: 'Enter Email Address',
                        hintStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          height: 14 / 12,
                          color: const Color(0xFFA4A4A4),
                          fontFamily: 'Pretendard',
                        ),
                        filled: true,
                        fillColor: colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(0),
                          borderSide: BorderSide(
                            color: const Color(0xFF858585),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(0),
                          borderSide: BorderSide(
                            color: const Color(0xFF858585),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(0),
                          borderSide: BorderSide(
                            color: const Color(0xFF858585),
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 14 / 12,
                        color: colors.black,
                        fontFamily: 'Pretendard',
                      ),
                    ),
                    SizedBox(height: 30),
                    Text(
                      'Password',
                      style: TextStyle(
                        fontSize: 12,
                        height: 14 / 12,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Pretendard',
                        color: colors.black,
                      ),
                    ),
                    SizedBox(height: 4),
                    TextField(
                      controller: passwordController,
                      cursorColor: colors.black,
                      decoration: InputDecoration(
                        hintText: 'Create your Password',
                        hintStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          height: 14 / 12,
                          color: const Color(0xFFA4A4A4),
                          fontFamily: 'Pretendard',
                        ),
                        filled: true,
                        fillColor: colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(0),
                          borderSide: BorderSide(
                            color: const Color(0xFF858585),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(0),
                          borderSide: BorderSide(
                            color: const Color(0xFF858585),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(0),
                          borderSide: BorderSide(
                            color: const Color(0xFF858585),
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 14 / 12,
                        color: colors.black,
                        fontFamily: 'Pretendard',
                      ),
                    ),
                    SizedBox(height: 112),
                    Obx(
                      () => ElevatedButton(
                        onPressed: controller.isLoading.value
                            ? null
                            : () async {
                                final locale = _getDeviceLocale();
                                if (_pickedFile != null) {
                                  final res = await _imageApi.uploadImage(
                                    _pickedFile!,
                                  );
                                  if (res == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('이미지 업로드에 실패했습니다'),
                                      ),
                                    );
                                    return;
                                  }
                                  final id = int.tryParse(res);
                                  if (id == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('서버가 이미지 ID를 반환하지 않았습니다'),
                                      ),
                                    );
                                    return;
                                  }
                                  controller.signup(
                                    emailController.text,
                                    passwordController.text,
                                    usernameController.text,
                                    locale,
                                    profileImageId: id,
                                  );
                                } else {
                                  controller.signup(
                                    emailController.text,
                                    passwordController.text,
                                    usernameController.text,
                                    locale,
                                  );
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.lightGreen,
                          foregroundColor: colors.black,
                          padding: EdgeInsets.symmetric(vertical: 13.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(0),
                          ),
                          side: BorderSide(color: colors.black, width: 1.7),
                          elevation: 0,
                        ),
                        child: controller.isLoading.value
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    colors.black,
                                  ),
                                ),
                              )
                            : Text(
                                'Sign Up',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Pretendard',
                                ),
                              ),
                      ),
                    ),
                    if (controller.signupError.value.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          controller.signupError.value,
                          style: TextStyle(
                            color: Colors.red,
                            fontFamily: 'Pretendard',
                          ),
                        ),
                      ),
                    SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            if (_showLanguageDropdown)
              Positioned(
                top: 60,
                right: 20,
                child: Container(
                  width: 92,
                  decoration: BoxDecoration(color: Colors.white),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: _languages.asMap().entries.map((entry) {
                      final index = entry.key;
                      final language = entry.value;
                      final isSelected = language.name == _selectedLanguage;
                      final isLast = index == _languages.length - 1;
                      final isFirst = index == 0;
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedLanguage = language.name;
                            _showLanguageDropdown = false;
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 9.5,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFDDFFD4)
                                : colors.white,
                            border: isSelected
                                ? Border.all(
                                    color: const Color(0xFF4A5A46),
                                    width: 1,
                                  )
                                : Border(
                                    top: isFirst
                                        ? BorderSide(
                                            color: colors.black,
                                            width: 1,
                                          )
                                        : BorderSide.none,
                                    left: BorderSide(
                                      color: colors.black,
                                      width: 1,
                                    ),
                                    right: BorderSide(
                                      color: colors.black,
                                      width: 1,
                                    ),
                                    bottom: isLast
                                        ? BorderSide(
                                            color: colors.black,
                                            width: 1,
                                          )
                                        : BorderSide.none,
                                  ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  language.displayName,
                                  style: TextStyle(
                                    fontSize: 10,
                                    height: 12 / 10,
                                    fontFamily: 'Pretendard',
                                    fontWeight: isSelected
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                    color: isSelected
                                        ? const Color(0xFF1F5411)
                                        : const Color(0xFFA3A3A3),
                                  ),
                                ),
                              ),
                              if (isSelected)
                                SvgPicture.asset('assets/svgs/check.svg'),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
