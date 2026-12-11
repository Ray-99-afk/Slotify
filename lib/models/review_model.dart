class ReviewModel {
  final String reviewId;
  final String bookingId;
  final String shopId;
  final String customerId;
  final double rating;
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.reviewId,
    required this.bookingId,
    required this.shopId,
    required this.customerId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  /// Create from Python API JSON response.
  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      reviewId: json['id'] ?? '',
      bookingId: json['booking_id'] ?? '',
      shopId: json['shop_id'] ?? '',
      customerId: json['customer_id'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      comment: json['comment'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  /// Create from Firestore document (kept for backward compatibility).
  factory ReviewModel.fromMap(Map<String, dynamic> data, String documentId) {
    return ReviewModel(
      reviewId: documentId,
      bookingId: data['bookingId'] ?? '',
      shopId: data['shopId'] ?? '',
      customerId: data['customerId'] ?? '',
      rating: (data['rating'] ?? 0.0).toDouble(),
      comment: data['comment'] ?? '',
      createdAt: data['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(
              data['createdAt'].millisecondsSinceEpoch,
            )
          : DateTime.now(),
    );
  }

  /// Convert to JSON for sending to the Python API.
  Map<String, dynamic> toJson() {
    return {
      'booking_id': bookingId,
      'shop_id': shopId,
      'rating': rating,
      'comment': comment,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'shopId': shopId,
      'customerId': customerId,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt,
    };
  }
}
