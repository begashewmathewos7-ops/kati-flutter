import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../services/auth_provider.dart';
import '../../widgets/kati_card.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _payerEmailController = TextEditingController();
  String _selectedCurrency = 'ETB';
  bool _isLoading = false;
  String? _checkoutUrl;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _payerEmailController.dispose();
    super.dispose();
  }

  Future<void> _initiatePayment() async {
    if (_amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter an amount'),
          backgroundColor: KatiColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final response = await auth.apiService.initiatePayment(
      amount: double.parse(_amountController.text),
      currency: _selectedCurrency,
      description: _descriptionController.text.isNotEmpty
          ? _descriptionController.text
          : null,
      payerEmail: _payerEmailController.text.isNotEmpty
          ? _payerEmailController.text
          : null,
    );

    setState(() => _isLoading = false);

    if (response.success && response.data != null && mounted) {
      setState(() {
        _checkoutUrl = response.data!['checkoutUrl'];
      });
      _showSuccessDialog(
        response.data!['txRef'] ?? '',
        response.data!['checkoutUrl'] ?? '',
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.message ?? 'Payment initiation failed'),
          backgroundColor: KatiColors.error,
        ),
      );
    }
  }

  void _showSuccessDialog(String txRef, String checkoutUrl) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: KatiColors.cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: KatiColors.success.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.check_circle,
                color: KatiColors.success,
                size: 36,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Payment Initiated!',
              style: TextStyle(
                color: KatiColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'TX: $txRef',
              style: const TextStyle(
                color: KatiColors.textMuted,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              'Your payment has been initiated successfully. Share the checkout link with the payer.',
              style: TextStyle(
                color: KatiColors.textSecondary,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _amountController.clear();
                  _descriptionController.clear();
                  _payerEmailController.clear();
                  setState(() => _checkoutUrl = null);
                },
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KatiColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Payments',
                style: TextStyle(
                  color: KatiColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Initiate and manage your payments',
                style: TextStyle(
                  color: KatiColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 28),

              // Payment methods
              const Text(
                'Payment Methods',
                style: TextStyle(
                  color: KatiColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _PaymentMethodCard(
                    icon: Icons.account_balance,
                    label: 'Bank Transfer',
                    isSelected: true,
                  ),
                  const SizedBox(width: 12),
                  _PaymentMethodCard(
                    icon: Icons.phone_android,
                    label: 'Mobile Money',
                    isSelected: false,
                  ),
                  const SizedBox(width: 12),
                  _PaymentMethodCard(
                    icon: Icons.credit_card,
                    label: 'Card',
                    isSelected: false,
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Initiate Payment Form
              const Text(
                'Initiate Payment',
                style: TextStyle(
                  color: KatiColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              KatiCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(
                              color: KatiColors.textPrimary,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                            decoration: const InputDecoration(
                              hintText: '0.00',
                              hintStyle: TextStyle(
                                color: KatiColors.textMuted,
                                fontSize: 24,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: KatiColors.backgroundLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: KatiColors.cardBorder),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedCurrency,
                              dropdownColor: KatiColors.cardDark,
                              style: const TextStyle(
                                color: KatiColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              items: ['ETB', 'USD', 'EUR', 'GBP']
                                  .map((c) => DropdownMenuItem(
                                        value: c,
                                        child: Text(c),
                                      ))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _selectedCurrency = v);
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: KatiColors.cardBorder, height: 24),
                    TextField(
                      controller: _descriptionController,
                      style: const TextStyle(color: KatiColors.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'Description (optional)',
                        prefixIcon: Icon(Icons.description_outlined,
                            color: KatiColors.textMuted),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const Divider(color: KatiColors.cardBorder, height: 24),
                    TextField(
                      controller: _payerEmailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(color: KatiColors.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'Payer email (optional)',
                        prefixIcon: Icon(Icons.email_outlined,
                            color: KatiColors.textMuted),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _initiatePayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KatiColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Initiate Payment',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              if (_checkoutUrl != null) ...[
                const SizedBox(height: 16),
                KatiCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Checkout URL',
                        style: TextStyle(
                          color: KatiColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _checkoutUrl!,
                        style: const TextStyle(
                          color: KatiColors.primary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;

  const _PaymentMethodCard({
    required this.icon,
    required this.label,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? KatiColors.primary.withValues(alpha: 0.12)
              : KatiColors.cardDark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? KatiColors.primary : KatiColors.cardBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? KatiColors.primary : KatiColors.textMuted,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? KatiColors.primary
                    : KatiColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
