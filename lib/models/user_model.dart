class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? phone;
  final String role; // 'admin', 'shopkeeper', 'customer'
  final DateTime createdAt;
  final List<String> savedShopIds;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    required this.createdAt,
    this.savedShopIds = const [],
  });

  /// Create from Python API JSON response (snake_case keys, id included).
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      role: json['role'] ?? 'customer',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      savedShopIds: List<String>.from(json['saved_shop_ids'] ?? []),
    );
  }

  /// Create from Firestore document (kept for backward compatibility).
  factory UserModel.fromMap(Map<String, dynamic> data, String documentId) {
    return UserModel(
      uid: documentId,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'],
      role: data['role'] ?? 'customer',
      createdAt: data['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(
              data['createdAt'].millisecondsSinceEpoch,
            )
          : DateTime.now(),
      savedShopIds: List<String>.from(data['savedShopIds'] ?? []),
    );
  }

  /// Convert to JSON for sending to the Python API.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'saved_shop_ids': savedShopIds,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'createdAt': createdAt,
      'savedShopIds': savedShopIds,
    };
  }
}
