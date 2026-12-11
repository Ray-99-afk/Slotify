import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../services/auth_service.dart';
import '../../services/shop_service.dart';
import '../../services/settings_service.dart';
import '../../models/shop_model.dart';
import '../../models/service_model.dart';
import 'package:uuid/uuid.dart';

class ShopSetupWizardScreen extends StatefulWidget {
  const ShopSetupWizardScreen({super.key});

  @override
  State<ShopSetupWizardScreen> createState() => _ShopSetupWizardScreenState();
}

class _ShopSetupWizardScreenState extends State<ShopSetupWizardScreen> {
  int _currentStep = 0;
  bool _isLoading = false;

  // Shop Details
  final _shopNameController = TextEditingController();
  final _shopDescController = TextEditingController();
  final _shopAddressController = TextEditingController();
  String _selectedCategory = 'Salon / Barbershop';
  final List<String> _categories = [
    'Salon / Barbershop',
    'Spa & Wellness',
    'Car Wash',
    'Clinic',
    'Pet Grooming',
    'Other'
  ];

  // Service Details
  final _serviceNameController = TextEditingController();
  final _serviceDescController = TextEditingController();
  final _servicePriceController = TextEditingController();
  final _serviceDurationController = TextEditingController();

  final _formKeys = [GlobalKey<FormState>(), GlobalKey<FormState>()];

  @override
  void dispose() {
    _shopNameController.dispose();
    _shopDescController.dispose();
    _shopAddressController.dispose();
    _serviceNameController.dispose();
    _serviceDescController.dispose();
    _servicePriceController.dispose();
    _serviceDurationController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKeys[1].currentState!.validate()) return;

    setState(() => _isLoading = true);
    final authService = Provider.of<AuthService>(context, listen: false);
    final shopService = Provider.of<ShopService>(context, listen: false);
    final settingsService = Provider.of<SettingsService>(context, listen: false);

    try {
      final user = authService.appUser!;
      final shopId = const Uuid().v4();

      final shop = ShopModel(
        shopId: shopId,
        ownerUid: user.uid,
        name: _shopNameController.text.trim(),
        category: _selectedCategory,
        address: _shopAddressController.text.trim(),
        description: _shopDescController.text.trim(),
        status: settingsService.requireShopApproval ? 'pending' : 'approved',
        photos: [],
      );

      final service = ServiceModel(
        serviceId: const Uuid().v4(),
        shopId: shopId,
        name: _serviceNameController.text.trim(),
        description: _serviceDescController.text.trim(),
        price: double.tryParse(_servicePriceController.text.trim()) ?? 0.0,
        durationMinutes: int.tryParse(_serviceDurationController.text.trim()) ?? 30,
      );

      await shopService.createShop(shop);
      await shopService.createService(service);

      if (!mounted) return;

      if (shop.status == 'pending') {
        context.go('/pending_approval');
      } else {
        context.go('/shopkeeper');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error creating shop: $e'), backgroundColor: Colors.redAccent),
      );
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop Setup'),
        backgroundColor: Colors.transparent,
        elevation: 0,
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
          child: Stepper(
            type: StepperType.horizontal,
            currentStep: _currentStep,
            onStepContinue: () {
              if (_currentStep < 1) {
                if (_formKeys[_currentStep].currentState!.validate()) {
                  setState(() => _currentStep += 1);
                }
              } else {
                _submit();
              }
            },
            onStepCancel: () {
              if (_currentStep > 0) {
                setState(() => _currentStep -= 1);
              }
            },
            controlsBuilder: (context, details) {
              return Padding(
                padding: const EdgeInsets.only(top: 24.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : details.onStepContinue,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isLoading
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : Text(_currentStep == 1 ? 'SUBMIT' : 'NEXT', textAlign: TextAlign.center),
                      ),
                    ),
                    if (_currentStep > 0) ...[
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 1,
                        child: OutlinedButton(
                          onPressed: _isLoading ? null : details.onStepCancel,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('BACK'),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
            steps: [
              Step(
                title: const Text('Shop'),
                content: Form(
                  key: _formKeys[0],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Let\'s get your shop listed!',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _shopNameController,
                        decoration: const InputDecoration(labelText: 'Shop Name', prefixIcon: Icon(Icons.storefront)),
                        validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                        onChanged: (val) => setState(() => _selectedCategory = val!),
                        decoration: const InputDecoration(labelText: 'Category', prefixIcon: Icon(Icons.category)),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _shopDescController,
                        decoration: const InputDecoration(labelText: 'Description', prefixIcon: Icon(Icons.description)),
                        maxLines: 3,
                        validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _shopAddressController,
                        decoration: const InputDecoration(labelText: 'Address', prefixIcon: Icon(Icons.location_on)),
                        maxLines: 2,
                        validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                      ),
                    ],
                  ),
                ),
                isActive: _currentStep >= 0,
              ),
              Step(
                title: const Text('Service'),
                content: Form(
                  key: _formKeys[1],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Add your first service',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'You must add at least one service before your shop can be approved. You can add more later.',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _serviceNameController,
                        decoration: const InputDecoration(labelText: 'Service Name', prefixIcon: Icon(Icons.design_services)),
                        validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _serviceDescController,
                        decoration: const InputDecoration(labelText: 'Description', prefixIcon: Icon(Icons.short_text)),
                        validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _servicePriceController,
                              decoration: const InputDecoration(labelText: 'Price', prefixText: '₹ '),
                              keyboardType: TextInputType.number,
                              validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _serviceDurationController,
                              decoration: const InputDecoration(labelText: 'Duration (min)', suffixText: ' min'),
                              keyboardType: TextInputType.number,
                              validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                isActive: _currentStep >= 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
