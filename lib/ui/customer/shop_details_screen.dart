import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/shop_model.dart';
import '../../models/service_model.dart';
import 'customer_favorites_screen.dart';

class ShopDetailsScreen extends StatefulWidget {
  final ShopModel shop;

  const ShopDetailsScreen({super.key, required this.shop});

  @override
  State<ShopDetailsScreen> createState() => _ShopDetailsScreenState();
}

class _ShopDetailsScreenState extends State<ShopDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  late List<ServiceModel> _shopServices;

  List<ServiceModel> _getServicesForCategory(String category) {
    if (category == 'Barbershop' || category == 'Salon') {
      return [
        ServiceModel(
          serviceId: 'srv1',
          shopId: widget.shop.shopId,
          name: 'Premium Haircut',
          description: 'Expert styling with wash and hot towel.',
          imageUrl: 'https://picsum.photos/seed/cut/200/200',
          price: 35.0,
          durationMinutes: 45,
        ),
        ServiceModel(
          serviceId: 'srv2',
          shopId: widget.shop.shopId,
          name: 'Beard Trim',
          description: 'Precision shaping and razor finish.',
          imageUrl: 'https://picsum.photos/seed/beard/200/200',
          price: 20.0,
          durationMinutes: 20,
        ),
        ServiceModel(
          serviceId: 'srv3',
          shopId: widget.shop.shopId,
          name: 'Coloring',
          description: 'Professional coloring services.',
          price: 65.0,
          durationMinutes: 90,
        ),
      ];
    } else if (category == 'Car Wash') {
      return [
        ServiceModel(
          serviceId: 'cw1',
          shopId: widget.shop.shopId,
          name: 'Exterior Wash',
          description: 'Foam wash, tire shine, and glass cleaning.',
          imageUrl: 'https://picsum.photos/seed/car1/200/200',
          price: 15.0,
          durationMinutes: 30,
        ),
        ServiceModel(
          serviceId: 'cw2',
          shopId: widget.shop.shopId,
          name: 'Full Detailing',
          description: 'Interior vacuum, shampoo, and wax.',
          imageUrl: 'https://picsum.photos/seed/car2/200/200',
          price: 80.0,
          durationMinutes: 120,
        ),
      ];
    } else if (category == 'Clinic') {
      return [
        ServiceModel(
          serviceId: 'cl1',
          shopId: widget.shop.shopId,
          name: 'General Consultation',
          description: 'Standard checkup with Dr. Smith.',
          imageUrl: 'https://picsum.photos/seed/clinic1/200/200',
          price: 50.0,
          durationMinutes: 30,
        ),
        ServiceModel(
          serviceId: 'cl2',
          shopId: widget.shop.shopId,
          name: 'Blood Test',
          description: 'Routine blood test collection.',
          imageUrl: 'https://picsum.photos/seed/clinic2/200/200',
          price: 20.0,
          durationMinutes: 15,
        ),
      ];
    } else if (category == 'Restaurant') {
      return [
        ServiceModel(
          serviceId: 'r1',
          shopId: widget.shop.shopId,
          name: 'Table for 2 (Dinner)',
          description: 'Reserve a table. Includes priority seating.',
          imageUrl: 'https://picsum.photos/seed/food1/200/200',
          price: 10.0,
          durationMinutes: 90,
        ),
        ServiceModel(
          serviceId: 'r2',
          shopId: widget.shop.shopId,
          name: 'Family Feast Pre-order',
          description: 'Reserve table for 4 and pre-order main courses.',
          imageUrl: 'https://picsum.photos/seed/food2/200/200',
          price: 50.0,
          durationMinutes: 120,
        ),
      ];
    } else if (category == 'General Store') {
      return [
        ServiceModel(
          serviceId: 'g1',
          shopId: widget.shop.shopId,
          name: 'Grocery Pickup Slot',
          description: 'Reserve a time to pick up your pre-packed order.',
          imageUrl: 'https://picsum.photos/seed/groceries/200/200',
          price: 0.0,
          durationMinutes: 10,
        ),
        ServiceModel(
          serviceId: 'g2',
          shopId: widget.shop.shopId,
          name: 'Bulk Order Pickup',
          description: 'Loading dock access for large wholesale pickups.',
          imageUrl: 'https://picsum.photos/seed/box/200/200',
          price: 0.0,
          durationMinutes: 20,
        ),
      ];
    } else {
      return [
        ServiceModel(
          serviceId: 'def1',
          shopId: widget.shop.shopId,
          name: 'Standard Service',
          description: 'General booking slot.',
          imageUrl: 'https://picsum.photos/seed/generic/200/200',
          price: 25.0,
          durationMinutes: 60,
        ),
      ];
    }
  }

  @override
  void initState() {
    super.initState();
    _shopServices = _getServicesForCategory(widget.shop.category);
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
        actions: [
          ValueListenableBuilder<List<ShopModel>>(
            valueListenable: favoriteShopsNotifier,
            builder: (context, favorites, _) {
              final isFav = favorites.any(
                (s) => s.shopId == widget.shop.shopId,
              );
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.redAccent : Colors.white,
                ),
                onPressed: () {
                  if (isFav) {
                    favoriteShopsNotifier.value = favorites
                        .where((s) => s.shopId != widget.shop.shopId)
                        .toList();
                  } else {
                    favoriteShopsNotifier.value = [...favorites, widget.shop];
                  }
                },
              );
            },
          ),
          IconButton(icon: Icon(Icons.share_outlined), onPressed: () {}),
        ],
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
        child: Column(
          children: [
            // Hero Image
            Stack(
              children: [
                Image.network(
                  widget.shop.photos.isNotEmpty
                      ? widget.shop.photos.first
                      : 'https://picsum.photos/400/300',
                  height: 280,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                // Gradient overlay for seamless transition
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: 100,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Theme.of(context).colorScheme.surface,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            Expanded(
              child: Column(
                children: [
                  // Shop Header Info
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                widget.shop.name,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.star,
                                    color: Color(0xFF10B981),
                                    size: 16,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    '${widget.shop.rating}',
                                    style: const TextStyle(
                                      color: Color(0xFF10B981),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.shop.category,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                widget.shop.address,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                            Text('~ 2.5 km', style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Custom TabBar
                  TabBar(
                    controller: _tabController,
                    indicatorColor: const Color(0xFF10B981),
                    labelColor: const Color(0xFF10B981),
                    unselectedLabelColor: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5),
                    tabs: const [
                      Tab(text: 'Services'),
                      Tab(text: 'About'),
                      Tab(text: 'Reviews'),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Tab Views
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildServicesTab(),
                        _buildAboutTab(),
                        _buildReviewsTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesTab() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _shopServices.length,
      itemBuilder: (context, index) {
        final service = _shopServices[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurface
                      .withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.onSurface
                        .withOpacity(0.1),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Service Image or Placeholder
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

                    // Service Info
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
                              Text(
                                '₹${service.price.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${service.durationMinutes} min',
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF10B981),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              onPressed: () {
                                context.push(
                                  '/customer/book',
                                  extra: {
                                    'service': service,
                                    'shop': widget.shop,
                                  },
                                );
                              },
                              child: const Text(
                                'Book Now',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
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

  Widget _buildAboutTab() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'About Us',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            widget.shop.description,
            style: const TextStyle(fontSize: 15, height: 1.5),
          ),
          const SizedBox(height: 24),
          const Text(
            'Operating Hours',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildDayRow('Monday - Friday', '9:00 AM - 8:00 PM'),
          _buildDayRow('Saturday', '10:00 AM - 6:00 PM'),
          _buildDayRow('Sunday', 'Closed'),
        ],
      ),
    );
  }

  Widget _buildDayRow(String day, String hours) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(day, style: const TextStyle(fontSize: 15)),
          Text(hours, style: const TextStyle(fontSize: 15)),
        ],
      ),
    );
  }

  Widget _buildReviewsTab() {
    return Column(
      children: [
        // Overall Rating Header
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                children: [
                  Text(
                    '${widget.shop.rating}',
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Row(
                    children: [
                      Icon(Icons.star, color: Color(0xFF10B981), size: 16),
                      Icon(Icons.star, color: Color(0xFF10B981), size: 16),
                      Icon(Icons.star, color: Color(0xFF10B981), size: 16),
                      Icon(Icons.star, color: Color(0xFF10B981), size: 16),
                      Icon(Icons.star_half, color: Color(0xFF10B981), size: 16),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text('128 Reviews', style: TextStyle(fontSize: 12)),
                ],
              ),
              const SizedBox(width: 24),
              // Progress bars
              Expanded(
                child: Column(
                  children: [
                    _buildRatingBar(5, 0.8),
                    _buildRatingBar(4, 0.15),
                    _buildRatingBar(3, 0.03),
                    _buildRatingBar(2, 0.01),
                    _buildRatingBar(1, 0.01),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(color: Colors.white12, height: 1),
        // Write Review Button
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.edit, size: 18),
              label: const Text(
                'Write a Review',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF10B981),
                side: const BorderSide(color: Color(0xFF10B981)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _showReviewModal,
            ),
          ),
        ),
        // Reviews List
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              _buildReviewItem(
                'Alex D.',
                'Awesome experience! The staff was super friendly and professional.',
                5,
                '2 days ago',
                'https://i.pravatar.cc/150?img=11',
              ),
              _buildReviewItem(
                'Sarah J.',
                'Good service, but had to wait 10 minutes past my appointment time.',
                4,
                '1 week ago',
                'https://i.pravatar.cc/150?img=5',
              ),
              _buildReviewItem(
                'Mike T.',
                'Exactly what I asked for. Highly recommend!',
                5,
                '2 weeks ago',
                'https://i.pravatar.cc/150?img=12',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRatingBar(int star, double percent) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Text('$star', style: TextStyle(fontSize: 12)),
          SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: percent,
                backgroundColor: Theme.of(context).colorScheme.onSurface
                    .withOpacity(0.1),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF10B981),
                ),
                minHeight: 6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(
    String name,
    String comment,
    int rating,
    String time,
    String avatar,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(backgroundImage: NetworkImage(avatar), radius: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(time, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (index) => Icon(
                    index < rating ? Icons.star : Icons.star_border,
                    color: const Color(0xFF10B981),
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(comment, style: const TextStyle(fontSize: 14, height: 1.4)),
        ],
      ),
    );
  }

  void _showReviewModal() {
    int selectedRating = 5;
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
                          'Leave a Review',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Center(
                          child: Text(
                            'How was your experience?',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(5, (index) {
                              return IconButton(
                                icon: Icon(
                                  index < selectedRating
                                      ? Icons.star
                                      : Icons.star_border,
                                  color: const Color(0xFF10B981),
                                  size: 40,
                                ),
                                onPressed: () {
                                  setModalState(
                                    () => selectedRating = index + 1,
                                  );
                                },
                              );
                            }),
                          ),
                        ),
                        SizedBox(height: 24),
                        TextField(
                          style: TextStyle(),
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: 'Share details of your own experience at this place',
                            hintStyle: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface
                                  .withOpacity(0.3),
                            ),
                            filled: true,
                            fillColor: Theme.of(context).colorScheme.onSurface
                                .withOpacity(0.05),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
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
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () => Navigator.pop(context),
                            child: const Text(
                              'SUBMIT REVIEW',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.1,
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
      },
    );
  }
}
