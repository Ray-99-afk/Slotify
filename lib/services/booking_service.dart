import 'package:flutter/material.dart';

import '../models/booking_model.dart';
import 'api_config.dart';

class BookingService extends ChangeNotifier {
  List<BookingModel> _bookings = [];
  List<BookingModel> get bookings => List.unmodifiable(_bookings);

  BookingService();

  /// Create a new booking via the Python API.
  Future<BookingModel> createBooking(BookingModel booking) async {
    try {
      final response = await ApiConfig.post(
        '/api/bookings/',
        booking.toJson(),
      );
      final newBooking = BookingModel.fromJson(response);
      _bookings.add(newBooking);
      notifyListeners();
      return newBooking;
    } catch (e) {
      debugPrint("Error creating booking: $e");
      rethrow;
    }
  }

  /// Get all bookings for the current customer.
  Future<List<BookingModel>> getMyBookings() async {
    try {
      final response = await ApiConfig.getList('/api/bookings/my-bookings');
      _bookings = response
          .map((json) => BookingModel.fromJson(json as Map<String, dynamic>))
          .toList();
      notifyListeners();
      return _bookings;
    } catch (e) {
      debugPrint("Error fetching bookings: $e");
      return [];
    }
  }

  /// Get all bookings for the shopkeeper's shop.
  Future<List<BookingModel>> getShopBookings() async {
    try {
      final response = await ApiConfig.getList('/api/bookings/shop-bookings');
      return response
          .map((json) => BookingModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint("Error fetching shop bookings: $e");
      return [];
    }
  }

  /// Update a booking's status (confirm, cancel, complete, no-show).
  Future<void> updateBookingStatus(String bookingId, String newStatus) async {
    try {
      await ApiConfig.put(
        '/api/bookings/$bookingId/status',
        {'status': newStatus},
      );
      // Refresh the local list
      final index = _bookings.indexWhere((b) => b.bookingId == bookingId);
      if (index != -1) {
        // Re-fetch to get updated data
        await getMyBookings();
      }
    } catch (e) {
      debugPrint("Error updating booking status: $e");
      rethrow;
    }
  }

  // ── Stream wrappers ──
  // For backward compatibility with UI code using StreamBuilder.

  Stream<List<BookingModel>> streamCustomerBookings(String customerId) {
    return Stream.fromFuture(getMyBookings());
  }

  Stream<List<BookingModel>> streamShopBookings(String shopId) {
    return Stream.fromFuture(getShopBookings());
  }

  String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
