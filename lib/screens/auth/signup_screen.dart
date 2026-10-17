import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/validators.dart';
import '../../core/navigation/app_page_route.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/arch_image.dart';
import '../../widgets/common/paper_card.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/almino_app_bar.dart';
import 'login_screen.dart';
import 'google_auth_webview_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Step 2 OTP flow
  bool _isVerificationRequested = false;
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    // The auth provider is shared, so a failed login can still be holding an
    // error. Clear it after this frame so the screen does not open on it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Provider.of<AuthProvider>(context, listen: false).clearError();
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    for (var c in _otpControllers) {
      c.dispose();
    }
    for (var f in _otpFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _handleRequestCode() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Passwords do not match'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final success = await auth.requestSignupVerification(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      setState(() {
        _isVerificationRequested = true;
      });
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _otpFocusNodes[0].requestFocus();
      });
    }
  }

  void _handleVerifyCode() async {
    final code = _otpControllers.map((c) => c.text.trim()).join();
    if (code.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter the complete 6-digit code'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final success = await auth.verifySignup(
      email: _emailController.text,
      code: code,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Account successfully created! Welcome to Almina Clothing.',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.linen,
      appBar: AlminaAppBar(
        showLogo: false,
        showBackButton: true,
        onBack: () {
          if (_isVerificationRequested) {
            setState(() => _isVerificationRequested = false);
          } else {
            Navigator.pop(context);
          }
        },
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildHeaderImage(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.xl,
                ),
                child: PaperCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: _isVerificationRequested
                      ? _buildOtpVerificationStep(auth)
                      : _buildRegistrationForm(auth),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Arch-cropped collection image that heads the form.
  Widget _buildHeaderImage() {
    return ArchImage(
      imageUrl: AppAssets.heroBanner,
      width: double.infinity,
      height: 190,
      semanticLabel: 'The Almina Clothing collection',
    );
  }

  Widget _buildRegistrationForm(AuthProvider auth) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CREATE ACCOUNT',
            style: AppTypography.overline.copyWith(
              color: AppColors.accentGoldDark,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Create Account', style: AppTypography.displayMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Join the Almina Clothing community for early access to new collections and private member benefits.',
            style: AppTypography.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xl),

          if (auth.errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.errorBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 18,
                    color: AppColors.error,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      auth.errorMessage!,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: _firstNameController,
                  label: 'First Name',
                  hintText: 'First name',
                  validator: (v) =>
                      Validators.validateRequired(v, 'First Name'),
                  autovalidate: true,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: CustomTextField(
                  controller: _lastNameController,
                  label: 'Last Name',
                  hintText: 'Last name',
                  validator: (v) => Validators.validateRequired(v, 'Last Name'),
                  autovalidate: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          CustomTextField(
            controller: _emailController,
            label: 'Email Address',
            hintText: 'name@example.com',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icon(
              Icons.email_outlined,
              size: 20,
              color: AppColors.textMuted,
            ),
            validator: Validators.validateEmail,
            autovalidate: true,
          ),
          const SizedBox(height: AppSpacing.md),

          CustomTextField(
            controller: _passwordController,
            label: 'Password (min 8 chars)',
            hintText: 'Create a password',
            obscureText: _obscurePassword,
            prefixIcon: Icon(
              Icons.lock_outline_rounded,
              size: 20,
              color: AppColors.textMuted,
            ),
            suffixIcon: IconButton(
              tooltip: _obscurePassword ? 'Show password' : 'Hide password',
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: AppColors.textMuted,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
            validator: Validators.validatePassword,
            autovalidate: true,
          ),
          const SizedBox(height: AppSpacing.md),

          CustomTextField(
            controller: _confirmPasswordController,
            label: 'Confirm Password',
            hintText: 'Re-enter password',
            obscureText: _obscureConfirmPassword,
            prefixIcon: Icon(
              Icons.lock_outline_rounded,
              size: 20,
              color: AppColors.textMuted,
            ),
            suffixIcon: IconButton(
              tooltip: _obscureConfirmPassword
                  ? 'Show password'
                  : 'Hide password',
              icon: Icon(
                _obscureConfirmPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: AppColors.textMuted,
              ),
              onPressed: () => setState(
                () => _obscureConfirmPassword = !_obscureConfirmPassword,
              ),
            ),
            validator: Validators.validatePassword,
            autovalidate: true,
          ),
          const SizedBox(height: AppSpacing.xl),

          CustomButton(
            text: 'Send Verification Code',
            onPressed: _handleRequestCode,
            isLoading: auth.isLoading,
          ),
          const SizedBox(height: 20),

          // Social Login Divider
          Row(
            children: [
              // Two equal halves either side of the label, so the rules are
              // always the same length.
              Expanded(child: Divider(color: AppColors.border)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  'or',
                  style: AppTypography.badge.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    letterSpacing: 0.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(child: Divider(color: AppColors.border)),
            ],
          ),
          const SizedBox(height: 18),

          // Google Sign In Button
          OutlinedButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                AppPageRoute(
                  builder: (_) => const GoogleAuthWebViewScreen(),
                ),
              );
              if (result == true && mounted) {
                Navigator.pop(context);
              }
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: BorderSide(color: AppColors.border, width: 1.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              backgroundColor: AppColors.linen,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: Center(
                    child: Text(
                      'G',
                      style: AppTypography.headingLarge.copyWith(
                        color: AppColors.googleBlue,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Continue with Google',
                    style: AppTypography.button.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  'Already have an account? ',
                  style: AppTypography.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Flexible(
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      AppPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  child: Text(
                    'Sign In',
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      decoration: TextDecoration.underline,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOtpVerificationStep(AuthProvider auth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'VERIFY EMAIL',
          style: AppTypography.overline.copyWith(
            color: AppColors.accentGoldDark,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text('Verify Email', style: AppTypography.displayMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'We have sent a 6-digit verification code to ${_emailController.text}. Enter the code below to complete your registration.',
          style: AppTypography.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.xl),

        if (auth.errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.errorBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.error_outline,
                  size: 18,
                  color: AppColors.error,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    auth.errorMessage!,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],

        // 6 Digits OTP Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(6, (index) {
            return SizedBox(
              width: 48,
              height: 56,
              child: TextFormField(
                controller: _otpControllers[index],
                focusNode: _otpFocusNodes[index],
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 1,
                style: AppTypography.headingLarge,
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppColors.link,
                      width: 1.5,
                    ),
                  ),
                ),
                onChanged: (val) {
                  if (val.isNotEmpty && index < 5) {
                    _otpFocusNodes[index + 1].requestFocus();
                  } else if (val.isEmpty && index > 0) {
                    _otpFocusNodes[index - 1].requestFocus();
                  }
                },
              ),
            );
          }),
        ),
        const SizedBox(height: AppSpacing.xl),

        CustomButton(
          text: 'Verify & Create Account',
          onPressed: _handleVerifyCode,
          isLoading: auth.isLoading,
        ),
        const SizedBox(height: AppSpacing.md),

        Center(
          child: TextButton(
            onPressed: () => _handleRequestCode(),
            child: Text(
              'Resend Verification Code',
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

