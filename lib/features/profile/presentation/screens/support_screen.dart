import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/links/website_links.dart';
import '../widgets/profile_screen_header.dart';

/// Support & Help Center: how to reach the Campus Update team, answers to
/// common questions, and the terms and privacy policy.
class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  void _showEmailModal(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.neutral200,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Send an Email',
                  style: TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.neutral900,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Questions, problems or feedback? Email the Campus Update team.',
                  style: TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 13.5,
                    color: AppColors.neutral500,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                _ContactActionTile(
                  title: 'Campus Update Support',
                  subtitle: WebsiteLinks.supportEmail,
                  icon: Icons.mail_outline_rounded,
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    Navigator.pop(ctx);
                    if (await WebsiteLinks.emailSupport()) return;
                    // No mail app on the phone: give them the address instead.
                    await Clipboard.setData(
                      const ClipboardData(text: WebsiteLinks.supportEmail),
                    );
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Email address copied to clipboard'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFaqModal(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: ListView(
                controller: scrollController,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.neutral200,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Frequently Asked Questions',
                    style: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.neutral900,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _FaqTile(
                    question: 'How do I update my profile details?',
                    answer:
                        'Go to your Profile tab and tap the "Edit" button below your profile card. You can edit your name, department, faculty, and academic level.',
                  ),
                  _FaqTile(
                    question: 'How do I change my account password?',
                    answer:
                        'Navigate to Settings > Change Password, enter your current password, and satisfy all security criteria for your new password.',
                  ),
                  _FaqTile(
                    question: 'How does personalized feed work?',
                    answer:
                        'Your feed is curated according to your school, faculty, and selected preferences. You can switch between Personalized and All Campus News in Preferences.',
                  ),
                  const _FaqTile(
                    question: 'How do I report an issue with the app?',
                    answer:
                        'Email us at ${WebsiteLinks.supportEmail}, or tap Send an Email on this screen.',
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const ProfileScreenHeader(title: 'Support'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutter,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SupportOptionCard(
                      title: 'Send an Email',
                      iconWidget: const Icon(
                        Icons.mail_outline_rounded,
                        size: 18,
                        color: AppColors.neutral700,
                      ),
                      onTap: () => _showEmailModal(context),
                    ),
                    const SizedBox(height: 12),
                    _SupportOptionCard(
                      title: 'Frequently Asked Questions',
                      iconWidget: const Icon(
                        Icons.help_outline_rounded,
                        size: 18,
                        color: AppColors.neutral700,
                      ),
                      onTap: () => _showFaqModal(context),
                    ),
                    const SizedBox(height: 12),
                    _SupportOptionCard(
                      title: 'Visit our website',
                      iconWidget: const Icon(
                        Icons.language_rounded,
                        size: 18,
                        color: AppColors.neutral700,
                      ),
                      onTap: () => WebsiteLinks.open(WebsiteLinks.home),
                    ),
                    const SizedBox(height: 12),
                    _SupportOptionCard(
                      title: 'Terms of Service',
                      iconWidget: const Icon(
                        Icons.description_outlined,
                        size: 18,
                        color: AppColors.neutral700,
                      ),
                      onTap: () => WebsiteLinks.open(WebsiteLinks.terms),
                    ),
                    const SizedBox(height: 12),
                    _SupportOptionCard(
                      title: 'Privacy Policy',
                      iconWidget: const Icon(
                        Icons.privacy_tip_outlined,
                        size: 18,
                        color: AppColors.neutral700,
                      ),
                      onTap: () => WebsiteLinks.open(WebsiteLinks.privacy),
                    ),
                    const SizedBox(height: 24),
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

/// An individual support option card matching the design.
class _SupportOptionCard extends StatelessWidget {
  const _SupportOptionCard({
    required this.title,
    required this.iconWidget,
    required this.onTap,
  });

  final String title;
  final Widget iconWidget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neutral100, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.indigoSplash,
          highlightColor: AppColors.indigoHighlight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Leading 38x38 circle avatar with subtle border
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: AppColors.neutral200, width: 1),
                  ),
                  child: Center(child: iconWidget),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.neutral800,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.neutral800,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Action tile used inside the bottom sheets
class _ContactActionTile extends StatelessWidget {
  const _ContactActionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(icon, color: AppColors.indigo, size: 24),
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.neutral900,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 13,
            color: AppColors.neutral600,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_outward_rounded,
          size: 18,
          color: AppColors.neutral400,
        ),
      ),
    );
  }
}

/// Expandable FAQ tile inside the FAQ modal
class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          title: Text(
            question,
            style: const TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.neutral900,
            ),
          ),
          children: [
            Text(
              answer,
              style: const TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 13,
                color: AppColors.neutral600,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
