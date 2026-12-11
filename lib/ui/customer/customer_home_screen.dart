import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/shop_model.dart';
import '../../services/notification_service.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  bool _isMapView = false;

  final List<Map<String, dynamic>> _dummyShops = [
    {
      'name': 'Premium Cuts',
      'category': 'Barbershop',
      'rating': 4.8,
      'reviews': 124,
      'isOpen': true,
      'nextAvailable': '10:00 AM',
    },
    {
      'name': 'Elite Styling',
      'category': 'Salon',
      'rating': 4.9,
      'reviews': 89,
      'isOpen': true,
      'nextAvailable': '11:30 AM',
    },
    {
      'name': 'Quick Fix',
      'category': 'Mechanic',
      'rating': 4.5,
      'reviews': 210,
      'isOpen': false,
      'nextAvailable': 'Tomorrow',
    },
    {
      'name': 'Dr. Smith Clinic',
      'category': 'Doctor',
      'rating': 4.9,
      'reviews': 342,
      'isOpen': true,
      'nextAvailable': '02:00 PM',
    },
  ];

  bool _showMap = false;
  final List<String> _categories = [
    'All',
    'Salon',
    'Barbershop',
    'Spa',
    'Clinic',
    'Car Wash',
    'Restaurant',
    'General Store',
  ];
  String _selectedCategory = 'All';

  final List<ShopModel> _featuredShops = [
    ShopModel(
      shopId: 'shop1',
      ownerUid: 'owner1',
      name: 'Fresh Cuts Barbershop',
      category: 'Barbershop',
      address: '123 Main St, Downtown',
      description: 'Premium grooming services for gentlemen.',
      status: 'approved',
      reviewCount: 100,
      rating: 4.8,
      photos: ['https://picsum.photos/seed/shop1/400/300'],
    ),
    ShopModel(
      shopId: 'shop2',
      ownerUid: 'owner2',
      name: 'Serenity Spa & Wellness',
      category: 'Spa',
      address: '456 Calm Ave, Suburbs',
      description: 'Relax and rejuvenate with our holistic treatments.',
      status: 'approved',
      reviewCount: 100,
      rating: 4.9,
      photos: ['https://picsum.photos/seed/shop2/400/300'],
    ),
    ShopModel(
      shopId: 'shop3',
      ownerUid: 'owner3',
      name: 'City Sparkle Car Wash',
      category: 'Car Wash',
      address: '789 Auto Blvd',
      description: 'Premium hand wash and detailing services.',
      status: 'approved',
      reviewCount: 100,
      rating: 4.7,
      photos: ['https://picsum.photos/seed/carwash/400/300'],
    ),
    ShopModel(
      shopId: 'shop4',
      ownerUid: 'owner4',
      name: 'Dr. Smith Health Clinic',
      category: 'Clinic',
      address: '101 Medical Center',
      description: 'General checkups and specialist consultations.',
      status: 'approved',
      reviewCount: 100,
      rating: 4.6,
      photos: ['https://picsum.photos/seed/clinic/400/300'],
    ),
    ShopModel(
      shopId: 'shop5',
      ownerUid: 'owner5',
      name: 'The Rustic Table',
      category: 'Restaurant',
      address: '555 Foodie Lane',
      description: 'Pre-book your table and pre-order food to save time.',
      status: 'approved',
      reviewCount: 100,
      rating: 4.9,
      photos: ['https://picsum.photos/seed/restaurant/400/300'],
    ),
    ShopModel(
      shopId: 'shop6',
      ownerUid: 'owner6',
      name: 'Daily Needs Grocery',
      category: 'General Store',
      address: '99 Market Street',
      description:
          'Order ahead and pick up your items without waiting in line.',
      status: 'approved',
      reviewCount: 100,
      rating: 4.5,
      photos: ['https://picsum.photos/seed/grocery/400/300'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 160,
        leading: Row(
          children: [
            const SizedBox(width: 16),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.cut, color: Color(0xFF10B981), size: 24),
            ),
            const SizedBox(width: 8),
            Consumer<NotificationService>(
              builder: (context, notificationService, child) {
                final unreadCount = notificationService.getUnreadCountForRole(
                  'Customer',
                );
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.notifications_none,
                        color: Theme.of(context).iconTheme.color,
                      ),
                      onPressed: () =>
                          context.push('/notifications', extra: 'Customer'),
                    ),
                    if (unreadCount > 0)
                      Positioned(
                        right: 12,
                        top: 12,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.redAccent,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            unreadCount > 9 ? '9+' : unreadCount.toString(),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            IconButton(
              icon: Icon(_showMap ? Icons.view_list_rounded : Icons.map_rounded),
              color: const Color(0xFF10B981),
              onPressed: () {
                setState(() {
                  _showMap = !_showMap;
                });
              },
            ),
          ],
        ),
        title: const Text(
          'Slotify',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        actions: [
          Row(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Good Morning,',
                    style: TextStyle(
                      fontSize: 10,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                  Text(
                    'Aryan',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ),
              SizedBox(width: 8),
              GestureDetector(
                onTap: () => context.push('/customer/profile'),
                child: const CircleAvatar(
                  radius: 18,
                  backgroundImage: NetworkImage(
                    'https://i.pravatar.cc/150?img=11',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: _showMap
          ? _buildFullMapView()
          : Container(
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
                  padding: const EdgeInsets.only(
                    bottom: 100,
                  ), // Space for bottom nav
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSearchBar(),
                      const SizedBox(height: 24),
                      _buildCategories(),
                      const SizedBox(height: 32),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Recommended For You',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildShopList(),
                    ],
                  ),
                ),
              ),
            ),
      // Custom Glass Bottom Nav
      extendBody: true,
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
          child: TextField(
            style: TextStyle(),
            decoration: InputDecoration(
              hintText: 'Search for shops, services...',
              hintStyle: const TextStyle(),
              prefixIcon: Icon(Icons.search),
              suffixIcon: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.tune, size: 20),
              ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.onSurface
                  .withOpacity(0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = category),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 0,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF10B981)
                          : Theme.of(context).colorScheme.onSurface
                                .withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF10B981)
                            : Theme.of(context).colorScheme.onSurface
                                  .withOpacity(0.1),
                      ),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : Theme.of(context).colorScheme.onSurface
                                  .withOpacity(0.7),
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildShopList() {
    final filteredShops = _selectedCategory == 'All'
        ? _featuredShops
        : _featuredShops
              .where((shop) => shop.category == _selectedCategory)
              .toList();

    if (filteredShops.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32.0),
        child: Center(
          child: Text(
            'No shops found in this category.',
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: filteredShops.length,
      itemBuilder: (context, index) {
        final shop = filteredShops[index];
        return GestureDetector(
          onTap: () {
            context.push('/customer/shop', extra: shop);
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onSurface
                        .withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.onSurface
                          .withOpacity(0.1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Shop Image
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                        child: Image.network(
                          shop.photos.first,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      // Shop Details
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    shop.name,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF10B981)
                                        .withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        color: Color(0xFF10B981),
                                        size: 14,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${shop.rating}',
                                        style: const TextStyle(
                                          color: Color(0xFF10B981),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              shop.category,
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  shop.address,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                const Spacer(),
                                const Text(
                                  '~ 2.5 km',
                                  style: TextStyle(fontSize: 12),
                                ), // Mock distance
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
  }

  Widget _buildBottomNav() {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
          child: Container(
            height: 65,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface.withOpacity(0.8),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(Icons.home, 'Home', true),
                _buildNavItem(Icons.calendar_month, 'Bookings', false),
                _buildNavItem(Icons.favorite_border, 'Favorites', false),
                _buildNavItem(Icons.person_outline, 'Profile', false),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isSelected) {
    return GestureDetector(
      onTap: () {
        if (label == 'Home') context.go('/customer');
        if (label == 'Bookings') context.go('/customer/appointments');
        if (label == 'Favorites') context.go('/customer/favorites');
        if (label == 'Profile') context.go('/customer/profile');
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isSelected
                ? const Color(0xFF10B981)
                : Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? const Color(0xFF10B981)
                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullMapView() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        // Map Background Image (Mock)
        Positioned.fill(
          child: InteractiveViewer(
            maxScale: 3.0,
            child: Container(
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E293B)
                    : const Color(0xFFE2E8F0),
              ),
              child: Opacity(
                opacity: isDark ? 0.4 : 0.8,
                child: Image.network(
                  'https://picsum.photos/seed/map/800/1200',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),

        // Mock Map Pins
        _buildMapPin(
          top: 250,
          left: 100,
          shop: ShopModel.fromMap(_dummyShops[0], 'dummy_id'),
        ),
        _buildMapPin(
          top: 350,
          left: 220,
          shop: ShopModel.fromMap(_dummyShops[1], 'dummy_id'),
        ),
        _buildMapPin(
          top: 450,
          left: 150,
          shop: ShopModel.fromMap(_dummyShops[2], 'dummy_id'),
        ),
        _buildMapPin(
          top: 150,
          left: 280,
          shop: ShopModel.fromMap(_dummyShops[3], 'dummy_id'),
        ),

        // Floating Search Bar on Top
        Positioned(
          top: 110, // Below AppBar
          left: 16,
          right: 16,
          child: _buildSearchBar(),
        ),
      ],
    );
  }

  Widget _buildMapPin({
    required double top,
    required double left,
    required ShopModel shop,
  }) {
    return Positioned(
      top: top,
      left: left,
      child: GestureDetector(
        onTap: () {
          // Show quick details bottom sheet
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            builder: (context) => _buildShopDetailsBottomSheet(shop),
          );
        },
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10B981).withOpacity(0.5),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(
                  shop.photos.isNotEmpty
                      ? shop.photos.first
                      : 'https://picsum.photos/seed/${shop.name.replaceAll(' ', '')}/200/200',
                ),
              ),
            ),
            SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).primaryColor.withOpacity(0.3),
                ),
              ),
              child: Text(
                shop.name,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShopDetailsBottomSheet(ShopModel shop) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  shop.photos.first,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.name,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      shop.category,
                      style: TextStyle(color: Theme.of(context).primaryColor),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: Color(0xFFF59E0B),
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text('${shop.rating} (${shop.reviewCount} reviews)'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close sheet
                context.push('/shop/${shop.shopId}', extra: shop);
              },
              child: const Text('VIEW DETAILS & BOOK'),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
