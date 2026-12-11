class StaffModel {
  final String staffId;
  final String shopId;
  final String name;
  final String? imageUrl;
  final List<String> servicesOffered;
  final Map<String, dynamic> workingHours;
  final Map<String, dynamic> breakTimes;
  final List<String> leaveDates;

  StaffModel({
    required this.staffId,
    required this.shopId,
    required this.name,
    this.imageUrl,
    this.servicesOffered = const [],
    this.workingHours = const {},
    this.breakTimes = const {},
    this.leaveDates = const [],
  });

  /// Create from Python API JSON response.
  factory StaffModel.fromJson(Map<String, dynamic> json) {
    return StaffModel(
      staffId: json['id'] ?? '',
      shopId: json['shop_id'] ?? '',
      name: json['name'] ?? '',
      imageUrl: json['image_url'],
      servicesOffered: List<String>.from(json['services_offered'] ?? []),
      workingHours: Map<String, dynamic>.from(json['working_hours'] ?? {}),
      breakTimes: Map<String, dynamic>.from(json['break_times'] ?? {}),
      leaveDates: List<String>.from(json['leave_dates'] ?? []),
    );
  }

  /// Create from Firestore document (kept for backward compatibility).
  factory StaffModel.fromMap(Map<String, dynamic> data, String documentId) {
    return StaffModel(
      staffId: documentId,
      shopId: data['shopId'] ?? '',
      name: data['name'] ?? '',
      imageUrl: data['imageUrl'],
      servicesOffered: List<String>.from(data['servicesOffered'] ?? []),
      workingHours: data['workingHours'] ?? {},
      breakTimes: data['breakTimes'] ?? {},
      leaveDates: (data['leaveDates'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  /// Convert to JSON for sending to the Python API.
  Map<String, dynamic> toJson() {
    return {
      'shop_id': shopId,
      'name': name,
      if (imageUrl != null) 'image_url': imageUrl,
      'services_offered': servicesOffered,
      'working_hours': workingHours,
      'break_times': breakTimes,
      'leave_dates': leaveDates,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'shopId': shopId,
      'name': name,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'servicesOffered': servicesOffered,
      'workingHours': workingHours,
      'breakTimes': breakTimes,
      'leaveDates': leaveDates,
    };
  }
}
