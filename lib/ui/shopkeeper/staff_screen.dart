import 'dart:ui';

import 'package:flutter/material.dart';

import '../../models/staff_model.dart';

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  // Dummy data
  final List<StaffModel> _staff = [
    StaffModel(
      staffId: 'staff1',
      shopId: 'dummy_shop',
      name: 'Marcus Johnson',
      servicesOffered: ['s1', 's2'],
    ),
    StaffModel(
      staffId: 'staff2',
      shopId: 'dummy_shop',
      name: 'Elena Rodriguez',
      imageUrl: 'https://picsum.photos/seed/staff2/200/200',
      servicesOffered: ['s1', 's2', 's3'],
    ),
  ];

  final TextEditingController _nameController = TextEditingController();
  String? _tempImageUrl; // Used for the modal

  void _deleteStaff(int index) {
    setState(() {
      _staff.removeAt(index);
    });
  }

  void _showStaffModal({StaffModel? member, int? index}) {
    if (member != null) {
      _nameController.text = member.name;
      _tempImageUrl = member.imageUrl;
    } else {
      _nameController.clear();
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
                      member == null ? 'Add New Staff' : 'Edit Staff',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    GestureDetector(
                      onTap: () {
                        // Simulate picking an image
                        setState(() {
                          _tempImageUrl =
                              'https://picsum.photos/seed/newstaff${DateTime.now().millisecondsSinceEpoch}/200/200';
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Photo selected from gallery/camera'),
                          ),
                        );
                      },
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.onSurface
                              .withOpacity(0.1),
                          shape: BoxShape.circle,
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
                            ? Icon(Icons.add_a_photo, size: 30)
                            : null,
                      ),
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: _nameController,
                      style: TextStyle(),
                      decoration: InputDecoration(
                        labelText: 'Staff Name',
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
                          if (_nameController.text.isNotEmpty) {
                            setState(() {
                              final newStaff = StaffModel(
                                staffId:
                                    member?.staffId ??
                                    'staff_${DateTime.now().millisecondsSinceEpoch}',
                                shopId: 'dummy_shop',
                                name: _nameController.text,
                                imageUrl: _tempImageUrl,
                                servicesOffered: member?.servicesOffered ?? [],
                              );

                              if (index != null) {
                                _staff[index] = newStaff;
                              } else {
                                _staff.add(newStaff);
                              }
                              _tempImageUrl = null;
                            });
                            Navigator.pop(context);
                          }
                        },
                        child: const Text(
                          'SAVE STAFF',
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
        title: Text('Manage Staff'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showStaffModal(),
        backgroundColor: const Color(0xFF10B981),
        icon: Icon(Icons.add),
        label: const Text(
          'Add Staff',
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
            itemCount: _staff.length,
            itemBuilder: (context, index) {
              final member = _staff[index];
              return _buildStaffCard(member, index);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStaffCard(StaffModel member, int index) {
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
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  backgroundImage: member.imageUrl != null
                      ? NetworkImage(member.imageUrl!)
                      : null,
                  child: member.imageUrl == null
                      ? Text(
                          member.name.isNotEmpty
                              ? member.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            color: Color(0xFF10B981),
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Offers ${member.servicesOffered.length} services',
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.circle,
                            size: 8,
                            color: Colors.greenAccent[400],
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Available Today',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      onPressed: () =>
                          _showStaffModal(member: member, index: index),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                      onPressed: () => _deleteStaff(index),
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
}
