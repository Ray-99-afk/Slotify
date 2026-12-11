class ShopModel {
  final String shopId;
  final String ownerUid;
  final String name;
  final String description;
  final String address;
  final double? latitude;
  final double? longitude;
  final String category;
  final String status; // 'pending', 'approved', 'suspended'
  final List<String> photos;
  final Map<String, dynamic> operatingHours;
  final double rating;
  final int reviewCount;

  ShopModel({
    required this.shopId,
    required this.ownerUid,
    required this.name,
    required this.description,
    required this.address,
    this.latitude,
    this.longitude,
    required this.category,
    required this.status,
    this.photos = const [],
    this.operatingHours = const {},
    this.rating = 0.0,
    this.reviewCount = 0,
  });

  /// Create from Python API JSON response.
  factory ShopModel.fromJson(Map<String, dynamic> json) {
    return ShopModel(
      shopId: json['id'] ?? '',
      ownerUid: json['owner_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      address: json['address'] ?? '',
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      category: json['category'] ?? '',
      status: json['status'] ?? 'pending',
      photos: List<String>.from(json['photos'] ?? []),
      operatingHours: Map<String, dynamic>.from(json['operating_hours'] ?? {}),
      rating: (json['rating'] ?? 0.0).toDouble(),
      reviewCount: json['review_count'] ?? 0,
    );
  }

  /// Create from Firestore document (kept for backward compatibility).
  factory ShopModel.fromMap(Map<String, dynamic> data, String documentId) {
    return ShopModel(
      shopId: documentId,
      ownerUid: data['ownerUid'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      address: data['address'] ?? '',
      latitude: data['latitude']?.toDouble(),
      longitude: data['longitude']?.toDouble(),
      category: data['category'] ?? '',
      status: data['status'] ?? 'pending',
      photos: List<String>.from(data['photos'] ?? []),
      operatingHours: data['operatingHours'] ?? {},
      rating: (data['rating'] ?? 0.0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
    );
  }

  /// Convert to JSON for sending to the Python API.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'category': category,
      'photos': photos,
      'operating_hours': operatingHours,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerUid': ownerUid,
      'name': name,
      'description': description,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'category': category,
      'status': status,
      'photos': photos,
      'operatingHours': operatingHours,
      'rating': rating,
      'reviewCount': reviewCount,
    };
  }
}
