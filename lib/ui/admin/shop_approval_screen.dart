import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/notification_service.dart';
import '../../services/shop_service.dart';
import '../../models/shop_model.dart';
import '../../models/service_model.dart';

class ShopApprovalScreen extends StatefulWidget {
  const ShopApprovalScreen({super.key});

  @override
  State<ShopApprovalScreen> createState() => _ShopApprovalScreenState();
}

class _ShopApprovalScreenState extends State<ShopApprovalScreen> {
  void _approveShop(ShopModel shop) async {
    final shopService = Provider.of<ShopService>(context, listen: false);
    await shopService.updateShopStatus(shop.shopId, 'approved');
    if (!mounted) return;
    Navigator.pop(context); // Close details modal

    Provider.of<NotificationService>(context, listen: false).addNotification(
      title: 'Shop Approved',
      message: 'Congratulations! Your shop ${shop.name} has been approved and is now live.',
      targetRole: 'Shopkeeper',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${shop.name} has been approved.'),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  void _rejectShop(ShopModel shop, String reason) async {
    final shopService = Provider.of<ShopService>(context, listen: false);
    await shopService.updateShopStatus(shop.shopId, 'rejected');
    if (!mounted) return;
    Navigator.pop(context); // Close reason modal
    Navigator.pop(context); // Close details modal

    Provider.of<NotificationService>(context, listen: false).addNotification(
      title: 'Shop Application Rejected',
      message: 'Your application for ${shop.name} was rejected. Reason: $reason',
      targetRole: 'Shopkeeper',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${shop.name} rejected: $reason'),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  void _requestRevision(ShopModel shop, String details) async {
    final shopService = Provider.of<ShopService>(context, listen: false);
    await shopService.updateShopStatus(shop.shopId, 'needs_revision');
    if (!mounted) return;
    Navigator.pop(context); // Close reason modal
    Navigator.pop(context); // Close details modal

    Provider.of<NotificationService>(context, listen: false).addNotification(
      title: 'Revision Requested',
      message: 'Your shop application for ${shop.name} requires revision: $details',
      targetRole: 'Shopkeeper',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Revision requested for ${shop.name}.'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _showActionModal(
    BuildContext context,
    ShopModel shop, {
    required bool isRejecting,
  }) {
    String selectedReason = 'Missing Documents';
    final TextEditingController customReasonController =
        TextEditingController();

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
                        color: isRejecting
                            ? Colors.redAccent.withOpacity(0.3)
                            : Colors.orange.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isRejecting
                              ? 'Reject Application'
                              : 'Request Revision',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isRejecting
                              ? 'Select a reason for rejecting this shop:'
                              : 'What needs to be fixed?',
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children:
                              [
                                'Missing Documents',
                                'Invalid License',
                                'Location Not Supported',
                                'Other',
                              ].map((reason) {
                                final isSelected = selectedReason == reason;
                                final activeColor = isRejecting
                                    ? Colors.redAccent
                                    : Colors.orange;
                                return ChoiceChip(
                                  label: Text(reason),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    if (selected)
                                      setModalState(
                                        () => selectedReason = reason,
                                      );
                                  },
                                  selectedColor: activeColor.withOpacity(0.2),
                                  backgroundColor: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.05),
                                  labelStyle: TextStyle(
                                    color: isSelected
                                        ? activeColor
                                        : Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withOpacity(0.7),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: BorderSide(
                                      color: isSelected
                                          ? activeColor
                                          : Colors.white10,
                                    ),
                                  ),
                                );
                              }).toList(),
                        ),
                        if (selectedReason == 'Other') ...[
                          SizedBox(height: 16),
                          TextField(
                            controller: customReasonController,
                            style: TextStyle(),
                            decoration: InputDecoration(
                              hintText: 'Type custom details...',
                              hintStyle: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface
                                    .withOpacity(0.3),
                              ),
                              filled: true,
                              fillColor: Colors.black26,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ],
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
                                  final details = selectedReason == 'Other'
                                      ? customReasonController.text
                                      : selectedReason;
                                  if (isRejecting) {
                                    _rejectShop(shop, details);
                                  } else {
                                    _requestRevision(shop, details);
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isRejecting
                                      ? Colors.redAccent
                                      : Colors.orange,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  isRejecting
                                      ? 'CONFIRM REJECT'
                                      : 'SEND REQUEST',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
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

  void _showShopDetailsModal(BuildContext context, ShopModel shop) {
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
                height:
                    MediaQuery.of(context).size.height *
                    0.85, // Make it taller to fit services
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
                      shop.name,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Category: ${shop.category}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 24),
                    const Divider(color: Colors.white10),
                    const SizedBox(height: 16),

                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Contact Information',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildDetailRow('Owner Name', shop.ownerUid),
                            
                            
                            _buildDetailRow('Address', shop.address),

                            const SizedBox(height: 24),
                            const Text(
                              'Services Offered',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            StreamBuilder<List<ServiceModel>>(
                              stream: Provider.of<ShopService>(context, listen: false).streamShopServices(shop.shopId),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) return const CircularProgressIndicator();
                                final services = snapshot.data!;
                                if (services.isEmpty) return const Text('No services listed.');
                                return Column(
                                  children: services.map((service) {
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.check_circle_outline, color: Color(0xFF10B981), size: 18),
                                          const SizedBox(width: 12),
                                          Text('${service.name} - ₹${service.price}', style: const TextStyle(fontSize: 14)),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _showActionModal(
                              context,
                              shop,
                              isRejecting: false,
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.orange,
                              side: const BorderSide(color: Colors.orange),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'REQUEST REVISION',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _approveShop(shop),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF10B981),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'APPROVE',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () =>
                            _showActionModal(context, shop, isRejecting: true),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'REJECT COMPLETELY',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontSize: 14)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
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
        title: Text('Shop Approvals'),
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
        child: StreamBuilder<List<ShopModel>>(
          stream: Provider.of<ShopService>(context, listen: false).streamPendingShops(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            
            final pendingShops = snapshot.data ?? [];

            return pendingShops.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline, color: Color(0xFF10B981), size: 60),
                        SizedBox(height: 16),
                        Text('All caught up!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text('There are no pending shop approvals.', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 100, left: 16, right: 16, bottom: 16),
                    itemCount: pendingShops.length,
                    itemBuilder: (context, index) {
                      final shop = pendingShops[index];
                      return InkWell(
                        onTap: () => _showShopDetailsModal(context, shop),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
                              child: Container(
                                padding: const EdgeInsets.all(16.0),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: (shop.photos.isNotEmpty)
                                          ? Image.network(
                                              shop.photos.first,
                                              width: 80,
                                              height: 80,
                                              fit: BoxFit.cover,
                                            )
                                          : Container(
                                              width: 80,
                                              height: 80,
                                              color: const Color(0xFF282828),
                                              child: const Icon(Icons.storefront),
                                            ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  shop.name,
                                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: shop.status == 'pending'
                                                      ? Colors.orange.withOpacity(0.2)
                                                      : Colors.redAccent.withOpacity(0.2),
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(
                                                    color: shop.status == 'pending'
                                                        ? Colors.orange.withOpacity(0.5)
                                                        : Colors.redAccent.withOpacity(0.5),
                                                  ),
                                                ),
                                                child: Text(
                                                  shop.status.toUpperCase(),
                                                  style: TextStyle(
                                                    color: shop.status == 'pending' ? Colors.orange : Colors.redAccent,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                    letterSpacing: 1,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text('Category: ${shop.category}', style: const TextStyle(fontSize: 13)),
                                          const SizedBox(height: 16),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: [
                                              TextButton(
                                                onPressed: () => _showActionModal(context, shop, isRejecting: false),
                                                style: TextButton.styleFrom(foregroundColor: Colors.orange),
                                                child: const Text('REVIEW'),
                                              ),
                                              const SizedBox(width: 12),
                                              ElevatedButton(
                                                onPressed: () => _approveShop(shop),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: const Color(0xFF10B981),
                                                  foregroundColor: Colors.white,
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                ),
                                                child: const Text('APPROVE'),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
          },
        ),
      ),
    );
  }
}
