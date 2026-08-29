import 'package:auto_size_text/auto_size_text.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../providers/auth.dart';
import '../widgets/curved_header.dart';
import '../widgets/error_dialog.dart';
import '../widgets/subjects_input.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  static const routeName = '/register';

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late TextEditingController usernameController;
  late TextEditingController emailController;
  late TextEditingController passwordController;
  late bool passwordVisibility1;
  late TextEditingController confirmPasswordController;
  late bool passwordVisibility2;
  late TextEditingController fullnameController;
  final formKey = GlobalKey<FormState>();

  var _isLoading = false;
  final _controllers = <List<TextEditingController>>[];

  void _callbackfn(List<TextEditingController> controllerPair) {
    _controllers.add(controllerPair);
  }

  void _submit() async {
    Map<String, dynamic> registerData = {
      'email': emailController.text,
      'password': passwordController.text,
      'username': usernameController.text,
      'fullname': fullnameController.text,
      'subjects': <String, dynamic>{},
    };
    for (final controller in _controllers) {
      registerData['subjects'][controller[0].text] =
          controller[1].text.replaceAll(' ', '').split(',');
    }

    setState(() => _isLoading = true);
    try {
      await Provider.of<Auth>(context, listen: false).register(registerData);
      if (mounted) Navigator.popAndPushNamed(context, '/');
    } catch (error) {
      if (mounted) showErrorDialog(error.toString(), context);
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  void initState() {
    super.initState();
    usernameController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    passwordVisibility1 = false;
    confirmPasswordController = TextEditingController();
    passwordVisibility2 = false;
    fullnameController = TextEditingController();
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    fullnameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize:
              Size.fromHeight(MediaQuery.of(context).size.height * 0.14),
          child: AppBar(
            backgroundColor: colorPrimary,
            automaticallyImplyLeading: false,
            flexibleSpace: const Align(
              alignment: AlignmentDirectional(-0.55, -0.1),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(0, 10, 0, 0),
                child: Text('Smart \nAttendance', style: appTitleStyle),
              ),
            ),
            actions: [
              Align(
                alignment: const AlignmentDirectional(0.1, 0.15),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(0),
                  child: Image.asset(
                    'assets/images/2123.png',
                    width: MediaQuery.of(context).size.width * 0.25,
                    height: MediaQuery.of(context).size.height * 0.4,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
            elevation: 0,
          ),
        ),
        backgroundColor: Colors.white,
        body: SafeArea(
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(1, 0, 0, 0),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const CurvedHeader(),
                      Align(
                        alignment: const AlignmentDirectional(-0.85, -0.2),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                              10, 10, 0, 0),
                          child: AutoSizeText(
                            'Welcome On board!',
                            style: GoogleFonts.getFont(
                              'Roboto',
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Padding(
                      padding:
                          const EdgeInsetsDirectional.fromSTEB(0, 25, 0, 0),
                      child: DefaultTabController(
                        length: 2,
                        initialIndex: 0,
                        child: Column(
                          children: [
                            TabBar(
                              labelColor: colorPrimary,
                              labelStyle: GoogleFonts.getFont(
                                'Roboto',
                                fontSize: 18,
                              ),
                              indicatorColor: colorSecondary,
                              indicatorWeight: 3,
                              tabs: const [
                                Tab(text: 'Credentials'),
                                Tab(text: 'Details'),
                              ],
                            ),
                            Expanded(
                              child: TabBarView(
                                children: [
                                  // Tab 1: Credentials
                                  _buildCredentialsTab(),
                                  // Tab 2: Details
                                  _buildDetailsTab(),
                                ],
                              ),
                            ),
                          ],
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

  Widget _buildCredentialsTab() {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _buildTextField(
            controller: usernameController,
            hint: 'Username',
            icon: Icons.person_outline_rounded,
            padding: const EdgeInsetsDirectional.fromSTEB(35, 55, 35, 0),
            keyboardType: TextInputType.name,
            validator: (val) {
              if (val == null || val.isEmpty) return 'Username required';
              return null;
            },
          ),
          _buildTextField(
            controller: emailController,
            hint: 'Email',
            icon: Icons.email_outlined,
            padding: const EdgeInsetsDirectional.fromSTEB(35, 40, 35, 0),
            keyboardType: TextInputType.emailAddress,
            validator: (val) {
              if (val == null || val.isEmpty) return 'Email Required';
              return null;
            },
          ),
          _buildPasswordField(
            controller: passwordController,
            hint: 'Password',
            visible: passwordVisibility1,
            onToggle: () =>
                setState(() => passwordVisibility1 = !passwordVisibility1),
            padding: const EdgeInsetsDirectional.fromSTEB(35, 40, 35, 0),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Password Required';
              if (val.length < 6) {
                return 'Password must be at least 6 characters long';
              }
              return null;
            },
          ),
          _buildPasswordField(
            controller: confirmPasswordController,
            hint: 'Confirm Password',
            visible: passwordVisibility2,
            onToggle: () =>
                setState(() => passwordVisibility2 = !passwordVisibility2),
            padding: const EdgeInsetsDirectional.fromSTEB(35, 40, 35, 0),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Password Required';
              if (val.length < 6) {
                return 'Password must be at least 6 characters long';
              }
              if (val != passwordController.text) {
                return "Passwords don't match";
              }
              return null;
            },
          ),
          _buildSignInRow(),
        ],
      ),
    );
  }

  Widget _buildDetailsTab() {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _buildTextField(
            controller: fullnameController,
            hint: 'Full Name',
            icon: Icons.person_outline_rounded,
            padding: const EdgeInsetsDirectional.fromSTEB(35, 20, 35, 0),
            keyboardType: TextInputType.name,
            validator: (val) {
              if (val == null || val.isEmpty) return 'Full Name required';
              return null;
            },
          ),
          SubjectsInput(callbackfn: _callbackfn),
          _isLoading
              ? const Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: CircularProgressIndicator(),
                )
              : Padding(
                  padding:
                      const EdgeInsetsDirectional.fromSTEB(0, 20, 0, 0),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(120, 50),
                      backgroundColor: colorSecondary,
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.0),
                      ),
                    ),
                    onPressed: _submit,
                    child: const Text(
                      'Register',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
          _buildSignInRow(),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required EdgeInsetsGeometry padding,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Align(
      alignment: const AlignmentDirectional(0, 0),
      child: Padding(
        padding: padding,
        child: TextFormField(
          onChanged: (text) => EasyDebounce.debounce(
            'ctrl_$hint',
            const Duration(milliseconds: 2000),
            () => setState(() {}),
          ),
          controller: controller,
          obscureText: false,
          decoration: InputDecoration(
            hintText: hint,
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                  color: colorPrimaryLight, width: 3),
              borderRadius: BorderRadius.circular(25),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                  color: colorPrimaryLight, width: 3),
              borderRadius: BorderRadius.circular(25),
            ),
            prefixIcon: Icon(icon, color: colorPrimary),
            suffixIcon: controller.text.isNotEmpty
                ? InkWell(
                    onTap: () => setState(() => controller.clear()),
                    child: const Icon(
                        Icons.clear, color: colorPrimary, size: 22),
                  )
                : null,
          ),
          style: GoogleFonts.getFont(
            'Roboto',
            color: colorPrimaryMuted,
            fontSize: 18,
          ),
          textAlign: TextAlign.center,
          keyboardType: keyboardType,
          validator: validator,
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hint,
    required bool visible,
    required VoidCallback onToggle,
    required EdgeInsetsGeometry padding,
    String? Function(String?)? validator,
  }) {
    return Align(
      alignment: const AlignmentDirectional(0, 0),
      child: Padding(
        padding: padding,
        child: TextFormField(
          controller: controller,
          obscureText: !visible,
          decoration: InputDecoration(
            hintText: hint,
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                  color: colorPrimaryLight, width: 3),
              borderRadius: BorderRadius.circular(25),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                  color: colorPrimaryLight, width: 3),
              borderRadius: BorderRadius.circular(25),
            ),
            prefixIcon: const Icon(Icons.lock_outlined, color: colorPrimary),
            suffixIcon: InkWell(
              onTap: onToggle,
              child: Icon(
                visible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: colorPrimary,
                size: 22,
              ),
            ),
          ),
          style: GoogleFonts.getFont(
            'Roboto',
            color: colorPrimaryMuted,
            fontSize: 18,
          ),
          textAlign: TextAlign.center,
          keyboardType: TextInputType.visiblePassword,
          validator: validator,
        ),
      ),
    );
  }

  Widget _buildSignInRow() {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(0, 20, 0, 0),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'Already have an account?',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: colorPrimaryMuted,
              fontSize: 16,
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: colorSecondary,
            ),
            onPressed: () {
              Navigator.of(context)
                  .pushReplacementNamed(LoginScreen.routeName);
            },
            child: const Text(
              'Sign In',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: colorSecondary,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
