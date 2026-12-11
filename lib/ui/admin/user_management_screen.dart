import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/notification_service.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _shopSearchController = TextEditingController();

  List<Map<String, dynamic>> allUsers = [
    {
      'id': 'u1',
      'name': 'Alex Johnson',
      'email': 'alex@example.com',
      'role': 'Customer',
      'avatar': 'https://i.pravatar.cc/150?u=11',
      'status': 'Active',
      'joined': 'Jan 15, 2023',
      'bookings': 12,
    },
    {
      'id': 'u2',
      'name': 'Sarah Smith',
      'email': 'sarah@example.com',
      'role': 'Customer',
      'avatar': 'https://i.pravatar.cc/150?u=5',
      'status': 'Active',
      'joined': 'Mar 22, 2023',
      'bookings': 45,
    },
    {
      'id': 'u3',
      'name': 'Mike Taylor',
      'email': 'mike@example.com',
      'role': 'Customer',
      'avatar': 'https://i.pravatar.cc/150?u=12',
      'status': 'Suspended',
      'joined': 'Jul 10, 2023',
      'bookings': 3,
    },
    {
      'id': 'u5',
      'name': 'David Brown',
      'email': 'david@example.com',
      'role': 'Customer',
      'avatar': 'https://i.pravatar.cc/150?u=8',
      'status': 'Active',
      'joined': 'Sep 30, 2023',
      'bookings': 0,
    },
  ];

  List<Map<String, dynamic>> allShops = [
    {
      'id': 's1',
      'name': 'Glow Up Salon',
      'category': 'Salon',
      'status': 'Active',
      'owner': 'Emma Wilson',
      'services': [
        {'id': 'serv1', 'name': 'Classic Haircut', 'price': 350.0},
        {'id': 'serv2', 'name': 'Beard Trim', 'price': 150.0},
        {'id': 'serv3', 'name': 'Premium Facial', 'price': 600.0},
      ],
    },
    {
      'id': 's2',
      'name': 'Elite Car Wash',
      'category': 'Car Wash',
      'status': 'Active',
      'owner': 'John Doe',
      'services': [
        {'id': 'serv4', 'name': 'Basic Wash', 'price': 400.0},
        {'id': 'serv5', 'name': 'Interior Detailing', 'price': 1200.0},
      ],
    },
  ];

  List<Map<String, dynamic>> filteredUsers = [];
  List<Map<String, dynamic>> filteredShops = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    filteredUsers = List.from(allUsers);
    filteredShops = List.from(allShops);
    _searchController.addListener(_onSearchChanged);
    _shopSearchController.addListener(_onShopSearchChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _shopSearchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredUsers = allUsers.where((user) {
        return user['name'].toString().toLowerCase().contains(query) ||
            user['email'].toString().toLowerCase().contains(query);
      }).toList();
    });
  }

  void _onShopSearchChanged() {
    final query = _shopSearchController.text.toLowerCase();
    setState(() {
      filteredShops = allShops.where((shop) {
        return shop['name'].toString().toLowerCase().contains(query) ||
            shop['category'].toString().toLowerCase().contains(query);
      }).toList();
    });
  }

  void _toggleSuspendStatus(Map<String, dynamic> user) {
    setState(() {
      final index = allUsers.indexWhere((u) => u['id'] == user['id']);
      if (index != -1) {
        final isCurrentlySuspended = allUsers[index]['status'] == 'Suspended';
        allUsers[index]['status'] = isCurrentlySuspended
            ? 'Active'
            : 'Suspended';
      }
      _onSearchChanged(); // Refresh the filtered list
    });

    final isNowSuspended = user['status'] == 'Suspended';
    Provider.of<NotificationService>(context, listen: false).addNotification(
      title: isNowSuspended ? 'Account Suspended' : 'Account Restored',
      message: isNowSuspended
          ? 'Your account has been suspended by an administrator.'
          : 'Your account suspension has been lifted.',
      targetRole: user['role'],
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${user['name']} has been ${isNowSuspended ? 'suspended' : 'unsuspended'}.',
        ),
        backgroundColor: isNowSuspended
            ? Colors.redAccent
            : const Color(0xFF10B981),
      ),
    );
  }

  void _toggleShopSuspendStatus(Map<String, dynamic> shop) {
    setState(() {
      final index = allShops.indexWhere((s) => s['id'] == shop['id']);
      if (index != -1) {
        final isCurrentlySuspended = allShops[index]['status'] == 'Suspended';
        allShops[index]['status'] = isCurrentlySuspended
            ? 'Active'
            : 'Suspended';
      }
      _onShopSearchChanged();
    });

    final isNowSuspended = shop['status'] == 'Suspended';
    Provider.of<NotificationService>(context, listen: false).addNotification(
      title: isNowSuspended ? 'Shop Suspended' : 'Shop Restored',
      message: isNowSuspended
          ? 'Your shop has been suspended by an administrator.'
          : 'Your shop suspension has been lifted.',
      targetRole: 'Shopkeeper',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${shop['name']} has been ${isNowSuspended ? 'suspended' : 'unsuspended'}.',
        ),
        backgroundColor: isNowSuspended
            ? Colors.redAccent
            : const Color(0xFF10B981),
      ),
    );
  }

  void _showResetPasswordDialog(
    BuildContext context,
    Map<String, dynamic> user,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Reset Password',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Are you sure you want to send a password reset link to ${user['email']}?',
            style: const TextStyle(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL', style: TextStyle()),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Password reset link sent to ${user['email']}',
                    ),
                    backgroundColor: const Color(0xFF10B981),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
              ),
              child: const Text('SEND LINK', style: TextStyle()),
            ),
          ],
        );
      },
    );
  }

  void _showEditUserModal(BuildContext context, Map<String, dynamic> user) {
    final TextEditingController nameController = TextEditingController(
      text: user['name'],
    );
    final TextEditingController emailController = TextEditingController(
      text: user['email'],
    );
    String selectedRole = user['role'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.onSurface
                          .withOpacity(0.95),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Edit User',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: nameController,
                          style: const TextStyle(),
                          decoration: InputDecoration(
                            labelText: 'Full Name',
                            labelStyle: const TextStyle(),
                            filled: true,
                            fillColor: Colors.black26,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: emailController,
                          style: const TextStyle(),
                          decoration: InputDecoration(
                            labelText: 'Email Address',
                            labelStyle: const TextStyle(),
                            filled: true,
                            fillColor: Colors.black26,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text('Role', style: TextStyle(fontSize: 14)),
                        const SizedBox(height: 8),
                        Row(
                          children: ['Customer', 'Shopkeeper'].map((role) {
                            final isSelected = selectedRole == role;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ChoiceChip(
                                label: Text(role),
                                selected: isSelected,
                                onSelected: (selected) {
                                  if (selected)
                                    setModalState(() => selectedRole = role);
                                },
                                selectedColor: const Color(0xFF3B82F6)
                                    .withOpacity(0.2),
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.05),
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? const Color(0xFF3B82F6)
                                      : Theme.of(context).colorScheme.onSurface
                                            .withOpacity(0.7),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(
                                    color: isSelected
                                        ? const Color(0xFF3B82F6)
                                        : Colors.white10,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: 32),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.5),
                                  side: BorderSide(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withOpacity(0.3),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text('CANCEL'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    final index = allUsers.indexWhere(
                                      (u) => u['id'] == user['id'],
                                    );
                                    if (index != -1) {
                                      allUsers[index]['name'] =
                                          nameController.text;
                                      allUsers[index]['email'] =
                                          emailController.text;
                                      allUsers[index]['role'] = selectedRole;
                                    }
                                    _onSearchChanged();
                                  });
                                  Navigator.pop(context);

                                  Provider.of<NotificationService>(
                                    context,
                                    listen: false,
                                  ).addNotification(
                                    title: 'Profile Updated',
                                    message: 'An administrator has updated your profile information.',
                                    targetRole: selectedRole,
                                  );

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'User updated successfully.',
                                      ),
                                      backgroundColor: Color(0xFF10B981),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF10B981),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'SAVE CHANGES',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showShopPricingEditor(BuildContext context, Map<String, dynamic> shop) {
    // Create controllers for each service
    List<dynamic> services = List.from(shop['services']);
    Map<String, TextEditingController> priceControllers = {};
    for (var svc in services) {
      priceControllers[svc['id']] = TextEditingController(
        text: svc['price'].toString(),
      );
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.7,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.onSurface
                          .withOpacity(0.95),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.onSurface
                            .withOpacity(0.1),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Edit Services for ${shop['name']}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Update the base prices of services offered by this shop.',
                          style: TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 24),
                        Expanded(
                          child: ListView.builder(
                            itemCount: services.length,
                            itemBuilder: (context, index) {
                              final svc = services[index];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.onSurface
                                      .withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        svc['name'],
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      flex: 1,
                                      child: TextField(
                                        controller: priceControllers[svc['id']],
                                        keyboardType: TextInputType.number,
                                        style: const TextStyle(
                                          color: Color(0xFF10B981),
                                          fontWeight: FontWeight.bold,
                                        ),
                                        decoration: InputDecoration(
                                          prefixText: '₹ ',
                                          prefixStyle: const TextStyle(),
                                          filled: true,
                                          fillColor: Colors.black26,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 8,
                                              ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            borderSide: BorderSide.none,
                                          ),
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.redAccent,
                                      ),
                                      onPressed: () {
                                        setModalState(() {
                                          services.removeAt(index);
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.5),
                                  side: BorderSide(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withOpacity(0.3),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text('CANCEL'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  String finalChangeMessage =
                                      'An administrator reviewed your services without making modifications.';

                                  setState(() {
                                    final shopIndex = allShops.indexWhere(
                                      (s) => s['id'] == shop['id'],
                                    );
                                    if (shopIndex != -1) {
                                      // Update services completely (handles removed services)
                                      List<Map<String, dynamic>>
                                      updatedServices = [];
                                      for (var svc in services) {
                                        final double newPrice =
                                            double.tryParse(
                                              priceControllers[svc['id']]!.text,
                                            ) ??
                                            svc['price'];
                                        updatedServices.add({
                                          'id': svc['id'],
                                          'name': svc['name'],
                                          'price': newPrice,
                                        });
                                      }
                                      // Build detailed change message
                                      String changeMessage =
                                          'Admin changes:\\n';
                                      final newServiceIds = updatedServices
                                          .map((s) => s['id'])
                                          .toSet();

                                      // Check for removed services
                                      for (var oldSvc in shop['services']) {
                                        if (!newServiceIds.contains(
                                          oldSvc['id'],
                                        )) {
                                          changeMessage +=
                                              '• Removed ${oldSvc['name']}\\n';
                                        }
                                      }

                                      // Check for price changes
                                      for (var newSvc in updatedServices) {
                                        var oldSvcIterable =
                                            (shop['services'] as List).where(
                                              (s) => s['id'] == newSvc['id'],
                                            );
                                        if (oldSvcIterable.isNotEmpty) {
                                          var oldSvc = oldSvcIterable.first;
                                          if (oldSvc['price'] !=
                                              newSvc['price']) {
                                            changeMessage +=
                                                '• ${newSvc['name']} price: ₹${oldSvc['price']} -> ₹${newSvc['price']}\\n';
                                          }
                                        }
                                      }

                                      if (changeMessage !=
                                          'Admin changes:\\n') {
                                        finalChangeMessage = changeMessage
                                            .trim();
                                      }

                                      allShops[shopIndex]['services'] =
                                          updatedServices;
                                    }
                                    _onShopSearchChanged();
                                  });
                                  Navigator.pop(context);

                                  Provider.of<NotificationService>(
                                    context,
                                    listen: false,
                                  ).addNotification(
                                    title: 'Services Updated',
                                    message: finalChangeMessage,
                                    targetRole: 'Shopkeeper',
                                  );

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Services updated successfully.',
                                      ),
                                      backgroundColor: Color(0xFF10B981),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF10B981),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'SAVE CHANGES',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showUserDetailsModal(BuildContext context, Map<String, dynamic> user) {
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
                  color: Theme.of(context).colorScheme.onSurface
                      .withOpacity(0.95),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(40),
                          child: Image.network(
                            user['avatar'],
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  width: 80,
                                  height: 80,
                                  color: const Color(0xFF282828),
                                  child: Icon(Icons.person, size: 40),
                                ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user['name'],
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user['role'],
                                style: TextStyle(
                                  color: user['role'] == 'Shopkeeper'
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFF3B82F6),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Divider(color: Colors.white10),
                    const SizedBox(height: 16),

                    _buildDetailRow('Email', user['email']),
                    _buildDetailRow('Status', user['status']),
                    _buildDetailRow('Joined Date', user['joined']),
                    _buildDetailRow(
                      'Total Bookings',
                      user['bookings'].toString(),
                    ),

                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.1),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('CLOSE'),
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

  Widget _buildDetailRow(String label, String value) {
    bool isStatus = label == 'Status';
    bool isSuspended = value == 'Suspended';
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontSize: 14)),
          ),
          Expanded(
            child: isStatus
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSuspended
                          ? Colors.redAccent.withOpacity(0.2)
                          : Colors.greenAccent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isSuspended
                            ? Colors.redAccent.withOpacity(0.5)
                            : Colors.greenAccent.withOpacity(0.5),
                      ),
                    ),
                    child: Text(
                      value.toUpperCase(),
                      style: TextStyle(
                        color: isSuspended
                            ? Colors.redAccent
                            : Colors.greenAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  )
                : Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Management'),
        backgroundColor: Theme.of(context)
            .colorScheme
            .surface, // Solid background for tabs
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF3B82F6),
          labelColor: const Color(0xFF3B82F6),
          unselectedLabelColor: Theme.of(context).colorScheme.onSurface
              .withOpacity(0.5),
          tabs: const [
            Tab(text: 'Customers'),
            Tab(text: 'Shops'),
          ],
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
        child: TabBarView(
          controller: _tabController,
          children: [_buildCustomersTab(), _buildShopsTab()],
        ),
      ),
    );
  }

  Widget _buildCustomersTab() {
    return Column(
      children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
              child: TextField(
                controller: _searchController,
                style: TextStyle(),
                decoration: InputDecoration(
                  hintText: 'Search customers...',
                  hintStyle: const TextStyle(),
                  prefixIcon: Icon(Icons.search),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.onSurface
                      .withOpacity(0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
        ),

        // User List
        Expanded(
          child: filteredUsers.isEmpty
              ? const Center(
                  child: Text(
                    'No customers found.',
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = filteredUsers[index];
                    final isSuspended = user['status'] == 'Suspended';

                    return InkWell(
                      onTap: () => _showUserDetailsModal(context, user),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.onSurface
                              .withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.onSurface
                                .withOpacity(0.05),
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Image.network(
                              user['avatar'],
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    width: 48,
                                    height: 48,
                                    color: const Color(0xFF282828),
                                    child: Icon(Icons.person),
                                  ),
                            ),
                          ),
                          title: Row(
                            children: [
                              Text(
                                user['name']!,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              SizedBox(width: 8),
                              if (isSuspended)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.redAccent.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: Colors.redAccent.withOpacity(0.5),
                                    ),
                                  ),
                                  child: Text(
                                    'SUSPENDED',
                                    style: TextStyle(
                                      color: Colors.redAccent,
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                user['email']!,
                                style: const TextStyle(fontSize: 13),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user['role']!,
                                style: TextStyle(
                                  color: user['role'] == 'Shopkeeper'
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFF3B82F6),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          trailing: PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert),
                            color: Theme.of(context).colorScheme.surface,
                            onSelected: (value) {
                              if (value == 'suspend') {
                                _toggleSuspendStatus(user);
                              } else if (value == 'edit') {
                                _showEditUserModal(context, user);
                              } else if (value == 'reset') {
                                _showResetPasswordDialog(context, user);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit User', style: TextStyle()),
                              ),
                              const PopupMenuItem(
                                value: 'reset',
                                child: Text(
                                  'Reset Password',
                                  style: TextStyle(),
                                ),
                              ),
                              PopupMenuItem(
                                value: 'suspend',
                                child: Text(
                                  isSuspended
                                      ? 'Unsuspend Account'
                                      : 'Suspend Account',
                                  style: TextStyle(
                                    color: isSuspended
                                        ? const Color(0xFF10B981)
                                        : Colors.redAccent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildShopsTab() {
    return Column(
      children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
              child: TextField(
                controller: _shopSearchController,
                style: TextStyle(),
                decoration: InputDecoration(
                  hintText: 'Search shops...',
                  hintStyle: const TextStyle(),
                  prefixIcon: Icon(Icons.search),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.onSurface
                      .withOpacity(0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
        ),

        // Shop List
        Expanded(
          child: filteredShops.isEmpty
              ? const Center(
                  child: Text(
                    'No shops found.',
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredShops.length,
                  itemBuilder: (context, index) {
                    final shop = filteredShops[index];
                    final isSuspended = shop['status'] == 'Suspended';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.onSurface
                            .withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.onSurface
                              .withOpacity(0.05),
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B82F6).withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.storefront,
                            color: Color(0xFF3B82F6),
                          ),
                        ),
                        title: Row(
                          children: [
                            Text(
                              shop['name']!,
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(width: 8),
                            if (isSuspended)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: Colors.redAccent.withOpacity(0.5),
                                  ),
                                ),
                                child: Text(
                                  'SUSPENDED',
                                  style: TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              'Category: ${shop['category']}',
                              style: const TextStyle(fontSize: 13),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Owner: ${shop['owner']}',
                              style: const TextStyle(
                                color: Color(0xFF10B981),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        trailing: PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert),
                          color: Theme.of(context).colorScheme.surface,
                          onSelected: (value) {
                            if (value == 'edit_prices') {
                              _showShopPricingEditor(context, shop);
                            } else if (value == 'suspend') {
                              _toggleShopSuspendStatus(shop);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit_prices',
                              child: Text(
                                'Edit Services & Prices',
                                style: TextStyle(),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'suspend',
                              child: Text(
                                isSuspended ? 'Unsuspend Shop' : 'Suspend Shop',
                                style: TextStyle(
                                  color: isSuspended
                                      ? const Color(0xFF10B981)
                                      : Colors.redAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
