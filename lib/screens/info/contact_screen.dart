import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../widgets/common/stitch_divider.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/validators.dart';
import '../../providers/cms_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/almino_app_bar.dart';
import '../../widgets/common/app_refresh_indicator.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  bool _isSending = false;
  bool _isSent = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSending = true;
      _errorMessage = null;
    });

    try {
      await ApiClient().post(
        ApiEndpoints.contact,
        data: {
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'subject': _subjectController.text.trim(),
          'message': _messageController.text.trim(),
        },
      );

      setState(() {
        _isSending = false;
        _isSent = true;
      });
    } catch (_) {
      setState(() {
        _isSending = false;
        _errorMessage = 'Could not send message. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cms = Provider.of<CmsProvider>(context);
    final faqs = cms.contactFaqs;

    // Contact details are only shown when the CMS actually sent them. The
    // model's placeholders (an address, a support inbox, opening hours) would
    // otherwise be presented as though the store had published them, so the
    // raw section is what decides whether each card appears at all.
    final section = cms.getSectionContent('contact', 'info');
    final details = <Widget>[
      if (_providedText(section, 'email').isNotEmpty)
        _contactCard(
          icon: Icons.email_outlined,
          title: 'Email Us',
          value: _providedText(section, 'email'),
        ),
      if (_providedText(section, 'phone').isNotEmpty)
        _contactCard(
          icon: Icons.phone_outlined,
          title: 'Call Us',
          value: _providedText(section, 'phone'),
          subtitle: _providedText(section, 'hours'),
        ),
      if (_providedText(section, 'address').isNotEmpty)
        _contactCard(
          icon: Icons.location_on_outlined,
          title: 'Visit Boutique',
          value: _providedText(section, 'address'),
        ),
    ];

    // Cards with a gap between them, so the list can be dropped in whole.
    final cards = <Widget>[
      for (var i = 0; i < details.length; i++) ...[
        if (i > 0) const SizedBox(height: 10),
        details[i],
      ],
    ];

    return Scaffold(
      backgroundColor: AppColors.linen,
      appBar: const AlminaAppBar(
        showLogo: false,
        showBackButton: true,
        titleText: 'Contact Us',
      ),
      body: AppRefreshIndicator(
        color: AppColors.terracotta,
        backgroundColor: AppColors.linen,
        onRefresh: () => cms.loadCmsData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GET IN TOUCH',
                style: AppTypography.overline.copyWith(
                  color: AppColors.accentGoldDark,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Get in Touch',
                style: AppTypography.displayMedium.copyWith(fontSize: 26),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Have a question about sizing, a shipment, or a custom order? Our customer concierge is here to assist.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),

              // Store details, only for what the CMS provided. With nothing published the
              // block disappears entirely rather than inventing an inbox.
              if (cards.isNotEmpty) ...[
                ...cards,
                const SizedBox(height: AppSpacing.xl),
              ],

              // Dynamic FAQs Section from CMS
              if (faqs.isNotEmpty) ...[
                Text('Frequently Asked Questions', style: AppTypography.titleLarge),
                const SizedBox(height: AppSpacing.md),
                  ...faqs.map((faq) {
                   return Container(
                     margin: const EdgeInsets.only(bottom: 8),
                     decoration: BoxDecoration(
                       color: AppColors.surface,
                       borderRadius: BorderRadius.circular(AppRadius.md),
                       border: Border.all(color: AppColors.borderLight),
                       boxShadow: [
                         BoxShadow(
                           color: Colors.black.withValues(alpha: 0.05),
                           blurRadius: 8,
                           offset: const Offset(0, 3),
                         ),
                       ],
                     ),
                     clipBehavior: Clip.antiAlias,
                    child: ExpansionTile(
                      shape: const Border(),
                      title: Text(
                        faq.question,
                        style: AppTypography.headingSmall.copyWith(fontSize: 14),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Text(
                            faq.answer,
                            style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: AppSpacing.xl),
              ],
              const StitchDivider(),
              const SizedBox(height: AppSpacing.lg),

              // Contact Form
              Text('Send an Inquiry', style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.md),

              if (_isSent)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.successBg,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.check_circle_outline_rounded, color: AppColors.success, size: 36),
                      const SizedBox(height: 10),
                      Text('Message Received!', style: AppTypography.titleSmall),
                      const SizedBox(height: 6),
                      Text(
                        'Thank you for reaching out. A customer support representative from Almina Clothing will contact you shortly.',
                        style: AppTypography.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      SecondaryButton(
                        text: 'Send another message',
                        isExpanded: false,
                        height: 44,
                        onPressed: () {
                          setState(() {
                            _isSent = false;
                            _messageController.clear();
                          });
                        },
                      ),
                    ],
                  ),
                )
              else
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      if (_errorMessage != null) ...[
                        Text(_errorMessage!, style: AppTypography.bodySmall.copyWith(color: AppColors.error)),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      CustomTextField(
                        controller: _nameController,
                        label: 'Your Name',
                        hintText: 'Full name',
                        validator: (v) => Validators.validateRequired(v, 'Name'),
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _emailController,
                        label: 'Email Address',
                        hintText: 'name@example.com',
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.validateEmail,
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _subjectController,
                        label: 'Subject',
                        hintText: 'Order inquiry, size help, styling advice...',
                        validator: (v) => Validators.validateRequired(v, 'Subject'),
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _messageController,
                        label: 'Message',
                        hintText: 'Write your message here...',
                        maxLines: 4,
                        validator: (v) => Validators.validateRequired(v, 'Message'),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      CustomButton(
                        text: 'Send Message',
                        isLoading: _isSending,
                        onPressed: _handleSubmit,
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  /// The value for [key], but only when the CMS actually sent a non-empty one.
  ///
  /// These details arrive on models that substitute their own placeholders for
  /// missing fields, so a value is only real if it is present in the raw
  /// section payload.
  static String _providedText(Map<String, dynamic>? section, String key) {
    final value = section?[key];
    if (value is! String) return '';
    return value.trim();
  }

  Widget _contactCard({
    required IconData icon,
    required String title,
    required String value,
    String subtitle = '',
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.large,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadius.md),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, size: 20, color: AppColors.accentGoldDark),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted)),
                const SizedBox(height: 2),
                Text(value, style: AppTypography.headingSmall.copyWith(fontSize: 14)),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(fontSize: 11),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

