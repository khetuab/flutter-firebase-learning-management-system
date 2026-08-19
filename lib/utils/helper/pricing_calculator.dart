import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';


class TPricingCalculator {
  static final SettingsService _settingsService = SettingsService();
  static SettingsModel? _cachedSettings;

  static Future<SettingsModel> _getSettings() async {
    try {
      // Use cached settings if available
      if (_cachedSettings != null) return _cachedSettings!;

      _cachedSettings = await _settingsService.getAppSettings();
      return _cachedSettings!;
    } catch (e) {
      throw 'Failed to get settings: $e';
    }
  }

  static Future<double> calculateTotalPrice(double subTotal, String location) async {
    try {
      final shippingCost = await calculateShippingCost(subTotal, location);
      final taxAmount = await calculateTax(subTotal, location);
      return subTotal + shippingCost + taxAmount;
    } catch (e) {
      throw 'Failed to calculate total price: $e';
    }
  }

  static Future<double> calculateShippingCost(double subTotal, String location) async {
    try {
      final settings = await _getSettings();
      debugPrint('Shipping Cost: ${settings.shippingCost}');
      // Simply return the shipping cost from settings without any additional logic
      return settings.shippingCost;
    } catch (e) {
      debugPrint('Shipping Calculation Error: $e');
      throw 'Failed to calculate shipping cost: $e';
    }
  }

  static Future<double> calculateTax(double subTotal, String location) async {
    try {
      final settings = await _getSettings();
      debugPrint('Tax Rate: ${settings.taxRate}');
      return subTotal * settings.taxRate;
    } catch (e) {
      debugPrint('Tax Calculation Error: $e');
      throw 'Failed to calculate tax: $e';
    }
  }
}

class SettingsModel {
  final double taxRate;
  final double shippingCost;
  final DateTime updatedAt;

  SettingsModel({
    required this.taxRate,
    required this.shippingCost,
    required this.updatedAt,
  });

  factory SettingsModel.fromMap(Map<String, dynamic> data) {
    return SettingsModel(
      taxRate: (data['taxRate'] ?? 0.0).toDouble(),
      shippingCost: (data['shippingCost'] ?? 0.0).toDouble(),
      updatedAt: data['updatedAt']?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'taxRate': taxRate,
      'shippingCost': shippingCost,
      'updatedAt': updatedAt,
    };
  }

  SettingsModel copyWith({
    double? taxRate,
    double? shippingCost,
    DateTime? updatedAt,
  }) {
    return SettingsModel(
      taxRate: taxRate ?? this.taxRate,
      shippingCost: shippingCost ?? this.shippingCost,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}


class SettingsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection reference
  CollectionReference get _settingsCollection =>
      _firestore.collection('app_settings');

  // Document reference for the main settings document
  DocumentReference get _settingsDoc => _settingsCollection.doc('pricing_settings');

  // Get app settings
  Future<SettingsModel> getAppSettings() async {
    try {
      final DocumentSnapshot snapshot = await _settingsDoc.get();

      if (!snapshot.exists) {
        // Create default settings if they don't exist
        return await _createDefaultSettings();
      }

      final data = snapshot.data() as Map<String, dynamic>;
      return SettingsModel.fromMap(data);
    } catch (e) {
      debugPrint('Error getting app settings: $e');
      // Return default settings as fallback
      return SettingsModel(
        taxRate: 0.08, // 8% default tax
        shippingCost: 5.99, // Default shipping cost
        updatedAt: DateTime.now(),
      );
    }
  }

  // Create default settings
  Future<SettingsModel> _createDefaultSettings() async {
    final defaultSettings = SettingsModel(
      taxRate: 0.08,
      shippingCost: 5.99,
      updatedAt: DateTime.now(),
    );

    try {
      await _settingsDoc.set(defaultSettings.toMap());
      return defaultSettings;
    } catch (e) {
      debugPrint('Error creating default settings: $e');
      return defaultSettings;
    }
  }

  // Update tax rate
  Future<void> updateTaxRate(double newTaxRate) async {
    try {
      await _settingsDoc.update({
        'taxRate': newTaxRate,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error updating tax rate: $e');
      throw 'Failed to update tax rate: $e';
    }
  }

  // Update shipping cost
  Future<void> updateShippingCost(double newShippingCost) async {
    try {
      await _settingsDoc.update({
        'shippingCost': newShippingCost,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error updating shipping cost: $e');
      throw 'Failed to update shipping cost: $e';
    }
  }

  // Update both tax rate and shipping cost
  Future<void> updatePricingSettings({
    required double taxRate,
    required double shippingCost,
  }) async {
    try {
      await _settingsDoc.update({
        'taxRate': taxRate,
        'shippingCost': shippingCost,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error updating pricing settings: $e');
      throw 'Failed to update pricing settings: $e';
    }
  }

  // Stream for real-time updates
  Stream<SettingsModel> get settingsStream {
    return _settingsDoc.snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return SettingsModel(
          taxRate: 0.08,
          shippingCost: 5.99,
          updatedAt: DateTime.now(),
        );
      }
      final data = snapshot.data() as Map<String, dynamic>;
      return SettingsModel.fromMap(data);
    });
  }

  // Clear cache (useful for testing or when you want to force refresh)
  static void clearCache() {
    // This would be called from TPricingCalculator if needed
    // TPricingCalculator._cachedSettings = null;
  }
}