import 'package:flutter/material.dart';
import '../widgets/auth_header.dart';
import '../widgets/otp_input_row.dart';
import 'home_screen.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final idCtrl = TextEditingController();
  final pwCtrl = TextEditingController();
  final otpKey = GlobalKey<OtpBoxesState>();

  int stage = 0;
  bool hidePw = true;
  String otpText = '';
  String? errMsg;

  @override
  void dispose() {
    idCtrl.dispose();
    pwCtrl.dispose();
    super.dispose();
  }

  void nextStep() {
    var val = idCtrl.text.trim();
    if (val.isEmpty) {
      setState(() {
        errMsg = 'Please enter a phone number or employee username.';
      });
      return;
    }

    var clean = val.replaceAll(RegExp(r'[\s\-]'), '');
    if (RegExp(r'^\+?\d+$').hasMatch(clean)) {
      var nums = val.replaceAll(RegExp(r'\D'), '');
      if (nums.length < 10 || nums.length > 15) {
        setState(() {
          errMsg = 'Enter a valid 10-digit phone number.';
        });
        return;
      }
      setState(() {
        errMsg = null;
        otpText = '';
        stage = 2;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('6-digit OTP sent to $val (demo: any 6 digits)'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } else {
      if (val.length < 3) {
        setState(() {
          errMsg = 'Employee username must be at least 3 characters.';
        });
        return;
      }
      setState(() {
        errMsg = null;
        pwCtrl.clear();
        hidePw = true;
        stage = 1;
      });
    }
  }

  void checkPw() {
    var pw = pwCtrl.text;
    if (pw.isEmpty) {
      setState(() => errMsg = 'Please enter your password.');
      return;
    }
    if (pw.length < 4) {
      setState(() => errMsg = 'Password must be at least 4 characters.');
      return;
    }

    setState(() => errMsg = null);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) => HomePage(
          userName: idCtrl.text.trim(),
          via: 'Password',
        ),
      ),
    );
  }

  void checkOtp([String? code]) {
    var c = code ?? otpText;
    if (c.length != 6) {
      setState(() => errMsg = 'Please enter the full 6-digit OTP.');
      return;
    }

    setState(() => errMsg = null);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) => HomePage(
          userName: idCtrl.text.trim(),
          via: 'OTP',
        ),
      ),
    );
  }

  void goBack() {
    setState(() {
      errMsg = null;
      otpText = '';
      stage = 0;
    });
  }

  void forgotPopup() {
    showDialog<void>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text('Reset Password'),
        content: const Text(
          'Contact your school administrator or use your registered phone number to sign in with an OTP.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dCtx).pop(),
            child: const Text('OK', style: TextStyle(color: primaryRed)),
          ),
        ],
      ),
    );
  }

  Widget mainBtn(Key btnKey, String text, VoidCallback tap) {
    return SizedBox(
      height: 44,
      child: ElevatedButton(
        key: btnKey,
        onPressed: tap,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryRed,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.arrow_forward_rounded, size: 16),
          ],
        ),
      ),
    );
  }

  InputDecoration fieldStyle(String hint, IconData ic, [Widget? endIcon]) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: grayText, fontSize: 12.5),
      prefixIcon: Icon(ic, color: darkText, size: 18),
      prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      suffixIcon: endIcon,
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: boxBorder, width: 1.1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: primaryRed, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var userVal = idCtrl.text.trim();

    Widget cardContent;
    if (stage == 0) {
      cardContent = Column(
        key: const ValueKey(0),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Login',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: darkText,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Login with your credentials',
            style: TextStyle(fontSize: 11.5, color: grayText),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('identifier_field'),
            controller: idCtrl,
            textInputAction: TextInputAction.done,
            onSubmitted: (v) => nextStep(),
            onChanged: (v) {
              if (errMsg != null) setState(() => errMsg = null);
            },
            decoration: fieldStyle(
              'Phone number or employee username',
              Icons.person_outline_rounded,
            ),
          ),
          if (errMsg != null)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 4),
              child: Text(
                errMsg!,
                style: const TextStyle(
                  color: Color(0xFFB91C1C),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          const SizedBox(height: 10),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.info_outline_rounded, size: 14, color: grayText),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Phone numbers receive an OTP; employee usernames use a password.',
                  style: TextStyle(fontSize: 10.5, color: grayText, height: 1.3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          mainBtn(const Key('continue_button'), 'Continue', nextStep),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: forgotPopup,
              style: TextButton.styleFrom(
                foregroundColor: primaryRed,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
              ),
              child: const Text(
                'Forgot Password',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      );
    } else if (stage == 1) {
      cardContent = Column(
        key: const ValueKey(1),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Enter password',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: darkText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Signing in as $userVal',
                      style: const TextStyle(fontSize: 11.5, color: grayText),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: goBack,
                icon: const Icon(Icons.arrow_back_rounded, size: 16),
                label: const Text('Change'),
                style: TextButton.styleFrom(foregroundColor: primaryRed),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            key: const Key('password_field'),
            controller: pwCtrl,
            autofocus: true,
            obscureText: hidePw,
            textInputAction: TextInputAction.done,
            onSubmitted: (v) => checkPw(),
            onChanged: (v) {
              if (errMsg != null) setState(() => errMsg = null);
            },
            decoration: fieldStyle(
              'Password',
              Icons.lock_outline_rounded,
              IconButton(
                onPressed: () => setState(() => hidePw = !hidePw),
                icon: Icon(
                  hidePw
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: darkText,
                ),
              ),
            ),
          ),
          if (errMsg != null)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 4),
              child: Text(
                errMsg!,
                style: const TextStyle(
                  color: Color(0xFFB91C1C),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          const SizedBox(height: 18),
          mainBtn(const Key('password_submit_button'), 'Sign In', checkPw),
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              onPressed: forgotPopup,
              style: TextButton.styleFrom(foregroundColor: primaryRed),
              child: const Text(
                'Forgot Password',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      );
    } else {
      cardContent = Column(
        key: const ValueKey(2),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Enter OTP',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: darkText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Enter the 6-digit code for $userVal',
                      style: const TextStyle(fontSize: 11.5, color: grayText),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: goBack,
                icon: const Icon(Icons.arrow_back_rounded, size: 16),
                label: const Text('Change'),
                style: TextButton.styleFrom(foregroundColor: primaryRed),
              ),
            ],
          ),
          const SizedBox(height: 20),
          OtpBoxes(
            key: otpKey,
            onType: (v) {
              setState(() {
                otpText = v;
                if (errMsg != null) errMsg = null;
              });
            },
            onDone: checkOtp,
          ),
          if (errMsg != null)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 4),
              child: Text(
                errMsg!,
                style: const TextStyle(
                  color: Color(0xFFB91C1C),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          const SizedBox(height: 20),
          mainBtn(const Key('verify_otp_button'), 'Verify & Continue', checkOtp),
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              onPressed: () {
                otpKey.currentState?.reset();
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text('New OTP sent to $userVal'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
              },
              style: TextButton.styleFrom(foregroundColor: primaryRed),
              child: const Text(
                'Resend OTP',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const HeaderBanner(),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 6, 22, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (stage == 2)
                      const Padding(
                        padding: EdgeInsets.only(left: 10, bottom: 8),
                        child: Text(
                          'Welcome back!',
                          style: TextStyle(
                            fontSize: 12,
                            color: grayText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.16),
                            blurRadius: 14,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        child: cardContent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
