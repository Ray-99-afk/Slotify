class BookingModel {
  final String bookingId;
  final String customerId;
  final String shopId;
  final String staffId;
  final String serviceId;
  final String shopName;
  final String shopImage;
  final String serviceName;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String status; // 'pending', 'confirmed', 'completed', 'cancelled', 'no-show'
  final double totalPrice;

  BookingModel({
    required this.bookingId,
    required this.customerId,
    required this.shopId,
    required this.staffId,
    required this.serviceId,
    required this.shopName,
    required this.shopImage,
    required this.serviceName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.totalPrice,
  });

  /// Create from Python API JSON response.
  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      bookingId: json['id'] ?? '',
      customerId: json['customer_id'] ?? '',
      shopId: json['shop_id'] ?? '',
      staffId: json['staff_id'] ?? '',
      serviceId: json['service_id'] ?? '',
      shopName: json['shop_name'] ?? '',
      shopImage: json['shop_image'] ?? '',
      serviceName: json['service_name'] ?? '',
      date: json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
      startTime: json['start_time'] ?? '',
      endTime: json['end_time'] ?? '',
      status: json['status'] ?? 'pending',
      totalPrice: (json['total_price'] ?? 0.0).toDouble(),
    );
  }

  /// Create from Firestore document (kept for backward compatibility).
  factory BookingModel.fromMap(Map<String, dynamic> data, String documentId) {
    return BookingModel(
      bookingId: documentId,
      customerId: data['customerId'] ?? '',
      shopId: data['shopId'] ?? '',
      staffId: data['staffId'] ?? '',
      serviceId: data['serviceId'] ?? '',
      shopName: data['shopName'] ?? '',
      shopImage: data['shopImage'] ?? '',
      serviceName: data['serviceName'] ?? '',
      date: data['date'] != null
          ? DateTime.fromMillisecondsSinceEpoch(
              data['date'].millisecondsSinceEpoch,
            )
          : DateTime.now(),
      startTime: data['startTime'] ?? '',
      endTime: data['endTime'] ?? '',
      status: data['status'] ?? 'pending',
      totalPrice: (data['totalPrice'] ?? 0.0).toDouble(),
    );
  }

  /// Convert to JSON for sending to the Python API (only fields needed to create a booking).
  Map<String, dynamic> toJson() {
    return {
      'shop_id': shopId,
      'service_id': serviceId,
      'staff_id': staffId.isNotEmpty && staffId != 'any' ? staffId : null,
      'date': '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      'start_time': startTime,
      'end_time': endTime,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'shopId': shopId,
      'staffId': staffId,
      'serviceId': serviceId,
      'shopName': shopName,
      'shopImage': shopImage,
      'serviceName': serviceName,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
      'status': status,
      'totalPrice': totalPrice,
    };
  }
}
