import 'dart:ui';

import 'package:flutter/material.dart';

import '../../models/service_model.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  // Dummy data
  final List<ServiceModel> _services = [
    ServiceModel(
      serviceId: 's1',
      shopId: 'dummy_shop',
      name: 'Men\'s Premium Haircut',
      description: 'Full haircut with wash and hot towel.',
      imageUrl: 'https://picsum.photos/seed/haircut/200/200',
      price: 35.0,
      durationMinutes: 45,
    ),
    ServiceModel(
      serviceId: 's2',
      shopId: 'dummy_shop',
      name: 'Beard Trim & Line Up',
      description: 'Precision beard shaping and razor line up.',
      imageUrl: 'https://picsum.photos/seed/trim/200/200',
      price: 20.0,
      durationMinutes: 20,
      isAvailable: false,
    ),
    ServiceModel(
      serviceId: 's3',
      shopId: 'dummy_shop',
      name: 'Beard Trim',
      description: 'Precision beard shaping and hot towel.',
      imageUrl: 'https://picsum.photos/seed/beard/200/200',
      price: 15.0,
      durationMinutes: 20,
    ),
  ];

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  String? _tempImageUrl;

  void _deleteService(int index) {
    setState(() {
      _services.removeAt(index);
    });
  }

  void _showServiceModal({ServiceModel? service, int? index}) {
    if (service != null) {
      _nameController.text = service.name;
      _priceController.text = service.price.toStringAsFixed(0);
      _tempImageUrl = service.imageUrl;
    } else {
      _nameController.clear();
      _priceController.clear();
      _tempImageUrl = null;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface.withOpacity(0.9),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.onSurface
                        .withOpacity(0.1),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      service == null ? 'Add New Service' : 'Edit Service',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _tempImageUrl =
                              'https://picsum.photos/seed/newservice${DateTime.now().millisecondsSinceEpoch}/200/200';
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Service photo selected'),
                          ),
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.onSurface
                              .withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          image: _tempImageUrl != null
                              ? DecorationImage(
                                  image: NetworkImage(_tempImageUrl!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                          border: Border.all(
                            color: Theme.of(context).colorScheme.onSurface
                                .withOpacity(0.3),
                          ),
                        ),
                        child: _tempImageUrl == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_photo_alternate, size: 40),
                                  SizedBox(height: 8),
                                  Text('Add Service Photo', style: TextStyle()),
                                ],
                              )
                            : null,
                      ),
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: _nameController,
                      style: TextStyle(),
                      decoration: InputDecoration(
                        labelText: 'Service Name',
                        labelStyle: const TextStyle(),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.onSurface
                                .withOpacity(0.2),
                          ),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFF10B981)),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(),
                      decoration: InputDecoration(
                        labelText: 'Price (₹)',
                        labelStyle: const TextStyle(),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.onSurface
                                .withOpacity(0.2),
                          ),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFF10B981)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () {
                          if (_nameController.text.isNotEmpty &&
                              _priceController.text.isNotEmpty) {
                            setState(() {
                              final newService = ServiceModel(
                                serviceId:
                                    service?.serviceId ??
                                    'srv_${DateTime.now().millisecondsSinceEpoch}',
                                shopId: 'dummy_shop',
                                name: _nameController.text,
                                description:
                                    service?.description ?? 'Added manually.',
                                imageUrl: _tempImageUrl,
                                price:
                                    double.tryParse(_priceController.text) ??
                                    0.0,
                                durationMinutes:
                                    service?.durationMinutes ?? 30, // default
                                isAvailable: service?.isAvailable ?? true,
                              );

                              if (index != null) {
                                _services[index] = newService;
                              } else {
                                _services.add(newService);
                              }
                              _tempImageUrl = null;
                            });
                            Navigator.pop(context);
                          }
                        },
                        child: const Text(
                          'SAVE SERVICE',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Services'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showServiceModal(),
        backgroundColor: const Color(0xFF10B981), // Emerald
        icon: Icon(Icons.add),
        label: const Text(
          'New Service',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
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
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _services.length,
            itemBuilder: (context, index) {
              final service = _services[index];
              return _buildServiceCard(service, index);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildServiceCard(ServiceModel service, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (service.imageUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      service.imageUrl!,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.cut_outlined,
                      color: Color(0xFF10B981),
                      size: 30,
                    ),
                  ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        service.description,
                        style: const TextStyle(fontSize: 13),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildChip(
                            Icons.currency_rupee,
                            '₹${service.price.toStringAsFixed(0)}',
                          ),
                          const SizedBox(width: 8),
                          _buildChip(
                            Icons.timer_outlined,
                            '${service.durationMinutes} min',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Switch(
                      value: service.isAvailable,
                      onChanged: (val) {
                        setState(() {
                          // Dummy toggle
                          final index = _services.indexOf(service);
                          _services[index] = ServiceModel(
                            serviceId: service.serviceId,
                            shopId: service.shopId,
                            name: service.name,
                            description: service.description,
                            price: service.price,
                            durationMinutes: service.durationMinutes,
                            isAvailable: val,
                          );
                        });
                      },
                      activeColor: const Color(0xFF10B981),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () =>
                              _showServiceModal(service: service, index: index),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                            size: 20,
                          ),
                          onPressed: () => _deleteService(index),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
