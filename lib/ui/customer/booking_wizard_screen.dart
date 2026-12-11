import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/service_model.dart';
import '../../models/shop_model.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
import '../../services/auth_service.dart';
import 'package:provider/provider.dart';

class BookingWizardScreen extends StatefulWidget {
  final ServiceModel service;
  final ShopModel shop;

  const BookingWizardScreen({
    super.key,
    required this.service,
    required this.shop,
  });

  @override
  State<BookingWizardScreen> createState() => _BookingWizardScreenState();
}

class _BookingWizardScreenState extends State<BookingWizardScreen> {
  int _currentStep = 0;
  DateTime? _selectedDate;
  String? _selectedTime;
  String? _selectedStaffId; // Optional staff selection
  String _selectedPaymentMethod = 'Pay at Shop (Cash/UPI)';

  final TextEditingController _promoCodeController = TextEditingController();
  double _discountAmount = 0.0;
  bool _isPromoApplied = false;

  final List<String> _paymentOptions = [
    'Pay at Shop (Cash/UPI)',
    'UPI (GPay, PhonePe)',
    'Credit / Debit Card',
  ];
  final List<Map<String, dynamic>> _shopStaff = [
    {'id': 'st1', 'name': 'Any Staff', 'image': null},
    {
      'id': 'st2',
      'name': 'Marcus Johnson',
      'image': 'https://i.pravatar.cc/150?img=11',
    },
    {
      'id': 'st3',
      'name': 'Elena Rodriguez',
      'image': 'https://i.pravatar.cc/150?img=12',
    },
  ];

  final List<String> _timeSlots = [
    '09:00 AM',
    '09:30 AM',
    '10:00 AM',
    '10:30 AM',
    '11:00 AM',
    '11:30 AM',
    '12:00 PM',
    '01:00 PM',
    '02:30 PM',
    '03:00 PM',
    '04:00 PM',
    '05:00 PM',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now(); // default to today
    _selectedStaffId = 'st1'; // default to any
  }

  @override
  void dispose() {
    _promoCodeController.dispose();
    super.dispose();
  }

  bool get _requiresStaffSelection {
    final cat = widget.shop.category;
    return cat == 'Salon' ||
        cat == 'Barbershop' ||
        cat == 'Spa' ||
        cat == 'Clinic';
  }

  void _nextStep() {
    final maxSteps = _requiresStaffSelection ? 2 : 1;
    if (_currentStep < maxSteps) {
      setState(() => _currentStep++);
    } else {
      _confirmBooking();
    }
  }

  void _confirmBooking() {
    final bookingService = Provider.of<BookingService>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);
    final customerId = authService.appUser?.uid ?? 'mock_customer';
    
    final staffName = _requiresStaffSelection
        ? _shopStaff.firstWhere((s) => s['id'] == _selectedStaffId)['name']
        : 'Any Staff';
        
    final newBooking = BookingModel(
      bookingId: bookingService.generateId(),
      customerId: customerId,
      shopId: widget.shop.shopId,
      staffId: _selectedStaffId ?? 'any',
      serviceId: widget.service.serviceId,
      shopName: widget.shop.name,
      shopImage: widget.shop.photos.isNotEmpty ? widget.shop.photos.first : '',
      serviceName: widget.service.name,
      date: _selectedDate ?? DateTime.now(),
      startTime: _selectedTime ?? '09:00 AM',
      endTime: 'TBD',
      totalPrice: widget.service.price - _discountAmount,
      status: 'Pending',
    );
    
    bookingService.createBooking(newBooking);

    // Show success dialog or snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Booking Request Sent!'),
        backgroundColor: Color(0xFF10B981),
      ),
    );
    // Go to appointments page
    context.go('/customer/appointments');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Book Appointment'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () {
            if (_currentStep > 0) {
              setState(() => _currentStep--);
            } else {
              context.pop();
            }
          },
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
          child: Column(
            children: [
              _buildProgressIndicator(),
              const SizedBox(height: 20),
              Expanded(child: _buildCurrentStep()),
              _buildBottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    final int stepCount = _requiresStaffSelection ? 3 : 2;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Row(
        children: List.generate(stepCount, (index) {
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 4,
              decoration: BoxDecoration(
                color: index <= _currentStep
                    ? const Color(0xFF10B981)
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCurrentStep() {
    if (_requiresStaffSelection) {
      switch (_currentStep) {
        case 0:
          return _buildDateTimeStep();
        case 1:
          return _buildStaffStep();
        case 2:
          return _buildSummaryStep();
        default:
          return const SizedBox.shrink();
      }
    } else {
      switch (_currentStep) {
        case 0:
          return _buildDateTimeStep();
        case 1:
          return _buildSummaryStep();
        default:
          return const SizedBox.shrink();
      }
    }
  }

  Widget _buildDateTimeStep() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Select Date',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 14, // Next 2 weeks
            itemBuilder: (context, index) {
              final date = DateTime.now().add(Duration(days: index));
              final isSelected =
                  _selectedDate?.day == date.day &&
                  _selectedDate?.month == date.month;

              return GestureDetector(
                onTap: () => setState(() => _selectedDate = date),
                child: Container(
                  width: 60,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF10B981)
                        : Theme.of(context).colorScheme.onSurface
                              .withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF10B981)
                          : Theme.of(context).colorScheme.onSurface
                                .withOpacity(0.1),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _getWeekday(date.weekday),
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : Theme.of(context).colorScheme.onSurface
                                    .withOpacity(0.5),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          'Available Times',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 2.5,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: _timeSlots.length,
          itemBuilder: (context, index) {
            final time = _timeSlots[index];
            final isSelected = _selectedTime == time;
            return GestureDetector(
              onTap: () => setState(() => _selectedTime = time),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF10B981).withOpacity(0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF10B981)
                        : Theme.of(context).colorScheme.onSurface
                              .withOpacity(0.1),
                  ),
                ),
                child: Text(
                  time,
                  style: TextStyle(
                    color: isSelected
                        ? const Color(0xFF10B981)
                        : Theme.of(context).colorScheme.onSurface
                              .withOpacity(0.7),
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStaffStep() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Select Professional',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Choose a specific staff member or leave it to us.',
          style: TextStyle(),
        ),
        const SizedBox(height: 24),
        ..._shopStaff.map((staff) {
          final isSelected = _selectedStaffId == staff['id'];
          return GestureDetector(
            onTap: () => setState(() => _selectedStaffId = staff['id']),
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF10B981).withOpacity(0.1)
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF10B981)
                      : Theme.of(context).colorScheme.onSurface
                            .withOpacity(0.1),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.onSurface
                        .withOpacity(0.1),
                    backgroundImage: staff['image'] != null
                        ? NetworkImage(staff['image'])
                        : null,
                    child: staff['image'] == null
                        ? const Icon(Icons.group)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      staff['name'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Icon(Icons.check_circle, color: Color(0xFF10B981)),
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildSummaryStep() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Booking Summary',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 24),

        // Glass Card
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
            child: Container(
              padding: const EdgeInsets.all(24),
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
                children: [
                  _buildSummaryRow(Icons.cut_outlined, widget.service.name),
                  const Divider(color: Colors.white12, height: 32),
                  _buildSummaryRow(
                    Icons.calendar_today_outlined,
                    '${_selectedDate?.day}/${_selectedDate?.month}/${_selectedDate?.year}',
                  ),
                  const Divider(color: Colors.white12, height: 32),
                  _buildSummaryRow(
                    Icons.access_time,
                    _selectedTime ?? 'Not selected',
                  ),
                  if (_requiresStaffSelection) ...[
                    const Divider(color: Colors.white12, height: 32),
                    _buildSummaryRow(
                      Icons.person_outline,
                      _shopStaff.firstWhere(
                        (s) => s['id'] == _selectedStaffId,
                      )['name'],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),

        SizedBox(height: 32),
        // Promo Code
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _promoCodeController,
                style: TextStyle(fontWeight: FontWeight.bold),
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  hintText: 'Enter Promo Code',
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
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: _isPromoApplied
                  ? null
                  : () {
                      if (_promoCodeController.text.isNotEmpty) {
                        setState(() {
                          _isPromoApplied = true;
                          _discountAmount =
                              widget.service.price * 0.2; // Dummy 20% discount
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Promo Code Applied! 20% OFF'),
                            backgroundColor: Color(0xFF10B981),
                          ),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                disabledBackgroundColor: Colors.white12,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                _isPromoApplied ? 'APPLIED' : 'APPLY',
                style: TextStyle(
                  color: _isPromoApplied
                      ? Theme.of(context).colorScheme.onSurface.withOpacity(0.5)
                      : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 32),
        // Total price
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total Amount', style: TextStyle(fontSize: 18)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (_isPromoApplied)
                  Text(
                    '₹${widget.service.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 14,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                Text(
                  '₹${(widget.service.price - _discountAmount).toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF10B981),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 32),
        const Text(
          'Payment Method',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ..._paymentOptions.map((method) {
          final isSelected = _selectedPaymentMethod == method;
          return GestureDetector(
            onTap: () => setState(() => _selectedPaymentMethod = method),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF10B981).withOpacity(0.1)
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF10B981)
                      : Theme.of(context).colorScheme.onSurface
                            .withOpacity(0.1),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    method.contains('Cash')
                        ? Icons.money
                        : (method.contains('UPI')
                              ? Icons.qr_code_scanner
                              : Icons.credit_card),
                    color: isSelected
                        ? const Color(0xFF10B981)
                        : Theme.of(context).colorScheme.onSurface
                              .withOpacity(0.5),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(method, style: const TextStyle(fontSize: 16)),
                  ),
                  if (isSelected)
                    const Icon(Icons.check_circle, color: Color(0xFF10B981)),
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildSummaryRow(IconData icon, String text) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFF10B981), size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
      ],
    );
  }

  Widget _buildBottomBar() {
    final bool isNextEnabled = _currentStep == 0
        ? (_selectedDate != null && _selectedTime != null)
        : true;
    final bool isLastStep = _requiresStaffSelection
        ? (_currentStep == 2)
        : (_currentStep == 1);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
          ),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            disabledBackgroundColor: Theme.of(context).colorScheme.onSurface
                .withOpacity(0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: isNextEnabled ? _nextStep : null,
          child: Text(
            isLastStep ? 'Confirm Booking' : 'Continue',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  String _getWeekday(int weekday) {
    switch (weekday) {
      case 1:
        return 'Mon';
      case 2:
        return 'Tue';
      case 3:
        return 'Wed';
      case 4:
        return 'Thu';
      case 5:
        return 'Fri';
      case 6:
        return 'Sat';
      case 7:
        return 'Sun';
      default:
        return '';
    }
  }
}
