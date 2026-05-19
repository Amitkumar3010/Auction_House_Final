import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/auction_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';

class SubmitCommissionScreen extends StatefulWidget {
  const SubmitCommissionScreen({super.key});

  @override
  State<SubmitCommissionScreen> createState() => _SubmitCommissionScreenState();
}

class _SubmitCommissionScreenState extends State<SubmitCommissionScreen> {
  final _amountCtrl = TextEditingController();
  File? _proofFile;

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (file != null) setState(() => _proofFile = File(file.path));
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amountCtrl.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount'), backgroundColor: AppColors.error),
      );
      return;
    }
    if (_proofFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please attach payment proof'), backgroundColor: AppColors.error),
      );
      return;
    }
    final prov = context.read<AuctionProvider>();
    final success = await prov.submitCommissionProof(_proofFile!, amount);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Commission proof submitted!'), backgroundColor: AppColors.success),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(prov.error ?? 'Submission failed'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final prov = context.watch<AuctionProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Submit Commission Proof')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEBEAFF), Color(0xFFF4F4FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Info Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Unpaid Commission', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                          Text(
                            'Rs.${auth.user?.unpaidCommission.toStringAsFixed(0) ?? 0}',
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.accent),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.07), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Payment Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Amount Paid (Rs.)',
                      controller: _amountCtrl,
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.currency_rupee, color: AppColors.primary),
                    ),
                    const SizedBox(height: 20),
                    const Text('Payment Proof', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _pickFile,
                      child: Container(
                        height: 160,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 2, style: BorderStyle.solid),
                        ),
                        child: _proofFile != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(_proofFile!, fit: BoxFit.cover),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(Icons.upload_file, size: 48, color: AppColors.primary),
                                  SizedBox(height: 8),
                                  Text('Tap to upload payment screenshot', style: TextStyle(color: AppColors.textMedium)),
                                  Text('(Bank transfer / UPI / PayPal)', style: TextStyle(fontSize: 12, color: AppColors.textLight)),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    GradientButton(label: 'Submit Proof', onPressed: _submit, isLoading: prov.isLoading),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              // Payment Info
              if (auth.user?.paymentMethods != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Your Payment Methods', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 14)),
                      const SizedBox(height: 10),
                      if (auth.user!.paymentMethods!.bankTransfer != null) ...[
                        const Text('Bank Transfer', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        InfoRow(label: 'Bank', value: auth.user!.paymentMethods!.bankTransfer!.bankName ?? '-'),
                        InfoRow(label: 'Account', value: auth.user!.paymentMethods!.bankTransfer!.bankAccountNumber ?? '-'),
                        InfoRow(label: 'Name', value: auth.user!.paymentMethods!.bankTransfer!.bankAccountName ?? '-'),
                        const Divider(),
                      ],
                      if (auth.user!.paymentMethods!.upiId != null)
                        InfoRow(label: 'UPI ID', value: auth.user!.paymentMethods!.upiId!),
                      if (auth.user!.paymentMethods!.paypalId != null)
                        InfoRow(label: 'PayPal', value: auth.user!.paymentMethods!.paypalId!),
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
