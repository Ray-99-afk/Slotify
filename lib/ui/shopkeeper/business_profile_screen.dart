import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';

class BusinessProfileScreen extends StatefulWidget {
  const BusinessProfileScreen({super.key});

  @override
  State<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends State<BusinessProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Fresh Cuts Barbershop');
  final _addressController = TextEditingController(text: '123 Main Street');
  final _descriptionController = TextEditingController(
    text: 'Premium cuts and styling.',
  );

  String _selectedCategory = 'Salon';
  final List<String> _categories = [
    'Salon',
    'Barbershop',
    'Spa',
    'Clinic',
    'Gym',
    'Therapy',
    'Other',
  ];

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Business profile updated successfully!'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Shop Details'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saveProfile,
            child: const Text(
              'SAVE',
              style: TextStyle(
                color: Color(0xFF10B981),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topLeft,
            radius: 1.5,
            colors: [
              Theme.of(context).colorScheme.surface,
              Theme.of(context).scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Stack(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: const Color(0xFF171717),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white10),
                            image: const DecorationImage(
                              image: NetworkImage(
                                'https://picsum.photos/seed/myshop/200/200',
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt, size: 20),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildGlassTextField(
                    'Business Name *',
                    'e.g. Fresh Cuts Barbershop',
                    controller: _nameController,
                    isRequired: true,
                  ),
                  const SizedBox(height: 16),
                  _buildGlassDropdown('Category'),
                  const SizedBox(height: 16),
                  _buildGlassTextField(
                    'Description',
                    'Tell customers about your business...',
                    controller: _descriptionController,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  _buildGlassTextField(
                    'Address *',
                    'Full street address',
                    controller: _addressController,
                    isRequired: true,
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Operating Hours',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildHoursRow('Monday', '09:00 AM - 05:00 PM', true),
                  _buildHoursRow('Tuesday', '09:00 AM - 05:00 PM', true),
                  _buildHoursRow('Wednesday', '09:00 AM - 05:00 PM', true),
                  _buildHoursRow('Thursday', '09:00 AM - 08:00 PM', true),
                  _buildHoursRow('Friday', '09:00 AM - 08:00 PM', true),
                  _buildHoursRow('Saturday', '10:00 AM - 04:00 PM', true),
                  _buildHoursRow('Sunday', 'Closed', false),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.logout, size: 20),
                      label: const Text(
                        'LOG OUT',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(color: Colors.redAccent),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        final authService = Provider.of<AuthService>(
                          context,
                          listen: false,
                        );
                        await authService.signOut();
                        if (!mounted) return;
                        context.go('/welcome');
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassTextField(
    String label,
    String hint, {
    int maxLines = 1,
    TextEditingController? controller,
    bool isRequired = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
            child: TextFormField(
              controller: controller,
              maxLines: maxLines,
              validator: (value) {
                if (isRequired && (value == null || value.trim().isEmpty)) {
                  return 'This field is required';
                }
                return null;
              },
              style: TextStyle(),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface
                      .withOpacity(0.3),
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.onSurface
                    .withOpacity(0.05),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.onSurface
                        .withOpacity(0.1),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF10B981),
                    width: 2,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Colors.redAccent,
                    width: 1,
                  ),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Colors.redAccent,
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGlassDropdown(String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 14)),
        SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
            child: DropdownButtonFormField<String>(
              value: _selectedCategory,
              dropdownColor: Theme.of(context)
                  .colorScheme
                  .surface, // Matches background
              icon: Icon(Icons.arrow_drop_down),
              style: TextStyle(),
              decoration: InputDecoration(
                filled: true,
                fillColor: Theme.of(context).colorScheme.onSurface
                    .withOpacity(0.05),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.onSurface
                        .withOpacity(0.1),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF10B981),
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
              items: _categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category, style: const TextStyle()),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedCategory = val;
                  });
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHoursRow(String day, String hours, bool isOpen) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              day,
              style: TextStyle(
                color: isOpen ? Colors.white : Colors.white38,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            hours,
            style: TextStyle(
              color: isOpen
                  ? Theme.of(context).colorScheme.onSurface.withOpacity(0.7)
                  : Colors.white38,
            ),
          ),
          Switch(
            value: isOpen,
            onChanged: (val) {},
            activeColor: const Color(0xFF10B981),
          ),
        ],
      ),
    );
  }
}
