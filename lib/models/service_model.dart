class ServiceModel {
  final String serviceId;
  final String shopId;
  final String name;
  final String description;
  final String? imageUrl;
  final double price;
  final int durationMinutes;
  final bool isAvailable;

  ServiceModel({
    required this.serviceId,
    required this.shopId,
    required this.name,
    required this.description,
    this.imageUrl,
    required this.price,
    required this.durationMinutes,
    this.isAvailable = true,
  });

  /// Create from Python API JSON response.
  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      serviceId: json['id'] ?? '',
      shopId: json['shop_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['image_url'],
      price: (json['price'] ?? 0.0).toDouble(),
      durationMinutes: json['duration_minutes'] ?? 0,
      isAvailable: json['is_available'] ?? true,
    );
  }

  /// Create from Firestore document (kept for backward compatibility).
  factory ServiceModel.fromMap(Map<String, dynamic> data, String documentId) {
    return ServiceModel(
      serviceId: documentId,
      shopId: data['shopId'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'],
      price: (data['price'] ?? 0.0).toDouble(),
      durationMinutes: data['durationMinutes'] ?? 0,
      isAvailable: data['isAvailable'] ?? true,
    );
  }

  /// Convert to JSON for sending to the Python API.
  Map<String, dynamic> toJson() {
    return {
      'shop_id': shopId,
      'name': name,
      'description': description,
      if (imageUrl != null) 'image_url': imageUrl,
      'price': price,
      'duration_minutes': durationMinutes,
      'is_available': isAvailable,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'shopId': shopId,
      'name': name,
      'description': description,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'price': price,
      'durationMinutes': durationMinutes,
      'isAvailable': isAvailable,
    };
  }
}
