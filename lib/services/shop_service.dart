import 'package:flutter/material.dart';

import '../models/shop_model.dart';
import '../models/service_model.dart';
import 'api_config.dart';

class ShopService extends ChangeNotifier {
  ShopService();

  /// Create a new shop via the Python API.
  Future<ShopModel> createShop(ShopModel shop) async {
    try {
      final response = await ApiConfig.post('/api/shops/', shop.toJson());
      return ShopModel.fromJson(response);
    } catch (e) {
      debugPrint("Error creating shop: $e");
      rethrow;
    }
  }

  /// Create a new service via the Python API.
  Future<ServiceModel> createService(ServiceModel service) async {
    try {
      final response = await ApiConfig.post('/api/services/', service.toJson());
      return ServiceModel.fromJson(response);
    } catch (e) {
      debugPrint("Error creating service: $e");
      rethrow;
    }
  }

  /// Get the current shopkeeper's own shop.
  Future<ShopModel?> getMyShop() async {
    try {
      final response = await ApiConfig.get('/api/shops/my/shop');
      return ShopModel.fromJson(response);
    } catch (e) {
      debugPrint("Error getting my shop: $e");
      return null;
    }
  }

  /// Get shop by owner UID (calls the /my/shop endpoint).
  /// Kept for backward compatibility with existing UI code.
  Future<ShopModel?> getShopByOwnerUid(String ownerUid) async {
    return getMyShop();
  }

  /// Get a single shop by its ID.
  Future<ShopModel?> getShopById(String shopId) async {
    try {
      final response = await ApiConfig.get('/api/shops/$shopId');
      return ShopModel.fromJson(response);
    } catch (e) {
      debugPrint("Error getting shop: $e");
      return null;
    }
  }

  /// List all approved shops (optionally filter by category or search).
  Future<List<ShopModel>> listApprovedShops({
    String? category,
    String? search,
  }) async {
    try {
      String path = '/api/shops/';
      final params = <String>[];
      if (category != null && category.isNotEmpty) {
        params.add('category=$category');
      }
      if (search != null && search.isNotEmpty) {
        params.add('search=$search');
      }
      if (params.isNotEmpty) {
        path += '?${params.join('&')}';
      }

      final response = await ApiConfig.getList(path);
      return response
          .map((json) => ShopModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint("Error listing shops: $e");
      return [];
    }
  }

  /// Get all services for a specific shop.
  Future<List<ServiceModel>> getShopServices(String shopId) async {
    try {
      final response = await ApiConfig.getList('/api/services/shop/$shopId');
      return response
          .map((json) => ServiceModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint("Error getting shop services: $e");
      return [];
    }
  }

  /// Update a shop's details.
  Future<ShopModel> updateShop(String shopId, Map<String, dynamic> data) async {
    try {
      final response = await ApiConfig.put('/api/shops/$shopId', data);
      return ShopModel.fromJson(response);
    } catch (e) {
      debugPrint("Error updating shop: $e");
      rethrow;
    }
  }

  /// Update shop status (used by admin for approvals).
  Future<void> updateShopStatus(String shopId, String status) async {
    try {
      await ApiConfig.put(
          '/api/admin/shops/$shopId/status?status=$status', {});
    } catch (e) {
      debugPrint("Error updating shop status: $e");
      rethrow;
    }
  }

  /// Get all pending shops (admin only).
  Future<List<ShopModel>> getPendingShops() async {
    try {
      final response = await ApiConfig.getList('/api/admin/pending-shops');
      return response
          .map((json) => ShopModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint("Error getting pending shops: $e");
      return [];
    }
  }

  // ── Stream wrappers ──
  // The old Firestore code used Streams. For HTTP, we return Streams that
  // emit once from a Future. UI code using StreamBuilder will still work.

  Stream<List<ShopModel>> streamPendingShops() {
    return Stream.fromFuture(getPendingShops());
  }

  Stream<List<ServiceModel>> streamShopServices(String shopId) {
    return Stream.fromFuture(getShopServices(shopId));
  }

  String generateId() {
    // The API generates IDs server-side now, but we keep this for compatibility
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
