import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _bankNumCtrl = TextEditingController();
  final _bankNameCtrl = TextEditingController();
  final _bankHolderCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();
  final _paypalCtrl = TextEditingController();

  String _role = 'Bidder';
  bool _obscurePassword = true;
  File? _profileImage;

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose(); _phoneCtrl.dispose();
    _addressCtrl.dispose(); _passwordCtrl.dispose(); _bankNumCtrl.dispose();
    _bankNameCtrl.dispose(); _bankHolderCtrl.dispose(); _upiCtrl.dispose();
    _paypalCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file != null) setState(() => _profileImage = File(file.path));
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    final data = {
      'userName': _nameCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
      'password': _passwordCtrl.text,
      'role': _role,
      if (_role == 'Auctioneer') ...{
        'bankAccountNumber': _bankNumCtrl.text.trim(),
        'bankAccountName': _bankHolderCtrl.text.trim(),
        'bankName': _bankNameCtrl.text.trim(),
        'upiId': _upiCtrl.text.trim(),
        'paypalId': _paypalCtrl.text.trim(),
      }
    };
    final auth = context.read<AuthProvider>();
    final success = await auth.register(data, _profileImage);
    if (!mounted) return;
    if (success) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? 'Registration failed'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEBEAFF), Color(0xFFE6E4FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 60, height: 60,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.gavel, color: Colors.white, size: 32),
                        ),
                        const SizedBox(height: 10),
                        const Text('Create Account', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.primary)),
                        const Text('Join the bidding community', style: TextStyle(color: AppColors.textMedium, fontSize: 13)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Profile Image
                  Center(
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: CircleAvatar(
                        radius: 48,
                        backgroundColor: AppColors.primaryLight,
                        backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                        child: _profileImage == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(Icons.camera_alt, color: AppColors.primary, size: 28),
                                  SizedBox(height: 4),
                                  Text('Photo', style: TextStyle(color: AppColors.primary, fontSize: 11)),
                                ],
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  _sectionHeader('Personal Details'),
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Full Name', controller: _nameCtrl, prefixIcon: const Icon(Icons.person_outline, color: AppColors.primary),
                      validator: (v) => v == null || v.isEmpty ? 'Required' : null),
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Email', controller: _emailCtrl, keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(Icons.email_outlined, color: AppColors.primary),
                      validator: (v) => v == null || !v.contains('@') ? 'Enter valid email' : null),
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Phone (10 digits)', controller: _phoneCtrl, keyboardType: TextInputType.phone,
                      prefixIcon: const Icon(Icons.phone_outlined, color: AppColors.primary),
                      validator: (v) => v == null || v.length != 10 ? 'Enter 10-digit phone' : null),
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Address', controller: _addressCtrl, prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.primary)),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Password', controller: _passwordCtrl, obscureText: _obscurePassword,
                    prefixIcon: const Icon(Icons.lock_outline, color: AppColors.primary),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: AppColors.textMedium),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                    validator: (v) => v == null || v.length < 8 ? 'Min 8 characters' : null,
                  ),
                  const SizedBox(height: 16),

                  // Role Selection
                  _sectionHeader('Select Role'),
                  const SizedBox(height: 8),
                  Row(
                    children: userRoles.map((role) {
                      final selected = _role == role;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _role = role),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: selected ? AppColors.primary : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: selected ? AppColors.primary : const Color(0xFFD3D4FF)),
                            ),
                            child: Text(
                              role,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: selected ? Colors.white : AppColors.textMedium,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  // Auctioneer Payment Details
                  if (_role == 'Auctioneer') ...[
                    const SizedBox(height: 20),
                    _sectionHeader('Payment Details'),
                    const SizedBox(height: 12),
                    CustomTextField(label: 'Bank Account Number', controller: _bankNumCtrl, keyboardType: TextInputType.number,
                        prefixIcon: const Icon(Icons.account_balance_outlined, color: AppColors.primary)),
                    const SizedBox(height: 12),
                    CustomTextField(label: 'Account Holder Name', controller: _bankHolderCtrl,
                        prefixIcon: const Icon(Icons.person_outline, color: AppColors.primary)),
                    const SizedBox(height: 12),
                    CustomTextField(label: 'Bank Name', controller: _bankNameCtrl,
                        prefixIcon: const Icon(Icons.business_outlined, color: AppColors.primary)),
                    const SizedBox(height: 12),
                    CustomTextField(label: 'UPI ID (optional)', controller: _upiCtrl,
                        prefixIcon: const Icon(Icons.payment_outlined, color: AppColors.primary)),
                    const SizedBox(height: 12),
                    CustomTextField(label: 'PayPal ID (optional)', controller: _paypalCtrl,
                        prefixIcon: const Icon(Icons.paypal_outlined, color: AppColors.primary)),
                  ],

                  const SizedBox(height: 28),
                  GradientButton(label: 'Create Account', onPressed: _handleRegister, isLoading: auth.isLoading),
                  const SizedBox(height: 16),
                  Center(
                    child: GestureDetector(
                      onTap: () => Navigator.pushReplacementNamed(context, '/login'),
                      child: RichText(
                        text: const TextSpan(
                          text: 'Already have an account? ',
                          style: TextStyle(color: AppColors.textMedium, fontSize: 13),
                          children: [TextSpan(text: 'Login', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700))],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.primary));
  }
}
