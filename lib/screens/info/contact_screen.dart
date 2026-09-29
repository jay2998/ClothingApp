import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/validators.dart';
import '../../providers/cms_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';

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
    final info = cms.contactInfo;
    final faqs = cms.contactFaqs;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text('Contact Us', style: AppTypography.headingMedium),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.accentGold,
        backgroundColor: Colors.white,
        onRefresh: () => cms.loadCmsData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Get in Touch', style: AppTypography.displayMedium.copyWith(fontSize: 26)),
              const SizedBox(height: 8),
              Text(
                'Have questions regarding a fragrance, shipping timeline, or custom order? Our customer concierge is here to assist.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: 24),

              // Dynamic Store Details Cards from CMS
              _contactCard(Icons.email_outlined, 'Email Us', info.email, 'We reply within 24 hours'),
              const SizedBox(height: 10),
              _contactCard(Icons.phone_outlined, 'Call Us', info.phone, info.hours),
              const SizedBox(height: 10),
              _contactCard(Icons.location_on_outlined, 'Visit Boutique', info.address, 'By appointment only'),

              const SizedBox(height: 32),

              // Dynamic FAQs Section from CMS
              if (faqs.isNotEmpty) ...[
                Text('Frequently Asked Questions', style: AppTypography.headingLarge),
                const SizedBox(height: 12),
                ...faqs.map((faq) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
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
                const SizedBox(height: 32),
              ],

              // Contact Form
              Text('Send an Inquiry', style: AppTypography.headingLarge),
              const SizedBox(height: 16),

              if (_isSent)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.successBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, color: AppColors.success, size: 36),
                      const SizedBox(height: 10),
                      Text('Message Received!', style: AppTypography.headingSmall),
                      const SizedBox(height: 6),
                      Text(
                        'Thank you for reaching out. A customer support representative from Velour will contact you shortly.',
                        style: AppTypography.bodyMedium,
                        textAlign: TextAlign.center,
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
                        const SizedBox(height: 12),
                      ],
                      CustomTextField(
                        controller: _nameController,
                        label: 'Your Name',
                        hintText: 'Zeeshan Tahir',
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
                        hintText: 'Order inquiry, fragrance recommendation...',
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
                      const SizedBox(height: 24),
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

  Widget _contactCard(IconData icon, String title, String value, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted)),
                const SizedBox(height: 2),
                Text(value, style: AppTypography.headingSmall.copyWith(fontSize: 14)),
                Text(subtitle, style: AppTypography.bodySmall.copyWith(fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
