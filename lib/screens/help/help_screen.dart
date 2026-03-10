import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../services/auth_provider.dart';
import '../../widgets/kati_card.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: KatiColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Help & Support',
                style: TextStyle(
                  color: KatiColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'How can we help you today?',
                style: TextStyle(
                  color: KatiColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 28),

              // Profile Card
              KatiCard(
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [KatiColors.primary, KatiColors.primaryDark],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Text(
                          (auth.user?.firstName.isNotEmpty == true
                                  ? auth.user!.firstName[0]
                                  : 'U')
                              .toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            auth.user?.fullName ?? 'User',
                            style: const TextStyle(
                              color: KatiColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            auth.user?.email ?? '',
                            style: const TextStyle(
                              color: KatiColors.textMuted,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: KatiColors.primary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              (auth.user?.role ?? 'freelancer').toUpperCase(),
                              style: const TextStyle(
                                color: KatiColors.primary,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined,
                          color: KatiColors.textMuted),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // FAQ Section
              const Text(
                'FAQ',
                style: TextStyle(
                  color: KatiColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              _FaqItem(
                question: 'How do I initiate a payment?',
                answer:
                    'Go to the Payments tab, enter the amount, add an optional description and payer email, then tap "Initiate Payment". You\'ll receive a checkout URL to share.',
              ),
              _FaqItem(
                question: 'How do payment links work?',
                answer:
                    'Payment links allow you to create a shareable link that anyone can use to pay you. You can also generate QR codes for in-person payments.',
              ),
              _FaqItem(
                question: 'Which payment methods are supported?',
                answer:
                    'KATI supports bank transfers, mobile money (Telebirr, M-Pesa), and card payments through our Chapa integration.',
              ),
              _FaqItem(
                question: 'How long do transactions take?',
                answer:
                    'Most transactions are processed within a few seconds. Bank transfers may take up to 24 hours depending on the bank.',
              ),
              _FaqItem(
                question: 'Is my money safe?',
                answer:
                    'Yes! All transactions are encrypted and verified through our secure payment gateway. We use industry-standard security protocols.',
              ),
              const SizedBox(height: 28),

              // Support options
              const Text(
                'Contact Support',
                style: TextStyle(
                  color: KatiColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              _SupportOption(
                icon: Icons.email_outlined,
                title: 'Email Support',
                subtitle: 'support@kati.app',
                color: KatiColors.primary,
              ),
              const SizedBox(height: 12),
              _SupportOption(
                icon: Icons.chat_bubble_outline,
                title: 'Live Chat',
                subtitle: 'Available 24/7',
                color: KatiColors.accent,
              ),
              const SizedBox(height: 12),
              _SupportOption(
                icon: Icons.phone_outlined,
                title: 'Call Us',
                subtitle: '+251 911 000 000',
                color: KatiColors.info,
              ),
              const SizedBox(height: 32),

              // Logout button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await auth.logout();
                    if (context.mounted) {
                      Navigator.pushReplacementNamed(context, '/login');
                    }
                  },
                  icon: const Icon(Icons.logout, color: KatiColors.error),
                  label: const Text(
                    'Log Out',
                    style: TextStyle(
                      color: KatiColors.error,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: KatiColors.error.withValues(alpha: 0.3),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaqItem extends StatefulWidget {
  final String question;
  final String answer;

  const _FaqItem({
    required this.question,
    required this.answer,
  });

  @override
  State<_FaqItem> createState() => _FaqItemState();
}

class _FaqItemState extends State<_FaqItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: KatiColors.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: KatiColors.cardBorder),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(
            widget.question,
            style: const TextStyle(
              color: KatiColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          iconColor: KatiColors.primary,
          collapsedIconColor: KatiColors.textMuted,
          onExpansionChanged: (expanded) =>
              setState(() => _isExpanded = expanded),
          trailing: Icon(
            _isExpanded ? Icons.remove_circle_outline : Icons.add_circle_outline,
            color: _isExpanded ? KatiColors.primary : KatiColors.textMuted,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                widget.answer,
                style: const TextStyle(
                  color: KatiColors.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _SupportOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return KatiCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: KatiColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: KatiColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios,
              color: KatiColors.textMuted, size: 16),
        ],
      ),
    );
  }
}
