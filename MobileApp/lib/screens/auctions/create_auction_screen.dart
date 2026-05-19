import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/auction_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';

class CreateAuctionScreen extends StatefulWidget {
  const CreateAuctionScreen({super.key});

  @override
  State<CreateAuctionScreen> createState() => _CreateAuctionScreenState();
}

class _CreateAuctionScreenState extends State<CreateAuctionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _startBidCtrl = TextEditingController();
  final _startTimeCtrl = TextEditingController();
  final _endTimeCtrl = TextEditingController();

  String? _category;
  String? _condition;
  File? _image;
  DateTime? _startTime;
  DateTime? _endTime;

  @override
  void dispose() {
    _titleCtrl.dispose(); _descCtrl.dispose();
    _startBidCtrl.dispose(); _startTimeCtrl.dispose(); _endTimeCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file != null) setState(() => _image = File(file.path));
  }

  Future<void> _pickDateTime(bool isStart) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(hours: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (time == null) return;
    final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() {
      if (isStart) {
        _startTime = dt;
        _startTimeCtrl.text = DateFormat('dd MMM yyyy, hh:mm a').format(dt);
      } else {
        _endTime = dt;
        _endTimeCtrl.text = DateFormat('dd MMM yyyy, hh:mm a').format(dt);
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an image'), backgroundColor: AppColors.error),
      );
      return;
    }
    if (_startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select start and end times'), backgroundColor: AppColors.error),
      );
      return;
    }
    final data = {
      'title': _titleCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'category': _category,
      'condition': _condition,
      'startingBid': _startBidCtrl.text.trim(),
      'startTime': _startTime!.toIso8601String(),
      'endTime': _endTime!.toIso8601String(),
    };
    final prov = context.read<AuctionProvider>();
    final success = await prov.createAuction(data, _image);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Auction created successfully!'), backgroundColor: AppColors.success),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(prov.error ?? 'Failed to create auction'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AuctionProvider>();
    final auth = context.watch<AuthProvider>();

    if (!auth.isAuthenticated || auth.user?.role != 'Auctioneer') {
      return Scaffold(
        appBar: AppBar(title: const Text('Create Auction')),
        body: const Center(child: Text('Only Auctioneers can create auctions.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Create Auction')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEBEAFF), Color(0xFFDAD8FF), Color(0xFFC6C4FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Picker
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFD3D4FF), width: 2),
                      ),
                      child: _image != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.file(_image!, fit: BoxFit.cover),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.add_photo_alternate_outlined, size: 52, color: AppColors.primary),
                                SizedBox(height: 8),
                                Text('Tap to add auction image', style: TextStyle(color: AppColors.textMedium, fontWeight: FontWeight.w500)),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  _card(children: [
                    _sectionTitle('Auction Details'),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Title',
                      controller: _titleCtrl,
                      prefixIcon: const Icon(Icons.title, color: AppColors.primary),
                      validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      label: 'Description',
                      controller: _descCtrl,
                      maxLines: 4,
                      prefixIcon: const Icon(Icons.description_outlined, color: AppColors.primary),
                      validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      label: 'Starting Bid (Rs.)',
                      controller: _startBidCtrl,
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.currency_rupee, color: AppColors.primary),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (double.tryParse(v) == null) return 'Enter valid amount';
                        return null;
                      },
                    ),
                  ]),

                  const SizedBox(height: 16),

                  _card(children: [
                    _sectionTitle('Category & Condition'),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _category,
                      hint: const Text('Select Category'),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.category_outlined, color: AppColors.primary),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFD3D4FF))),
                      ),
                      items: auctionCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) => setState(() => _category = v),
                      validator: (v) => v == null ? 'Select a category' : null,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: _condition,
                      hint: const Text('Select Condition'),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.info_outline, color: AppColors.primary),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFD3D4FF))),
                      ),
                      items: auctionConditions.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) => setState(() => _condition = v),
                      validator: (v) => v == null ? 'Select condition' : null,
                    ),
                  ]),

                  const SizedBox(height: 16),

                  _card(children: [
                    _sectionTitle('Schedule'),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Start Time',
                      controller: _startTimeCtrl,
                      readOnly: true,
                      onTap: () => _pickDateTime(true),
                      prefixIcon: const Icon(Icons.schedule, color: AppColors.primary),
                      suffixIcon: const Icon(Icons.calendar_today_outlined, color: AppColors.primary),
                      validator: (v) => v == null || v.isEmpty ? 'Select start time' : null,
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      label: 'End Time',
                      controller: _endTimeCtrl,
                      readOnly: true,
                      onTap: () => _pickDateTime(false),
                      prefixIcon: const Icon(Icons.timer_off_outlined, color: AppColors.primary),
                      suffixIcon: const Icon(Icons.calendar_today_outlined, color: AppColors.primary),
                      validator: (v) => v == null || v.isEmpty ? 'Select end time' : null,
                    ),
                  ]),

                  const SizedBox(height: 24),
                  GradientButton(label: 'Create Auction', onPressed: _submit, isLoading: prov.isLoading),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card({required List<Widget> children}) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.07), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );

  Widget _sectionTitle(String title) => Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
      );
}
