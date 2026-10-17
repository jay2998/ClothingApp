import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/almino_app_bar.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/custom_text_field.dart';

/// Edit the signed-in shopper's own details.
///
/// Only the name and phone can change; the email is the account identity and
/// stays fixed. Saving writes through [AuthProvider.updateProfile].
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _phone;
  late final TextEditingController _email;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _firstName = TextEditingController(text: user?.firstName ?? '');
    _lastName = TextEditingController(text: user?.lastName ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
    _email = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    await auth.updateProfile(
      firstName: _firstName.text,
      lastName: _lastName.text,
      phone: _phone.text,
    );

    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Profile updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.linen,
      appBar: const AlminaAppBar(
        showLogo: false,
        showBackButton: true,
        titleText: 'Edit profile',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your details',
                style: AppTypography.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Keep your name and phone up to date so we can reach you about orders.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              CustomTextField(
                controller: _firstName,
                label: 'First name',
                hintText: 'First name',
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter your first name'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              CustomTextField(
                controller: _lastName,
                label: 'Last name',
                hintText: 'Last name',
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter your last name'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              CustomTextField(
                controller: _phone,
                label: 'Phone',
                hintText: 'Optional',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: AppSpacing.md),
              CustomTextField(
                controller: _email,
                label: 'Email',
                readOnly: true,
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                text: 'Save changes',
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
