import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../shared/views/widgets/other/app_page.dart';
import '../controllers/user_controller.dart';

class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final UserController userCtrl = Get.find<UserController>();

  bool switchSignup = false;
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) => AppPage(
        screenName: 'login',
        body: Obx(
          () => Container(
            constraints: const BoxConstraints(maxWidth: 400),
            margin: const EdgeInsets.only(top: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.colors.bgPaper,
              borderRadius: BorderRadius.circular(AppRadius.iosCard),
              border: Border.all(color: context.colors.separator),
            ),
            child: _body(),
          ),
        ),
      );

  Widget _body() {
    if (userCtrl.isLoggedIn.value) return _signoutBody();
    if (userCtrl.code != null) return _verifyAccBody();
    if (switchSignup) return _signupBody();
    return _signinBody();
  }

  Widget _signupBody() => Column(
        children: <Widget>[
          _title('Sign up'),
          const SizedBox(height: 16),
          _nameInput(),
          const SizedBox(height: 16),
          _passwordInput(),
          const SizedBox(height: 16),
          _confirmPasswordInput(),
          const SizedBox(height: 16),
          _signupButton(),
          const SizedBox(height: 16),
          _errorText(),
          const SizedBox(height: 16),
          _switchButton(),
        ],
      );

  Widget _title(String text) => Semantics(
        header: true,
        child: SelectableText(
          text,
          style: TextStyle(
            fontSize: 15,
            height: 20 / 15,
            fontWeight: FontWeight.w600,
            color: context.colors.textPrimary,
          ),
        ),
      );

  CustomTextField _nameInput() => CustomTextField(
        loading: userCtrl.isLoading.isTrue,
        label: 'Character name',
        controller: userCtrl.nameCtrl,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const <String>[AutofillHints.username],
        textInputAction: TextInputAction.next,
        onChanged: (_) {
          if (userCtrl.error != null) {
            userCtrl.error = null;
            setState(() {});
          }
        },
      );

  CustomTextField _passwordInput() => CustomTextField(
        loading: userCtrl.isLoading.isTrue,
        label: 'Password',
        controller: userCtrl.passwordCtrl,
        obscureText: _obscurePassword,
        autofillHints: <String>[
          switchSignup ? AutofillHints.newPassword : AutofillHints.password,
        ],
        textInputAction: TextInputAction.done,
        suffixIcon: IconButton(
          tooltip: _obscurePassword ? 'Show password' : 'Hide password',
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
          icon: Icon(
            _obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: context.colors.textSecondary,
          ),
        ),
        onChanged: (_) {
          if (userCtrl.error != null) {
            userCtrl.error = null;
            setState(() {});
          }
        },
      );

  CustomTextField _confirmPasswordInput() => CustomTextField(
        loading: userCtrl.isLoading.isTrue,
        label: 'Confirm password',
        controller: userCtrl.confirmPasswordCtrl,
        obscureText: _obscurePassword,
        autofillHints: const <String>[AutofillHints.newPassword],
        textInputAction: TextInputAction.done,
        onChanged: (_) {
          if (userCtrl.error != null) {
            userCtrl.error = null;
            setState(() {});
          }
        },
      );

  PrimaryButton _signupButton() => PrimaryButton(
        text: 'Sign up',
        analyticsLabel: 'auth_sign_up',
        isLoading: userCtrl.isLoading.value,
        onTap: userCtrl.signup,
      );

  Widget _errorText() => Semantics(
        liveRegion: true,
        child: Text(
          userCtrl.error?.value ?? '',
          style: TextStyle(
            fontSize: AppTypography.body,
            height: 18 / 13,
            color: context.colors.dangerText,
          ),
        ),
      );

  Widget _switchButton() => TextButton(
        onPressed: () {
          DsAnalytics.log('tap',
              component: 'auth_button',
              label:
                  switchSignup ? 'auth_switch_signin' : 'auth_switch_signup');
          switchSignup = !switchSignup;
          userCtrl.nameCtrl.clear();
          userCtrl.passwordCtrl.clear();
          userCtrl.confirmPasswordCtrl.clear();
          setState(() {});
        },
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          foregroundColor: context.colors.link,
        ),
        child: Text(
          switchSignup
              ? 'Already registered? Sign in'
              : 'Not registered? Sign up',
          style: const TextStyle(
            fontSize: AppTypography.body,
            height: 18 / 13,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
          ),
        ),
      );

  Widget _verifyAccBody() => Column(
        children: <Widget>[
          _title('Verify account'),
          const SizedBox(height: 16),
          _codeInfoText1(),
          const SizedBox(height: 16),
          _exampleButton(),
          const SizedBox(height: 16),
          _codeText(),
          const SizedBox(height: 16),
          _infoText(),
          const SizedBox(height: 16),
          _codeInfoText2(),
          const SizedBox(height: 16),
          _verifyButton(),
          const SizedBox(height: 16),
          _errorText(),
        ],
      );

  Widget _codeInfoText1() => BetterText(
        'Copy and paste the following code into your character comment on Tibia.com to verify your account.',
        style: TextStyle(
          fontSize: AppTypography.body,
          height: 18 / 13,
          color: context.colors.textSecondary,
        ),
      );

  Widget _exampleButton() => TextButton(
        onPressed: () {
          DsAnalytics.log('tap',
              component: 'auth_button', label: 'auth_verify_example');
          launchUrlString(
              'https://www.tibia.com/community/?subtopic=characters&name=Awaken');
        },
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          foregroundColor: context.colors.link,
        ),
        child: const Text(
          'See example',
          style: TextStyle(decoration: TextDecoration.underline),
        ),
      );

  Widget _codeText() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.colors.bgPaper,
                borderRadius: BorderRadius.circular(AppRadius.iosCard),
                border: Border.all(color: context.colors.separator),
              ),
              child: BetterText(
                userCtrl.code?.value ?? '',
                maxLines: 1,
                style: TextStyle(
                  fontSize: AppTypography.body,
                  height: 18 / 13,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures()
                  ],
                  color: context.colors.textPrimary,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          IconButton(
            tooltip: 'Copy code',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            onPressed: () {
              DsAnalytics.log('tap',
                  component: 'auth_button', label: 'auth_copy_code');
              Clipboard.setData(
                  ClipboardData(text: userCtrl.code?.value ?? ''));
              userCtrl.info = 'Copied!'.obs;
              setState(() {});
            },
            icon: Icon(
              Icons.copy,
              color: context.colors.textSecondary,
            ),
          ),
        ],
      );

  Widget _infoText() => Text(
        userCtrl.info?.value ?? '',
        style: TextStyle(
          fontSize: AppTypography.body,
          height: 18 / 13,
          color: context.colors.success,
        ),
      );

  Widget _codeInfoText2() => BetterText(
        'It may take a while for the comment to update. You can remove the comment after the verification.',
        style: TextStyle(
          fontSize: AppTypography.body,
          height: 18 / 13,
          color: context.colors.textSecondary,
        ),
      );

  Widget _verifyButton() => PrimaryButton(
        text: userCtrl.verified.value ? 'Sign in' : 'Verify',
        analyticsLabel:
            userCtrl.verified.value ? 'auth_sign_in' : 'auth_verify',
        isLoading: userCtrl.isLoading.value,
        color: userCtrl.verified.value ? context.colors.success : null,
        onTap: () {
          if (userCtrl.verified.value) {
            userCtrl.nameCtrl.clear();
            userCtrl.passwordCtrl.clear();
            userCtrl.confirmPasswordCtrl.clear();
            userCtrl.info = null;
            userCtrl.error = null;
            userCtrl.code = null;
            userCtrl.verified = false.obs;
            switchSignup = false;
            setState(() {});
            return;
          }
          userCtrl.info = null;
          userCtrl.error = null;
          setState(() {});
          userCtrl.verify();
        },
      );

  Widget _signinBody() => Column(
        children: <Widget>[
          _title('Sign in'),
          const SizedBox(height: 16),
          _nameInput(),
          const SizedBox(height: 16),
          _passwordInput(),
          const SizedBox(height: 16),
          _signinButton(),
          const SizedBox(height: 16),
          _errorText(),
          const SizedBox(height: 52),
          _switchButton(),
        ],
      );

  Widget _signoutBody() => Column(
        children: <Widget>[
          _userInfo(),
          const SizedBox(height: 16),
          _signoutButton(),
        ],
      );

  Widget _userInfo() => Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            //
            Text(
              'User: ${userCtrl.data?.value.name ?? ''}',
              style: TextStyle(
                fontSize: AppTypography.body,
                height: 18 / 13,
                fontWeight: FontWeight.w600,
                color: context.colors.textPrimary,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Status: ${userCtrl.data?.value.subscriber == true ? 'Premmium Account' : 'Free Account'}',
              style: TextStyle(
                fontSize: AppTypography.body,
                height: 18 / 13,
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      );

  PrimaryButton _signinButton() => PrimaryButton(
        text: 'Sign in',
        analyticsLabel: 'auth_sign_in',
        isLoading: userCtrl.isLoading.value,
        onTap: userCtrl.signin,
      );

  PrimaryButton _signoutButton() => PrimaryButton(
        text: 'Sign out',
        analyticsLabel: 'auth_sign_out',
        isLoading: userCtrl.isLoading.value,
        onTap: userCtrl.signout,
      );
}
